import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';
import '../data/db.dart';
import '../data/repo.dart';
import '../data/settings.dart';

/// The PDF's example day, for screenshots only. Reached solely through
/// `--dart-define=DEMO=true`, lives in memory and is gone on restart.
class Demo {
  const Demo(this.clock, this.zone);
  final DateTime Function() clock;
  final tz.Location zone;
}

Future<Demo> seedDemo(AppDb db) async {
  final zone = tz.getLocation('Asia/Amman'), start = tz.TZDateTime(zone, 2026, 12, 28, 11, 5), real = DateTime.now();
  final d = Demo(() => start.add(DateTime.now().difference(real)), zone);
  const today = '2026-12-28';
  final repo = Repo(db, d.clock, () => zone);
  int at(String day, int minute) => tz.TZDateTime(zone, int.parse(day.substring(0, 4)), int.parse(day.substring(5, 7)), int.parse(day.substring(8)), minute ~/ 60, minute % 60).millisecondsSinceEpoch;

  await const AppSettings({
    'onboarded': true,
    'name': 'Yousef',
    'wake': 390,
    'sleep': 1395,
    'place': {'name': 'Amman, Jordan', 'lat': 31.9539, 'lng': 35.9106, 'zone': 'Asia/Amman', 'auto': true},
    'equipped': ['study_tome', 'hourglass', 'mana_flask', 'guild_cape'],
    'waterGoal': 2500,
    'trainingGoal': 40,
    'seenLevel': 12,
    'googleAccount': 'demo',
    'googleEmail': 'Demo data',
  }).save(db);

  // Nine active days ending yesterday, summing with today to the PDF's level.
  const perDay = [180, 240, 150, 290, 210, 260, 170, 220, 135];
  var turn = 0;
  Future<void> reward(String skill, int xp, String day) =>
      db.into(db.rewards).insert(RewardsCompanion.insert(source: 'demo:${turn++}', turn: 1, xp: xp, skill: skill, day: day, at: at(day, 600)));
  for (final (i, xp) in perDay.indexed) {
    await reward('intelligence', xp, addDays(today, i - 9));
  }
  final recent = perDay.fold(0, (a, b) => a + b);
  for (final MapEntry(:key, :value) in {'strength': 950, 'intelligence': 3990 - recent, 'focus': 1780, 'vitality': 1100, 'discipline': 2435, 'creativity': 580, 'social': 370}.entries) {
    await reward(key, value, '2026-12-01');
  }

  Future<void> quest(
    String id,
    String title, {
    String day = today,
    int? minute,
    String diff = 'normal',
    String skill = 'intelligence',
    int priority = 1,
    String kind = 'daily',
    String? deadline,
    String desc = '',
    int target = 1,
    int? reminder,
    List<String> steps = const [],
    String repeat = '',
    int duration = 60,
  }) => repo.saveQuest(
    QuestDraft(
      id: id,
      title: title,
      description: desc,
      kind: kind,
      day: kind == 'daily' ? day : null,
      minute: minute,
      duration: duration,
      difficulty: diff,
      skill: skill,
      priority: priority,
      deadline: deadline,
      target: target,
      reminder: reminder,
      steps: [for (final s in steps) (null, s)],
    ),
  );

  await quest(
    'thesis',
    'Revise thesis chapter',
    minute: 675,
    diff: 'hard',
    priority: 2,
    deadline: '2026-12-31',
    reminder: 15,
    desc: 'Tighten section 4.2 and check the figure numbers.',
    steps: ['Check figure numbers', 'Tighten section 4.2', 'Update references'],
  );
  await quest('slides', 'Prepare lecture slides', minute: 840, priority: 2);
  await quest('strength', 'Strength training', minute: 1080, diff: 'hard', skill: 'strength', priority: 2);
  await quest('read', 'Read 20 pages', minute: 1260, diff: 'easy', skill: 'intelligence', duration: 30);
  await quest('mail', 'Answer student emails', minute: 510, skill: 'social', diff: 'normal');
  await quest('plan', 'Plan the week', minute: 480, skill: 'discipline', diff: 'easy');
  await quest('viva', 'Prepare viva slides', day: '2026-12-31', minute: 600, diff: 'hard', skill: 'intelligence', deadline: '2026-12-31');
  await quest('walk', 'Long walk', day: '2027-01-01', minute: 960, skill: 'vitality');
  await quest('family', 'Family dinner', day: '2026-12-30', minute: 1140, skill: 'social');
  await quest('train3', 'Train three times', kind: 'weekly', skill: 'strength', diff: 'hard', target: 3);
  await quest('boss', 'Submit thesis draft', kind: 'boss', skill: 'intelligence', diff: 'epic', deadline: '2027-01-14', steps: ['Results chapter', 'Discussion', 'Final figures', 'Proofread']);
  for (final id in ['mail', 'plan']) {
    final v = await repo.view('$id@once');
    if (v != null) await repo.complete(v);
  }
  for (final (id, n) in [('thesis', 1), ('boss', 2)]) {
    final v = await repo.view('$id@once');
    for (final s in (v?.steps ?? const []).take(n)) {
      await repo.toggleStep((await repo.view('$id@once'))!, s.id);
    }
  }

  const water = [1900, 2500, 1600, 2600, 2100, 2500];
  for (final (i, ml) in water.indexed) {
    final day = addDays(today, i - 6);
    await db.into(db.waterLogs).insert(WaterLogsCompanion.insert(ml: ml, day: day, at: at(day, 900)));
  }
  for (final (i, ml) in const [250, 250, 500, 250].indexed) {
    await db.into(db.waterLogs).insert(WaterLogsCompanion.insert(ml: ml, day: today, at: at(today, 440 + i * 70)));
  }

  await db.batch((b) {
    b.insertAll(db.workouts, [
      WorkoutsCompanion.insert(id: 'push', title: 'Push day', kind: 'strength', day: const Value(today), minute: const Value(1080), duration: const Value(40)),
      WorkoutsCompanion.insert(id: 'morning', title: 'Morning walk', kind: 'walk', day: const Value(today), minute: const Value(420), duration: const Value(20)),
      WorkoutsCompanion.insert(id: 'stretch', title: 'Stretching', kind: 'stretch', weekdays: const Value(127), minute: const Value(1290), duration: const Value(10)),
    ]);
    b.insert(db.workoutLogs, WorkoutLogsCompanion.insert(id: 'morning@$today', workoutId: const Value('morning'), title: 'Morning walk', kind: 'walk', day: today, minutes: 20, at: at(today, 440)));
    for (final (i, (kind, title, m)) in const [('strength', 'Pull day', 45), ('walk', 'Long walk', 35), ('stretch', 'Stretching', 10), ('strength', 'Leg day', 40), ('walk', 'Evening walk', 25), ('rest', 'Rest day', 0)].indexed) {
      final day = addDays(today, i - 6);
      b.insert(db.workoutLogs, WorkoutLogsCompanion.insert(id: 'd$i@$day', title: title, kind: kind, day: day, minutes: m, at: at(day, 1080)));
    }
    b.insertAll(db.habits, [
      for (final (i, (id, title, unit, target, step, pose)) in const [
        ('h0', 'Reading', 'pages', 20, 5, 'reading'),
        ('h1', 'Studying', 'hours', 2, 1, 'studying'),
        ('h2', 'Walking', 'steps', 8000, 1000, 'running'),
        ('h3', 'Sleep early', 'Before 23:00', 1, 1, 'sleeping'),
        ('h4', 'Programming', 'minutes', 30, 10, 'thinking'),
        ('h5', 'Meditation', 'minutes', 10, 5, 'relaxing'),
      ].indexed)
        HabitsCompanion.insert(id: id, title: title, unit: unit, target: target, step: Value(step), pose: Value(pose), sort: Value(i)),
    ]);
    for (final (id, n) in const [('h0', 12), ('h1', 1), ('h2', 5400), ('h4', 30), ('h5', 0)]) {
      if (n > 0) b.insert(db.habitLogs, HabitLogsCompanion.insert(habitId: id, day: today, amount: n));
    }
    for (var i = 1; i < 7; i++) {
      b.insert(db.habitLogs, HabitLogsCompanion.insert(habitId: 'h0', day: addDays(today, -i), amount: 20 + i));
    }
    const focus = [50, 25, 75, 50, 100, 25, 50];
    for (final (i, m) in focus.indexed) {
      final day = addDays(today, i - 6);
      for (var k = 0; k < m ~/ 25; k++) {
        b.insert(
          db.sessions,
          SessionsCompanion.insert(id: 's$i-$k', kind: 'focus', title: const Value('Revise thesis chapter'), planned: 25 * 60000, startedAt: at(day, 500 + k * 30), status: 'done', day: day),
        );
      }
    }
    b.insertAll(db.journal, [
      JournalCompanion.insert(day: '2026-12-27', mood: const Value('great'), note: const Value('Finished the results section.'), updatedAt: at('2026-12-27', 1300)),
      JournalCompanion.insert(day: '2026-12-26', mood: const Value('okay'), note: const Value('Slow start, good evening walk.'), updatedAt: at('2026-12-26', 1300)),
    ]);
    b.insertAll(db.inbox, [
      InboxCompanion.insert(id: 'i1', kind: 'quest', title: 'Revise thesis chapter', body: 'Your quest is waiting.', route: '/quests', at: at(today, 660)),
      InboxCompanion.insert(id: 'i2', kind: 'water', title: 'Time for water', body: 'A glass now keeps you going.', route: '/water', at: at(today, 600)),
      InboxCompanion.insert(id: 'i3', kind: 'prayer', title: 'Fajr', body: 'Amman, Jordan', route: '/prayer', at: at(today, 310), read: const Value(true)),
    ]);
    b.insertAll(db.gCalendars, [GCalendarsCompanion.insert(account: 'demo', id: 'uni', name: 'University')]);
    for (final (id, title, day, from, to) in const [
      ('e1', 'Supervision meeting', today, 900, 960),
      ('e2', 'Network security', today, 990, 1050),
      ('e3', 'Lecture', '2026-12-30', 540, 630),
      ('e4', 'Team call', '2026-12-31', 840, 870),
    ]) {
      b.insert(
        db.gEvents,
        GEventsCompanion.insert(account: 'demo', calendarId: 'uni', id: id, title: title, day: day, endDay: day, start: Value(at(day, from)), end: Value(at(day, to))),
      );
    }
  });
  return d;
}
