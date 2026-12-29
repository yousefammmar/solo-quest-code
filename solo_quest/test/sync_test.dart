import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:solo_quest/data/db.dart';
import 'package:solo_quest/data/repo.dart';
import 'package:solo_quest/domain/quests.dart';
import 'package:solo_quest/services/backup.dart';
import 'package:solo_quest/services/calendar_sync.dart';

import 'helpers.dart';

/// A tiny Google Calendar with etags.
class FakeGoogle {
  final events = <String, Map<String, dynamic>>{};
  final log = <String>[];
  int _etag = 0;
  int? failNext;
  bool offline = false, goneOnce = false, dropReply = false;
  List<Map<String, dynamic>> read = [];
  String token = 'good';

  void touch(String id, Map<String, dynamic> change) => events[id] = {...events[id]!, ...change, 'etag': '"${_etag++}"'};

  late final client = MockClient((r) async {
    log.add('${r.method} ${r.url.path.split('/v3').last}');
    if (offline) throw http.ClientException('offline');
    if (r.headers['Authorization'] != 'Bearer $token') return http.Response('{}', 401);
    if (failNext != null) {
      final c = failNext!;
      failNext = null;
      return http.Response('{}', c);
    }
    http.Response ok(Object o) => http.Response.bytes(utf8.encode(jsonEncode(o)), 200);
    final p = r.url.pathSegments.skip(2).toList();
    if (r.url.path.endsWith('/calendarList')) return ok({'items': [{'id': 'uni', 'summary': 'University', 'selected': true}]});
    if (r.method == 'POST' && p.last == 'calendars') return ok({'id': 'own'});
    if (r.method == 'GET' && p.last == 'events') {
      if (goneOnce && r.url.queryParameters['syncToken'] != null) {
        goneOnce = false;
        return http.Response('{}', 410);
      }
      if (r.url.queryParameters['pageToken'] == null && read.length > 1) return ok({'items': [read.first], 'nextPageToken': 'p2'});
      return ok({'items': read.length > 1 ? read.skip(1).toList() : read, 'nextSyncToken': 'tok'});
    }
    final id = p.last;
    switch (r.method) {
      case 'POST':
        final b = jsonDecode(r.body) as Map<String, dynamic>;
        if (events.containsKey(b['id'])) return http.Response('{}', 409);
        events[b['id'] as String] = {...b, 'etag': '"${_etag++}"'};
        if (dropReply) {
          dropReply = false;
          throw http.ClientException('connection lost');
        }
        return ok(events[b['id']]!);
      case 'PATCH':
        final m = r.headers['If-Match'];
        if (!events.containsKey(id)) return http.Response('{}', 404);
        if (m != null && m != events[id]!['etag']) return http.Response('{}', 412);
        touch(id, jsonDecode(r.body) as Map<String, dynamic>);
        return ok(events[id]!);
      case 'DELETE':
        return events.remove(id) == null ? http.Response('{}', 410) : http.Response('', 204);
      default:
        return ok(events[id]!);
    }
  });
}

class MapStore implements BackupStore {
  Map<String, String> data = {};
  @override
  Future<Map<String, String>> read() async => data;
  @override
  Future<void> write(Map<String, String> c) async => data = {...c};
  @override
  Future<void> delete() async => data = {};
}

void main() {
  setUpAll(initZones);
  late World w;
  late FakeGoogle g;
  late CalendarSync s;
  setUp(() {
    w = World();
    g = FakeGoogle();
    s = CalendarSync(w.db, CalendarApi(g.client, ({required write, expired}) async => 'good'), () => w.now, () => w.zone, 'acc');
  });
  tearDown(() => w.db.close());

  Future<List<QuestView>> all() async =>
      expand(quests: await w.db.select(w.db.quests).get(), rows: await w.db.select(w.db.occurrences).get(), steps: const [], from: '2026-12-28', to: '2027-02-01');
  Future<void> export() async {
    await s.queueExports(await all(), enabled: true);
    w.pass(const Duration(hours: 7));
    await s.push();
  }

  final rid = remoteId('q@once');
  Future<void> quest([int minute = 900]) => w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-30', minute: minute, export: true));

  test('reads pages, time zones, all-day events and skips our own', () async {
    g.read = [
      {'id': 'a', 'summary': 'Lecture', 'start': {'dateTime': '2026-12-28T22:30:00Z'}, 'end': {'dateTime': '2026-12-28T23:30:00Z'}, 'recurringEventId': 'r'},
      {'id': 'b', 'summary': 'Holiday', 'start': {'date': '2026-12-31'}, 'end': {'date': '2027-01-02'}},
      {'id': 'c', 'summary': 'Mine', 'start': {'date': '2026-12-31'}, 'end': {'date': '2027-01-01'}, 'extendedProperties': {'private': {'soloquest': 'q@once'}}},
    ];
    await s.pull();
    final e = {for (final x in await w.db.select(w.db.gEvents).get()) x.id: x};
    expect(e.keys, {'a', 'b'});
    expect((e['a']!.day, e['a']!.recurring), ('2026-12-29', true)); // 00:30 in Amman
    expect((e['b']!.day, e['b']!.endDay, e['b']!.allDay), ('2026-12-31', '2027-01-02', true));
  });

  test('an expired cursor restarts cleanly and cancellations delete', () async {
    g.read = [{'id': 'a', 'summary': 'X', 'start': {'date': '2026-12-31'}, 'end': {'date': '2027-01-01'}}];
    await s.pull();
    g.goneOnce = true;
    await s.pull();
    expect(await w.db.select(w.db.gEvents).get(), hasLength(1));
    g.read = [{'id': 'a', 'status': 'cancelled'}];
    await s.pull();
    expect(await w.db.select(w.db.gEvents).get(), isEmpty);
  });

  test('export creates one event, edits it, then deletes it', () async {
    await quest();
    await export();
    expect(g.events.keys, [rid]);
    await export();
    expect(g.log.where((l) => l.startsWith('POST') && l.endsWith('/events')), hasLength(1));
    await w.repo.reschedule((await w.repo.view('q@once'))!, '2026-12-30', 960);
    await export();
    expect(g.events[rid]!['start']['dateTime'], startsWith('2026-12-30T16:00'));
    await w.repo.deleteQuest('q');
    await export();
    expect(g.events, isEmpty);
    expect(await w.db.select(w.db.outbox).get(), isEmpty);
  });

  test('a lost reply does not duplicate the event', () async {
    await quest();
    g.dropReply = true;
    await expectLater(export(), throwsA(isA<http.ClientException>()));
    expect(await w.db.select(w.db.outbox).get(), hasLength(1));
    await export();
    expect(g.events, hasLength(1));
    expect(await w.db.select(w.db.outbox).get(), isEmpty);
  });

  test('offline edits wait in the outbox with backoff', () async {
    await w.repo.saveQuest(QuestDraft(id: 'first', title: 'B', day: '2026-12-30', export: true));
    await export(); // the calendar exists from here on
    await quest();
    g.offline = true;
    await expectLater(export(), throwsA(isA<http.ClientException>()));
    final o = (await w.db.select(w.db.outbox).get()).single;
    expect((o.attempts, o.nextAt > w.now.millisecondsSinceEpoch), (1, true));
    g
      ..offline = false
      ..log.clear();
    await s.push(); // still backing off
    expect(g.log, isEmpty);
    await export();
    expect(g.events, hasLength(2));
  });

  test('a change on both sides becomes a conflict the person settles', () async {
    await quest();
    await export();
    g.touch(rid, {'start': {'dateTime': '2026-12-30T18:00:00+03:00'}});
    await w.repo.reschedule((await w.repo.view('q@once'))!, '2026-12-30', 960);
    await export();
    var o = (await w.db.select(w.db.outbox).get()).single;
    expect(o.state, 'conflict');
    expect(g.events[rid]!['start']['dateTime'], contains('18:00'));
    await s.resolve(o, mine: false, repo: w.repo);
    expect((await w.repo.view('q@once'))!.minute, 1080);
    await export();
    expect(await w.db.select(w.db.outbox).get(), isEmpty);

    g.touch(rid, {'summary': 'Changed'});
    await w.repo.reschedule((await w.repo.view('q@once'))!, '2026-12-30', 600);
    await export();
    o = (await w.db.select(w.db.outbox).get()).single;
    await s.resolve(o, mine: true, repo: w.repo);
    expect(g.events[rid]!['start']['dateTime'], startsWith('2026-12-30T10:00'));
  });

  test('a rejected token is refreshed once, then reported', () async {
    final asked = <String?>[];
    s = CalendarSync(
      w.db,
      CalendarApi(g.client, ({required write, expired}) async {
        asked.add(expired);
        return expired == null ? 'stale' : 'good';
      }),
      () => w.now,
      () => w.zone,
      'acc',
    );
    await s.pull();
    expect(asked.contains('stale'), isTrue);
  });

  test('disconnecting forgets the account only on this phone', () async {
    await quest();
    await export();
    await CalendarSync.forget(w.db, 'acc');
    expect(await w.db.select(w.db.gLinks).get(), isEmpty);
    expect(g.events, hasLength(1));
    expect(await w.repo.view('q@once'), isNotNull);
  });

  group('backup', () {
    test('restores on a new phone without journal, prayers or duplicates', () async {
      final store = MapStore();
      await quest();
      await w.repo.complete((await w.repo.view('q@once'))!);
      await w.repo.addWater(250);
      await w.repo.togglePrayer('2026-12-28', 'fajr', true);
      await Backup(w.db, store).upload();
      expect(store.data.keys.any((k) => k.contains('prayer') || k.contains('journal') || k.contains('settings')), isFalse);
      final n = World();
      for (var i = 0; i < 2; i++) {
        await Backup(n.db, store).merge();
      }
      expect(await n.xp(), 25);
      expect(await n.db.select(n.db.waterLogs).get(), hasLength(1));
      expect((await n.repo.view('q@once'))!.done, isTrue);
      await n.db.close();
    });
    test('an exported file comes back whole, once, journal included', () async {
      await quest();
      await w.repo.complete((await w.repo.view('q@once'))!);
      await w.repo.addWater(250);
      await w.repo.togglePrayer('2026-12-28', 'fajr', true);
      await w.repo.saveJournal('2026-12-28', const JournalCompanion(note: Value('private')));
      final file = await w.repo.exportJson(), n = World();
      for (var i = 0; i < 2; i++) {
        await Backup(n.db, FileCopy(file)).merge();
      }
      expect(await n.xp(), 25);
      expect(await n.db.select(n.db.waterLogs).get(), hasLength(1));
      expect(await n.db.select(n.db.prayerLogs).get(), hasLength(1));
      expect((await n.db.select(n.db.journal).get()).single.note, 'private');
      await expectLater(Backup(n.db, FileCopy('{"app":"other"}')).merge(), throwsFormatException);
      await n.db.close();
    });
    test('the later edit of a quest wins', () async {
      final store = MapStore();
      await quest();
      w.pass(const Duration(minutes: 1));
      await w.repo.saveQuest(QuestDraft(id: 'q', title: 'Newer', day: '2026-12-30'), editing: await w.repo.view('q@once'));
      await Backup(w.db, store).upload();
      final n = World();
      await n.repo.saveQuest(QuestDraft(id: 'q', title: 'Older', day: '2026-12-30'));
      await Backup(n.db, store).merge();
      expect((await n.repo.view('q@once'))!.title, 'Newer');
      await n.db.close();
    });
  });
}
