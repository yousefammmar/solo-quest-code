import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:intl/intl.dart';

import '../core/dates.dart';
import '../domain/progress.dart';
import '../l10n/names.dart';
import 'planner.dart';

/// One email waiting online. It has no recipient: the server only ever writes
/// to the verified address of the account that owns it.
class Mail {
  const Mail({required this.at, required this.kind, required this.subject, required this.lines, required this.lang});
  final DateTime at;

  /// reminder | record
  final String kind;
  final String subject, lang;
  final List<String> lines;

  Map<String, Object?> toJson() => {'at': at.millisecondsSinceEpoch, 'kind': kind, 'subject': subject, 'lines': lines, 'lang': lang};
}

/// Records go out the next morning, so late evening work still counts.
const recordMinute = 8 * 60;

/// Every email to have waiting right now. Pure. Prayer and journal never
/// appear, and water is left out because it repeats all day.
Map<String, Mail> planMail(PlanInput i, Stats stats, {Map<String, List<String>> done = const {}, Map<String, List<String>> badges = const {}}) {
  final s = i.settings, l = i.l, lang = l.localeName == 'ar' ? 'ar' : 'en', out = <String, Mail>{};

  if (s.mailReminders) {
    final plan = planNotifications(
      PlanInput(
        now: i.now,
        zone: i.zone,
        settings: s.put({'remindPrayer': false, 'remindWater': false, 'remindReflection': false}),
        l: l,
        quests: i.quests,
        habits: i.habits,
        habitLogs: i.habitLogs,
        workouts: i.workouts,
        workoutLogs: i.workoutLogs,
        snoozed: i.snoozed,
        horizonDays: 7,
        capacity: 101,
      ),
    );
    for (final p in plan.items) {
      if (p.at.difference(i.now).inDays < 7) out[p.key] = Mail(at: p.at.toUtc(), kind: 'reminder', subject: p.title, lines: [p.body], lang: lang);
    }
  }

  void record(String from, int days) {
    final when = at(addDays(from, days), recordMinute, i.zone);
    if (!when.isAfter(i.now)) return;
    final span = [for (var d = 0; d < days; d++) addDays(from, d)];
    int sum(Map<String, int> by) => span.fold(0, (a, d) => a + (by[d] ?? 0));
    final xp = sum(stats.xpByDay), water = sum(stats.waterByDay), focus = sum(stats.focusByDay), training = sum(stats.trainingByDay);
    final quests = [for (final d in span) ...?done[d]], won = [for (final d in span) ...?badges[d]];
    if (xp + water + focus + training == 0 && quests.isEmpty) return;
    String date(String d) => DateFormat('EEEE d MMMM', lang).format(DateTime.parse(d));
    out['record:$from:$days'] = Mail(
      at: when.toUtc(),
      kind: 'record',
      lang: lang,
      subject: days == 1 ? l.mailDaySubject(date(from)) : l.mailWeekSubject(date(from), date(span.last)),
      lines: [
        l.mailXp(xp),
        '${l.levelN(stats.level.level)} · ${l.streakDays(stats.streak)}',
        if (quests.isNotEmpty) l.mailQuests(quests.length),
        // The server refuses more than 60 lines or 12,000 characters.
        for (final q in quests.take(40)) '• ${q.length > 200 ? '${q.substring(0, 200)}…' : q}',
        if (water > 0) l.mailWater(litres(water)),
        if (focus > 0) l.mailFocus(focus),
        if (training > 0) l.mailTraining(training),
        if (won.isNotEmpty) l.mailBadges(won.map((b) => badgeName(l, b)).join(l.localeName == 'ar' ? '، ' : ', ')),
      ],
    );
  }

  final today = localDay(i.now, i.zone);
  switch (s.mailRecord) {
    case 'daily':
      record(addDays(today, -1), 1);
      record(today, 1);
    case 'weekly':
      record(addDays(weekStart(today), -7), 7);
      record(weekStart(today), 7);
  }
  return out;
}

/// Firestore in the app, a map in tests.
abstract class MailStore {
  Future<Map<String, Map<String, Object?>>> read();
  Future<void> set(String id, Map<String, Object?> mail);
  Future<void> delete(String id);
}

/// `users/{uid}/mail/{id}`; see firebase/firestore.rules.
class FirestoreMail implements MailStore {
  FirestoreMail(this.uid);
  final String uid;
  fs.CollectionReference<Map<String, dynamic>> get _c => fs.FirebaseFirestore.instance.collection('users').doc(uid).collection('mail');

  @override
  Future<Map<String, Map<String, Object?>>> read() async => {
    for (final d in (await _c.get(const fs.GetOptions(source: fs.Source.server))).docs)
      d.id: {...d.data(), 'at': (d.data()['at'] as fs.Timestamp).millisecondsSinceEpoch},
  };
  @override
  Future<void> set(String id, Map<String, Object?> m) => _c.doc(id).set({...m, 'at': fs.Timestamp.fromMillisecondsSinceEpoch(m['at'] as int)});
  @override
  Future<void> delete(String id) => _c.doc(id).delete();
}

/// Keeps the waiting emails equal to the plan.
/// ponytail: with two phones on one account the last one to sync wins; give
/// each phone its own prefix if that is ever needed.
class MailSync {
  Map<String, Map<String, Object?>>? _have;
  bool _busy = false;

  void forget() => _have = null;

  Future<void> run(MailStore store, Map<String, Mail> want, DateTime now) async {
    if (_busy) return;
    _busy = true;
    try {
      final have = _have ??= await store.read();
      for (final e in want.entries) {
        final m = e.value.toJson();
        if (have[e.key]?.toString() == _ordered(m, have[e.key])) continue;
        await store.set(e.key, m);
        have[e.key] = m;
      }
      for (final id in have.keys.where((k) => !want.containsKey(k)).toList()) {
        // Something already due belongs to the server.
        if ((have[id]!['at'] as int) > now.millisecondsSinceEpoch) await store.delete(id);
        have.remove(id);
      }
    } catch (_) {
      _have = null;
      rethrow;
    } finally {
      _busy = false;
    }
  }

  /// Firestore returns fields in its own order.
  static String _ordered(Map<String, Object?> m, Map<String, Object?>? like) => {for (final k in (like ?? m).keys) k: m[k]}.toString();
}

/// Removes everything waiting, for turning emails off or deleting the account.
Future<void> clearMail(MailStore store) async {
  for (final id in (await store.read()).keys) {
    await store.delete(id);
  }
}
