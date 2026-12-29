import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/data/db.dart';
import 'package:solo_quest/data/repo.dart';
import 'package:solo_quest/domain/quests.dart';
import 'package:solo_quest/domain/recurrence.dart';

import 'helpers.dart';

void main() {
  setUpAll(initZones);
  late World w;
  setUp(() => w = World());
  tearDown(() => w.db.close());

  Future<List<QuestView>> range(String a, String b) async =>
      expand(quests: await w.db.select(w.db.quests).get(), rows: await w.db.select(w.db.occurrences).get(), steps: await w.db.select(w.db.subtasks).get(), from: a, to: b);

  test('XP: complete, undo and complete again never doubles', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28', difficulty: 'hard'));
    Future<QuestView> v() async => (await w.repo.view('q@once'))!;
    expect(await w.repo.complete(await v()), isTrue);
    expect(await w.xp(), 50);
    final stale = await v();
    expect(await w.repo.complete(stale), isFalse);
    expect(await w.xp(), 50);
    await w.repo.undo(await v());
    await w.repo.undo(await v());
    expect(await w.xp(), 0);
    await w.repo.complete(await v());
    expect(await w.xp(), 50);
  });

  test('a burst of taps awards once', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28'));
    final v = (await w.repo.view('q@once'))!;
    await Future.wait([for (var i = 0; i < 12; i++) w.repo.complete(v)]);
    expect(await w.xp(), 25);
  });

  test('a target of three needs three completions', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'Train', kind: 'weekly', target: 3, difficulty: 'hard'));
    for (var i = 1; i <= 3; i++) {
      final v = (await range('2026-12-28', '2027-01-03')).singleWhere((v) => v.quest.id == 'q');
      expect(await w.repo.complete(v), i == 3);
    }
    expect(await w.xp(), 50);
  });

  test('recurring occurrences are independent; moving one keeps the series', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'Read', day: '2026-12-28', recurrence: const Recurrence(Freq.daily)));
    var r = await range('2026-12-28', '2026-12-31');
    expect(r, hasLength(4));
    await w.repo.complete(r[0]);
    await w.repo.reschedule(r[1], '2026-12-31', 600);
    await w.repo.skip(r[2]);
    r = await range('2026-12-28', '2026-12-31');
    expect(r.map((v) => (v.day, v.done)).toList()..sort((a, b) => a.$1!.compareTo(b.$1!)), [('2026-12-28', true), ('2026-12-31', false), ('2026-12-31', false)]);
    expect(await range('2027-01-01', '2027-01-02'), hasLength(2));
  });

  test('editing the future keeps finished history', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'Old', day: '2026-12-26', recurrence: const Recurrence(Freq.daily)));
    for (final v in await range('2026-12-26', '2026-12-27')) {
      await w.repo.complete(v);
    }
    final v = (await range('2026-12-28', '2026-12-28')).single;
    final d = QuestDraft.from(v)..title = 'New';
    await w.repo.saveQuest(d, editing: v);
    expect((await range('2026-12-26', '2026-12-29')).map((v) => v.title), ['Old', 'Old', 'New', 'New']);
    expect(await w.xp(), 50);
  });

  test('editing one day leaves the rest alone', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'Old', day: '2026-12-28', recurrence: const Recurrence(Freq.daily)));
    final v = (await range('2026-12-29', '2026-12-29')).single;
    await w.repo.saveQuest(QuestDraft.from(v)..title = 'Special', editing: v, scope: EditScope.one);
    expect((await range('2026-12-28', '2026-12-30')).map((v) => v.title), ['Old', 'Special', 'Old']);
  });

  test('water, habits and workouts settle to one award a day', () async {
    await w.repo.saveHabit(HabitsCompanion.insert(id: 'h', title: 'Read', unit: 'pages', target: 20));
    final h = (await w.db.select(w.db.habits).get()).single;
    for (final n in [5, 20, 25, 10, 20]) {
      await w.repo.logHabit(h, n);
    }
    expect(await w.xp(), 10);
    for (var i = 0; i < 2; i++) {
      await w.repo.logWorkout(id: 'a@2026-12-28', title: 'Walk', kind: 'walk', minutes: 30);
    }
    expect(await w.xp(), 35);
    await w.repo.undoWorkout('a@2026-12-28');
    expect(await w.xp(), 10);
    await w.repo.addWater(250);
    await w.repo.addWater(500);
    await w.repo.undoWater();
    expect((await w.db.select(w.db.waterLogs).get()).single.ml, 250);
  });

  group('focus', () {
    test('survives the app being gone and rewards once on return', () async {
      await w.repo.startSession('focus', 25, title: 'Thesis');
      w.pass(const Duration(hours: 3));
      final s = await w.repo.settleSession();
      expect(s, isNotNull);
      expect(await w.repo.settleSession(), isNull);
      expect(await w.xp(), 20);
      final row = (await w.db.select(w.db.sessions).get()).single;
      expect(row.status, 'done');
    });
    test('pause holds the time however long it lasts', () async {
      await w.repo.startSession('focus', 25);
      w.pass(const Duration(minutes: 10));
      await w.repo.pauseSession((await w.repo.activeSession())!);
      w.pass(const Duration(hours: 5));
      expect(await w.repo.settleSession(), isNull);
      final p = (await w.repo.activeSession())!;
      expect(p.remaining, 15 * 60000);
      await w.repo.resumeSession(p);
      w.pass(const Duration(minutes: 14));
      expect(await w.repo.settleSession(), isNull);
      w.pass(const Duration(minutes: 1));
      expect(await w.repo.settleSession(), isNotNull);
    });
    test('cancelled earns nothing; only one session runs', () async {
      await w.repo.startSession('focus', 25);
      final second = await w.repo.startSession('short', 5);
      expect((await w.repo.activeSession())!.id, second);
      await w.repo.cancelSession(second);
      w.pass(const Duration(hours: 1));
      expect(await w.repo.settleSession(), isNull);
      expect(await w.xp(), 0);
    });
    test('a scheduled stretch logged by the timer stays a stretch', () async {
      await w.repo.saveWorkout(WorkoutsCompanion.insert(id: 's', title: 'Stretch', kind: 'stretch', duration: const Value(10)));
      await w.repo.startSession('workout', 10, occurrence: 's@2026-12-28', title: 'Stretch');
      w.pass(const Duration(minutes: 10));
      await w.repo.settleSession();
      final g = (await w.db.select(w.db.workoutLogs).get()).single;
      expect((g.id, g.kind, g.minutes), ('s@2026-12-28', 'stretch', 10));
    });
  });

  test('export has everything personal but no calendar cache', () async {
    await w.repo.saveJournal('2026-12-28', const JournalCompanion(note: Value('private')));
    await w.repo.togglePrayer('2026-12-28', 'fajr', true);
    final j = jsonDecode(await w.repo.exportJson()) as Map<String, dynamic>;
    expect((j['journal'] as List).single['note'], 'private');
    expect(j['prayer_logs'], hasLength(1));
    expect(j.keys.where((k) => k.startsWith('g_') || k == 'outbox'), isEmpty);
  });

  test('prayer log never earns XP', () async {
    await w.repo.togglePrayer('2026-12-28', 'fajr', true);
    expect(await w.xp(), 0);
  });

  test('deleting a quest keeps the XP; wiping removes everything', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28'));
    await w.repo.complete((await w.repo.view('q@once'))!);
    await w.repo.deleteQuest('q');
    expect(await w.xp(), 25);
    await w.db.wipe();
    for (final t in w.db.allTables) {
      expect(await w.db.select(t).get(), isEmpty, reason: t.actualTableName);
    }
  });
}
