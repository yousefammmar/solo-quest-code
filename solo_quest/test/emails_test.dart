import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:solo_quest/data/db.dart';
import 'package:solo_quest/data/repo.dart';
import 'package:solo_quest/domain/progress.dart';
import 'package:solo_quest/l10n/app_localizations.dart';
import 'package:solo_quest/services/emails.dart';
import 'package:solo_quest/services/notifications.dart';
import 'package:solo_quest/services/planner.dart';

import 'helpers.dart';

class MapMail implements MailStore {
  final data = <String, Map<String, Object?>>{};
  int writes = 0;
  bool offline = false;
  void _net() => offline ? throw StateError('offline') : null;
  @override
  Future<Map<String, Map<String, Object?>>> read() async {
    _net();
    return {for (final e in data.entries) e.key: e.value};
  }

  @override
  Future<void> set(String id, Map<String, Object?> mail) async {
    _net();
    writes++;
    data[id] = mail;
  }

  @override
  Future<void> delete(String id) async {
    _net();
    writes++;
    data.remove(id);
  }
}

void main() {
  late World w;
  setUp(() async {
    initZones();
    await initializeDateFormatting();
    // Monday 28 December 2026, 11:05 in Amman.
    w = World();
    await w.put({'place': place, 'remindWater': true, 'remindReflection': true, 'mailReminders': true, 'mailRecord': 'daily'});
  });
  tearDown(() => w.db.close());

  Stats stats(List<Reward> r) =>
      Stats(today: '2026-12-28', rewards: r, quests: const [], sessions: const [], workouts: const [], water: const [WaterLog(id: 1, ml: 1500, day: '2026-12-28', at: 0)], habits: const [], journal: 3, waterGoal: 2500);

  Future<Map<String, Mail>> plan({String? lang, Stats? s}) async {
    final i = await Scheduler(w.db, SilentPort(), () => w.now, () => w.zone).input();
    return planMail(
      PlanInput(now: i.now, zone: i.zone, settings: i.settings, l: lookupAppLocalizations(Locale(lang ?? 'en')), quests: i.quests, habits: i.habits, habitLogs: i.habitLogs, workouts: i.workouts, workoutLogs: i.workoutLogs),
      s ?? stats(await w.db.select(w.db.rewards).get()),
      done: {'2026-12-28': ['Read 20 pages']},
      badges: {'2026-12-28': ['bookworm']},
    );
  }

  test('reminders carry quests at their local time, never prayer, journal or water', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'Call home', day: '2026-12-28', minute: 900, reminder: 15));
    final p = await plan(), r = p.values.where((m) => m.kind == 'reminder').toList();
    expect(r, hasLength(1));
    expect(r.single.subject, contains('Call home'));
    expect(r.single.at, DateTime.utc(2026, 12, 28, 11, 45)); // 14:45 in Amman
    await w.repo.complete((await w.repo.view('q@once'))!);
    expect((await plan()).values.where((m) => m.kind == 'reminder'), isEmpty);
  });

  test('the record of a day leaves the next morning and lists what was done', () async {
    final m = (await plan())['record:2026-12-28:1']!;
    expect(m.at, DateTime.utc(2026, 12, 29, 5)); // 08:00 in Amman
    expect(m.subject, 'Your day: Monday 28 December');
    expect(m.lines, containsAll(['Quests finished: 1', '• Read 20 pages', 'Water: 1.5 L']));
    expect(m.lines.last, startsWith('New badges: '));
    // Still waiting before eight the next morning, gone after.
    w.now = DateTime.utc(2026, 12, 29, 4);
    expect(await plan(), contains('record:2026-12-28:1'));
    w.now = DateTime.utc(2026, 12, 29, 6);
    expect(await plan(), isNot(contains('record:2026-12-28:1')));
  });

  test('a week is one email, a day with nothing done is none', () async {
    await w.put({'mailRecord': 'weekly'});
    final p = await plan();
    expect(p.keys, ['record:2026-12-28:7']);
    expect(p.values.single.at, DateTime.utc(2027, 1, 4, 5));
    await w.put({'mailRecord': 'daily'});
    w.now = DateTime.utc(2026, 12, 30, 9);
    expect(await plan(), isEmpty);
  });

  test('Arabic text and off', () async {
    final m = (await plan(lang: 'ar'))['record:2026-12-28:1']!;
    expect((m.lang, m.subject.startsWith('يومك')), ('ar', true));
    await w.put({'mailRecord': 'off', 'mailReminders': false});
    expect(await plan(), isEmpty);
  });

  test('every email fits the server rules', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'x' * 120, day: '2026-12-28', minute: 900, reminder: 15));
    final i = await Scheduler(w.db, SilentPort(), () => w.now, () => w.zone).input();
    final p = planMail(i, stats(const []), done: {'2026-12-28': List.filled(500, 'y' * 1000)});
    for (final m in p.values) {
      expect(m.subject.length, lessThanOrEqualTo(300));
      expect(m.lines.length, lessThanOrEqualTo(60));
      expect(m.lines.join().length, lessThanOrEqualTo(12000));
      expect(m.toJson().keys.toSet(), {'at', 'kind', 'subject', 'lines', 'lang'});
    }
  });

  test('syncing writes only differences and leaves due mail to the server', () async {
    final store = MapMail(), sync = MailSync(), now = w.now;
    Mail at(int min, [String s = 'A']) => Mail(at: now.add(Duration(minutes: min)), kind: 'reminder', subject: s, lines: const ['b'], lang: 'en');
    await sync.run(store, {'1': at(5), '2': at(60)}, now);
    expect(store.writes, 2);
    await sync.run(store, {'1': at(5), '2': at(60)}, now);
    expect(store.writes, 2);
    await sync.run(store, {'2': at(60, 'B')}, now.add(const Duration(minutes: 6)));
    expect(store.data.keys, unorderedEquals(['1', '2']));
    expect(store.writes, 3);
    await sync.run(store, {}, now.add(const Duration(minutes: 6)));
    expect(store.data.keys, ['1']);
    // A failed run starts again from what is really online.
    store.offline = true;
    await expectLater(sync.run(store, {'3': at(90)}, now), throwsStateError);
    store.offline = false;
    await sync.run(store, {'3': at(90)}, now.add(const Duration(minutes: 6)));
    expect(store.data.keys, containsAll(['3']));
    await clearMail(store);
    expect(store.data, isEmpty);
  });
}
