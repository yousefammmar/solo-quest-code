import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';
import '../data/db.dart';
import '../data/repo.dart';
import '../domain/quests.dart';

class ApiError implements Exception {
  ApiError(this.status, this.body);
  final int status;
  final String body;
  @override
  String toString() => 'Google Calendar answered $status';
}

typedef TokenSource = Future<String> Function({required bool write, String? expired});

/// The few Calendar v3 calls the app needs.
class CalendarApi {
  CalendarApi(this.client, this.token);
  final http.Client client;
  final TokenSource token;
  static const _base = 'https://www.googleapis.com/calendar/v3';

  Future<Map<String, dynamic>> call(String method, String path, {Map<String, String>? query, Object? body, String? etag, bool write = false}) async {
    var t = await token(write: write);
    for (var attempt = 0; ; attempt++) {
      final r = http.Request(method, Uri.parse('$_base$path').replace(queryParameters: query))
        ..headers['Authorization'] = 'Bearer $t';
      if (etag != null && etag.isNotEmpty) r.headers['If-Match'] = etag;
      if (body != null) {
        r.headers['Content-Type'] = 'application/json';
        r.body = jsonEncode(body);
      }
      final res = await http.Response.fromStream(await client.send(r).timeout(const Duration(seconds: 25)));
      if (res.statusCode == 401 && attempt == 0) {
        t = await token(write: write, expired: t);
        continue;
      }
      if (res.statusCode >= 300) throw ApiError(res.statusCode, res.body);
      return res.body.isEmpty ? {} : jsonDecode(res.body) as Map<String, dynamic>;
    }
  }

  Stream<Map<String, dynamic>> pages(String path, Map<String, String> query) async* {
    String? page;
    do {
      final r = await call('GET', path, query: {...query, 'pageToken': ?page});
      yield r;
      page = r['nextPageToken'] as String?;
    } while (page != null);
  }
}

/// Google accepts client-chosen ids in base32hex. Hex of the occurrence id is
/// valid, unique and makes every retry land on the same event.
String remoteId(String occurrence) =>
    'sq${utf8.encode(occurrence).map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';

const ownedName = 'Solo Quest';

/// Two-way sync for one account. All rows are keyed by account.
class CalendarSync {
  CalendarSync(this.db, this.api, this.clock, this.zone, this.account);
  final AppDb db;
  final CalendarApi api;
  final Clock clock;
  final tz.Location Function() zone;
  final String account;

  int get _now => clock().millisecondsSinceEpoch;
  String get _today => localDay(clock(), zone());

  Future<void> pull() async {
    final known = {for (final c in await _calendars()) c.id: c};
    final seen = <String>{};
    await for (final page in api.pages('/users/me/calendarList', {'maxResults': '250'})) {
      for (final c in (page['items'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        final id = c['id'] as String, old = known[id];
        seen.add(id);
        await db
            .into(db.gCalendars)
            .insertOnConflictUpdate(
              GCalendarsCompanion.insert(
                account: account,
                id: id,
                name: (c['summaryOverride'] ?? c['summary'] ?? id) as String,
                color: Value(c['backgroundColor'] as String? ?? '#4A90E2'),
                selected: Value(old?.selected ?? c['selected'] as bool? ?? true),
                syncToken: Value(old?.syncToken),
                owned: Value(old?.owned ?? false),
              ),
            );
      }
    }
    for (final id in known.keys.where((k) => !seen.contains(k) && !known[k]!.owned)) {
      await _forget(id);
      await (db.delete(db.gCalendars)..where((c) => c.account.equals(account) & c.id.equals(id))).go();
    }
    for (final c in await _calendars()) {
      if (c.selected && !c.owned) await _pullEvents(c);
    }
  }

  Future<List<GCalendar>> _calendars() =>
      (db.select(db.gCalendars)..where((c) => c.account.equals(account))).get();

  Future<void> _forget(String cal) =>
      (db.delete(db.gEvents)..where((e) => e.account.equals(account) & e.calendarId.equals(cal))).go();

  Future<void> _token(String cal, String? token) =>
      (db.update(db.gCalendars)..where((c) => c.account.equals(account) & c.id.equals(cal))).write(
        GCalendarsCompanion(syncToken: Value(token)),
      );

  Future<void> _pullEvents(GCalendar c) async {
    // Stored as "<day of full sync>|<token>". The expanded window slides, so
    // a full sync runs again every two weeks.
    final cut = c.syncToken?.split('|');
    final fresh = cut != null && daysBetween(cut[0], _today) < 14 ? cut[1] : null;
    final base = {'singleEvents': 'true', 'maxResults': '500'};
    final query = fresh != null
        ? {...base, 'syncToken': fresh}
        : {
            ...base,
            'timeMin': clock().toUtc().subtract(const Duration(days: 31)).toIso8601String(),
            'timeMax': clock().toUtc().add(const Duration(days: 366)).toIso8601String(),
          };
    String? next;
    final changed = <Map<String, dynamic>>[];
    try {
      await for (final p in api.pages('/calendars/${Uri.encodeComponent(c.id)}/events', query)) {
        changed.addAll((p['items'] as List? ?? const []).cast());
        next = p['nextSyncToken'] as String? ?? next;
      }
    } on ApiError catch (e) {
      if (e.status == 410 && fresh != null) {
        await _token(c.id, null); // the cursor expired: start over
        return _pullEvents(c.copyWith(syncToken: const Value(null)));
      }
      if (e.status == 404) return _forget(c.id);
      rethrow;
    }
    await db.transaction(() async {
      if (fresh == null) await _forget(c.id);
      for (final e in changed) {
        await _store(c.id, e);
      }
      if (next != null) await _token(c.id, '${fresh != null ? cut![0] : _today}|$next');
    });
  }

  Future<void> _store(String cal, Map<String, dynamic> e) async {
    final id = e['id'] as String;
    final mine = (e['extendedProperties'] as Map?)?['private']?['soloquest'] != null;
    if (e['status'] == 'cancelled' || mine) {
      await (db.delete(db.gEvents)..where((x) => x.account.equals(account) & x.calendarId.equals(cal) & x.id.equals(id))).go();
      return;
    }
    final s = e['start'] as Map, f = e['end'] as Map? ?? s, allDay = s['date'] != null;
    final a = allDay ? null : DateTime.parse(s['dateTime'] as String), b = allDay ? null : DateTime.parse(f['dateTime'] as String);
    await db
        .into(db.gEvents)
        .insertOnConflictUpdate(
          GEventsCompanion.insert(
            account: account,
            calendarId: cal,
            id: id,
            title: e['summary'] as String? ?? '—',
            // All-day events are dates, not instants: they never shift zones.
            day: allDay ? s['date'] as String : localDay(a!, zone()),
            endDay: allDay ? f['date'] as String : localDay(b!, zone()),
            start: Value(a?.millisecondsSinceEpoch),
            end: Value(b?.millisecondsSinceEpoch),
            allDay: Value(allDay),
            recurring: Value(e['recurringEventId'] != null),
            etag: Value(e['etag'] as String? ?? ''),
          ),
        );
  }

  // --- export ---------------------------------------------------------------

  Map<String, Object?> _body(QuestView v) {
    final z = zone();
    final start = v.minute == null ? null : at(v.day!, v.minute!, z);
    return {
      'summary': v.done ? '✓ ${v.title}' : v.title,
      'description': v.description,
      'start': start == null
          ? {'date': v.day, 'dateTime': null}
          : {'dateTime': start.toIso8601String(), 'timeZone': z.name, 'date': null},
      'end': start == null
          ? {'date': addDays(v.day!, 1), 'dateTime': null}
          : {'dateTime': start.add(Duration(minutes: v.quest.duration)).toIso8601String(), 'timeZone': z.name, 'date': null},
      'status': 'confirmed',
      'extendedProperties': {
        'private': {'soloquest': v.id},
      },
    };
  }

  /// Compares what should be on Google with what is, and queues the difference.
  Future<void> queueExports(List<QuestView> upcoming, {required bool enabled}) => db.transaction(() async {
    final want = {
      if (enabled)
        for (final v in upcoming)
          if (v.quest.exportCalendar && v.day != null) v.id: _body(v),
    };
    final links = {
      for (final l in await (db.select(db.gLinks)..where((l) => l.account.equals(account))).get()) l.occurrenceId: l,
    };
    final queued = {
      for (final o in await (db.select(db.outbox)..where((o) => o.account.equals(account))).get()) o.occurrenceId: o,
    };
    for (final e in want.entries) {
      final payload = jsonEncode(e.value);
      if (links[e.key]?.hash == payload && queued[e.key]?.op != 'delete') continue;
      if (queued[e.key]?.op == 'upsert' && queued[e.key]!.payload == payload) continue;
      await _queue(e.key, 'upsert', payload);
    }
    for (final id in {...links.keys, ...queued.keys}.where((k) => !want.containsKey(k))) {
      // Finished history that merely left the window stays on the calendar.
      final day = id.split('@').last;
      if (enabled && day != once && day.compareTo(_today) < 0) continue;
      if (links[id] == null) {
        await (db.delete(db.outbox)..where((o) => o.account.equals(account) & o.occurrenceId.equals(id))).go();
      } else if (queued[id]?.op != 'delete') {
        await _queue(id, 'delete', '{}');
      }
    }
  });

  /// One row per occurrence: a newer intent replaces an unsent older one.
  Future<void> _queue(String occ, String op, String payload) async {
    await (db.delete(db.outbox)..where((o) => o.account.equals(account) & o.occurrenceId.equals(occ))).go();
    await db.into(db.outbox).insert(OutboxCompanion.insert(account: account, occurrenceId: occ, op: op, payload: Value(payload)));
  }

  Future<String> _ownCalendar() async {
    for (final c in await _calendars()) {
      if (c.owned) return c.id;
    }
    final r = await api.call('POST', '/calendars', write: true, body: {'summary': ownedName, 'timeZone': zone().name});
    final id = r['id'] as String;
    await db
        .into(db.gCalendars)
        .insertOnConflictUpdate(
          GCalendarsCompanion.insert(account: account, id: id, name: ownedName, color: const Value('#8C74E8'), owned: const Value(true)),
        );
    return id;
  }

  Future<void> push() async {
    final due =
        await (db.select(db.outbox)
              ..where((o) => o.account.equals(account) & o.state.equals('pending') & o.nextAt.isSmallerOrEqualValue(_now))
              ..orderBy([(o) => OrderingTerm(expression: o.id)]))
            .get();
    if (due.isEmpty) return;
    final cal = await _ownCalendar();
    for (final o in due) {
      try {
        await _send(cal, o);
      } on ApiError catch (e) {
        if (e.status == 412) {
          await _mark(o, const OutboxCompanion(state: Value('conflict')));
        } else if (e.status == 404 && o.op == 'upsert') {
          // The person deleted our calendar: forget it and recreate next time.
          await (db.delete(db.gCalendars)..where((c) => c.account.equals(account) & c.id.equals(cal))).go();
          await _retry(o, '$e');
          return;
        } else if (e.status == 400) {
          await _mark(o, OutboxCompanion(state: const Value('failed'), error: Value('$e')));
        } else {
          await _retry(o, '$e');
          if (e.status == 401 || e.status == 403 || e.status == 429) rethrow;
        }
      } on http.ClientException catch (e) {
        await _retry(o, '$e');
        rethrow;
      }
    }
  }

  Future<void> _send(String cal, OutboxItem o, {bool force = false}) async {
    final path = '/calendars/${Uri.encodeComponent(cal)}/events', rid = remoteId(o.occurrenceId);
    final link =
        await (db.select(db.gLinks)..where((l) => l.account.equals(account) & l.occurrenceId.equals(o.occurrenceId))).getSingleOrNull();
    if (o.op == 'delete') {
      try {
        await api.call('DELETE', '$path/$rid', write: true);
      } on ApiError catch (e) {
        if (e.status != 404 && e.status != 410) rethrow; // already gone is fine
      }
      await (db.delete(db.gLinks)..where((l) => l.account.equals(account) & l.occurrenceId.equals(o.occurrenceId))).go();
    } else {
      final body = jsonDecode(o.payload) as Map<String, dynamic>;
      Map<String, dynamic> r;
      if (link == null) {
        try {
          r = await api.call('POST', path, write: true, body: {...body, 'id': rid});
        } on ApiError catch (e) {
          // An earlier attempt got through, or the event was deleted before.
          if (e.status != 409) rethrow;
          r = await api.call('PATCH', '$path/$rid', write: true, body: body);
        }
      } else {
        r = await api.call('PATCH', '$path/$rid', write: true, body: body, etag: force ? null : link.etag);
      }
      await db
          .into(db.gLinks)
          .insertOnConflictUpdate(
            GLinksCompanion.insert(
              account: account,
              occurrenceId: o.occurrenceId,
              eventId: rid,
              etag: Value(r['etag'] as String? ?? ''),
              hash: Value(o.payload),
            ),
          );
    }
    // Only this row: an edit made meanwhile has a new id and stays queued.
    await (db.delete(db.outbox)..where((x) => x.id.equals(o.id))).go();
  }

  Future<void> _mark(OutboxItem o, OutboxCompanion c) => (db.update(db.outbox)..where((x) => x.id.equals(o.id))).write(c);

  Future<void> _retry(OutboxItem o, String error) => _mark(
    o,
    OutboxCompanion(
      attempts: Value(o.attempts + 1),
      nextAt: Value(_now + min(21600, 30 * (1 << min(o.attempts, 10))) * 1000),
      error: Value(error),
    ),
  );

  /// Resolves a 412. [mine] overwrites Google; otherwise the quest follows Google.
  Future<void> resolve(OutboxItem o, {required bool mine, required Repo repo}) async {
    final cal = await _ownCalendar();
    if (mine) return _send(cal, o, force: true);
    final e = await api.call('GET', '/calendars/${Uri.encodeComponent(cal)}/events/${remoteId(o.occurrenceId)}', write: true);
    final v = await repo.view(o.occurrenceId);
    if (v != null && e['status'] != 'cancelled') {
      final s = e['start'] as Map;
      final t = s['dateTime'] == null ? null : tz.TZDateTime.from(DateTime.parse(s['dateTime'] as String), zone());
      await repo.reschedule(v, t == null ? s['date'] as String : dayKey(t), t == null ? null : minuteOf(t));
      final fresh = await repo.view(o.occurrenceId);
      await (db.update(db.gLinks)..where((l) => l.account.equals(account) & l.occurrenceId.equals(o.occurrenceId))).write(
        GLinksCompanion(etag: Value(e['etag'] as String? ?? ''), hash: Value(jsonEncode(_body(fresh!)))),
      );
    }
    await (db.delete(db.outbox)..where((x) => x.id.equals(o.id))).go();
  }

  /// Removes every trace of this account from the phone. Google is untouched.
  static Future<void> forget(AppDb db, String account) => db.transaction(() async {
    await (db.delete(db.gEvents)..where((t) => t.account.equals(account))).go();
    await (db.delete(db.gCalendars)..where((t) => t.account.equals(account))).go();
    await (db.delete(db.gLinks)..where((t) => t.account.equals(account))).go();
    await (db.delete(db.outbox)..where((t) => t.account.equals(account))).go();
  });
}
