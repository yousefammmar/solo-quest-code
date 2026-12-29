import 'dart:async';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;

import '../companion/resolver.dart';
import '../core/dates.dart';
import '../data/db.dart';
import '../data/repo.dart';
import '../data/settings.dart';
import '../domain/prayer.dart';
import '../domain/progress.dart';
import '../domain/quests.dart';
import '../services/google.dart';
import '../services/location.dart';
import '../services/notifications.dart';

/// Opt-in sample data for screenshots: `--dart-define=DEMO=true`.
const demoBuild = bool.fromEnvironment('DEMO');

final dbProvider = Provider<AppDb>((ref) => throw UnimplementedError('overridden in main'));
final clockProvider = Provider<Clock>((_) => DateTime.now);
final zoneProvider = Provider<tz.Location Function()>((_) => () => tz.local);
final portProvider = Provider<NotificationPort>((_) => LocalNotifications());
final authProvider = Provider((_) => GoogleAuth());
final httpProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});

final repoProvider = Provider((ref) => Repo(ref.watch(dbProvider), ref.watch(clockProvider), ref.watch(zoneProvider)));
final schedulerProvider = Provider(
  (ref) => Scheduler(ref.watch(dbProvider), ref.watch(portProvider), ref.watch(clockProvider), ref.watch(zoneProvider)),
);

/// One foreground fix; replaced in tests.
final locateProvider = Provider<Future<(Place?, LocationProblem?)> Function(String)>((_) => locate);

/// Loaded before the first frame; every change is saved at once.
final initialSettings = Provider<AppSettings>((_) => const AppSettings());

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettings);

  Future<void> put(Map<String, Object?> changes) {
    state = state.put(changes);
    return state.save(ref.read(dbProvider));
  }

  /// After a wipe. Nothing is written until the next change.
  void reset() => state = const AppSettings();
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

extension SettingsRef on WidgetRef {
  Future<void> put(Map<String, Object?> changes) => read(settingsProvider.notifier).put(changes);
}

// --- time -------------------------------------------------------------------

/// Refreshes on each wall-clock minute, never on animation ticks.
class MinuteNotifier extends Notifier<DateTime> {
  Timer? _timer;
  @override
  DateTime build() {
    ref.onDispose(() => _timer?.cancel());
    _arm();
    return ref.read(clockProvider)();
  }

  void _arm() {
    _timer?.cancel();
    final now = ref.read(clockProvider)();
    _timer = Timer(Duration(milliseconds: 60020 - (now.second * 1000 + now.millisecond)), refresh);
  }

  void refresh() {
    state = ref.read(clockProvider)();
    _arm();
  }
}

final minuteProvider = NotifierProvider<MinuteNotifier, DateTime>(MinuteNotifier.new);
final localNowProvider = Provider<tz.TZDateTime>((ref) => tz.TZDateTime.from(ref.watch(minuteProvider), ref.watch(zoneProvider)()));
final todayProvider = Provider<String>((ref) => dayKey(ref.watch(localNowProvider)));

// --- tables -----------------------------------------------------------------

StreamProvider<List<T>> _table<T>(Stream<List<T>> Function(AppDb) f) => StreamProvider((ref) => f(ref.watch(dbProvider)));

final questsProvider = _table((d) => d.select(d.quests).watch());
final stepsProvider = _table((d) => d.select(d.subtasks).watch());
final occurrencesProvider = _table((d) => d.select(d.occurrences).watch());
final rewardsProvider = _table((d) => d.select(d.rewards).watch());
final waterProvider = _table((d) => (d.select(d.waterLogs)..orderBy([(w) => OrderingTerm.desc(w.id)])).watch());
final workoutsProvider = _table((d) => d.select(d.workouts).watch());
final workoutLogsProvider = _table((d) => (d.select(d.workoutLogs)..orderBy([(w) => OrderingTerm.desc(w.at)])).watch());
final habitsProvider = _table((d) => (d.select(d.habits)..orderBy([(h) => OrderingTerm(expression: h.sort)])).watch());
final habitLogsProvider = _table((d) => d.select(d.habitLogs).watch());
final sessionsProvider = _table((d) => (d.select(d.sessions)..orderBy([(s) => OrderingTerm.desc(s.startedAt)])).watch());
final journalProvider = _table((d) => (d.select(d.journal)..orderBy([(s) => OrderingTerm.desc(s.day)])).watch());
final prayerLogsProvider = _table((d) => d.select(d.prayerLogs).watch());
final inboxProvider = _table((d) => (d.select(d.inbox)..orderBy([(s) => OrderingTerm.desc(s.at)])..limit(200)).watch());
final unlocksProvider = _table((d) => d.select(d.unlocks).watch());
final gCalendarsProvider = _table((d) => d.select(d.gCalendars).watch());
final gEventsProvider = _table((d) => d.select(d.gEvents).watch());
final outboxProvider = _table((d) => d.select(d.outbox).watch());
final scheduledThroughProvider = StreamProvider<int?>((ref) {
  final d = ref.watch(dbProvider);
  return (d.select(d.settings)..where((s) => s.key.equals('scheduledThrough')))
      .watchSingleOrNull()
      .map((s) => int.tryParse(s?.value ?? ''));
});

extension Rows on Ref {
  List<T> rows<T>(StreamProvider<List<T>> p) => watch(p).value ?? <T>[];
}

extension WidgetRows on WidgetRef {
  List<T> rows<T>(StreamProvider<List<T>> p) => watch(p).value ?? <T>[];
}

// --- quests -----------------------------------------------------------------

final questsReadyProvider = Provider<bool>(
  (ref) => ref.watch(questsProvider).hasValue && ref.watch(occurrencesProvider).hasValue && ref.watch(stepsProvider).hasValue,
);

/// Occurrences in an inclusive day range.
final rangeProvider = Provider.family<List<QuestView>, (String, String)>(
  (ref, r) => expand(
    quests: ref.rows(questsProvider),
    rows: ref.rows(occurrencesProvider),
    steps: ref.rows(stepsProvider),
    from: r.$1,
    to: r.$2,
  ),
);

final undatedProvider = Provider<List<QuestView>>(
  (ref) => expand(
    quests: ref.rows(questsProvider).where((q) => q.day == null).toList(),
    rows: ref.rows(occurrencesProvider),
    steps: ref.rows(stepsProvider),
    from: '9998-01-01',
    to: '9998-01-01',
    unscheduled: true,
  ),
);

/// Unfinished one-off work from the last two months; repeats simply start over.
final overdueProvider = Provider<List<QuestView>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(rangeProvider((addDays(today, -60), addDays(today, -1))))
      .where((v) => !v.done && !v.repeats && v.quest.kind == 'daily')
      .toList();
});

/// Today's daily quests plus anything finished today from another day.
final todayQuestsProvider = Provider<List<QuestView>>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(rangeProvider((today, today))).where((v) => v.quest.kind == 'daily').toList();
});

final weekliesProvider = Provider<List<QuestView>>((ref) {
  final start = weekStart(ref.watch(todayProvider));
  final all = ref.watch(rangeProvider((start, addDays(start, 6)))).where((v) => v.quest.kind == 'weekly');
  return {for (final v in all) v.quest.id: v}.values.toList();
});

/// Bosses stay until beaten, whatever their date.
final bossesProvider = Provider<List<QuestView>>((ref) {
  final rows = {for (final r in ref.rows(occurrencesProvider)) r.id: r}, steps = ref.rows(stepsProvider);
  return [
    for (final q in ref.rows(questsProvider))
      if (q.kind == 'boss' && !q.archived)
        QuestView(q, once, rows[occurrenceId(q.id, once)], steps.where((s) => s.questId == q.id).toList()..sort((a, b) => a.sort.compareTo(b.sort))),
  ];
});

final questViewProvider = Provider.family<QuestView?, String>((ref, id) {
  final cut = id.lastIndexOf('@');
  if (cut < 0) return null;
  final q = ref.rows(questsProvider).where((q) => q.id == id.substring(0, cut)).firstOrNull;
  if (q == null) return null;
  final steps = ref.rows(stepsProvider).where((s) => s.questId == q.id).toList()..sort((a, b) => a.sort.compareTo(b.sort));
  return QuestView(q, id.substring(cut + 1), ref.rows(occurrencesProvider).where((o) => o.id == id).firstOrNull, steps);
});

final doneProvider = Provider<List<QuestView>>((ref) {
  final quests = {for (final q in ref.rows(questsProvider)) q.id: q}, steps = ref.rows(stepsProvider);
  final rows = ref.rows(occurrencesProvider).where((o) => o.doneAt != null && quests.containsKey(o.questId)).toList()
    ..sort((a, b) => b.doneAt!.compareTo(a.doneAt!));
  return [
    for (final o in rows) QuestView(quests[o.questId]!, o.originalDay, o, steps.where((s) => s.questId == o.questId).toList()),
  ];
});

// --- progress ---------------------------------------------------------------

final statsProvider = Provider<Stats>((ref) {
  final zone = ref.watch(zoneProvider)();
  final habits = {for (final h in ref.rows(habitsProvider)) h.id: h};
  return Stats(
    today: ref.watch(todayProvider),
    rewards: ref.rows(rewardsProvider),
    quests: [
      for (final v in ref.watch(doneProvider))
        QuestDone(
          v.row!.doneDay!,
          v.quest.kind,
          v.quest.skill,
          minuteOf(tz.TZDateTime.fromMillisecondsSinceEpoch(zone, v.row!.doneAt!)),
          v.quest.duration,
        ),
    ],
    sessions: ref.rows(sessionsProvider),
    workouts: ref.rows(workoutLogsProvider),
    water: ref.rows(waterProvider),
    habits: [
      for (final l in ref.rows(habitLogsProvider))
        if (habits[l.habitId] != null) (habits[l.habitId]!, l),
    ],
    journal: ref.rows(journalProvider).length,
    waterGoal: ref.watch(settingsProvider.select((s) => s.waterGoal)),
  );
});

/// Everything [Stats] is made of has loaded, so a change means a real event.
final statsReadyProvider = Provider<bool>(
  (ref) =>
      ref.watch(rewardsProvider).hasValue &&
      ref.watch(questsReadyProvider) &&
      ref.watch(sessionsProvider).hasValue &&
      ref.watch(workoutLogsProvider).hasValue &&
      ref.watch(waterProvider).hasValue &&
      ref.watch(habitsProvider).hasValue &&
      ref.watch(habitLogsProvider).hasValue &&
      ref.watch(journalProvider).hasValue &&
      ref.watch(unlocksProvider).hasValue,
);

final waterTodayProvider = Provider<int>((ref) {
  final today = ref.watch(todayProvider);
  return ref.rows(waterProvider).where((w) => w.day == today).fold(0, (a, w) => a + w.ml);
});

final sessionProvider = Provider<Session?>(
  (ref) => ref.rows(sessionsProvider).where((s) => s.status == 'running' || s.status == 'paused').firstOrNull,
);

// --- prayer -----------------------------------------------------------------

final nextPrayerProvider = Provider<NextPrayer?>((ref) {
  final cfg = ref.watch(settingsProvider.select((s) => s.prayer));
  return cfg == null ? null : nextPrayer(cfg, ref.watch(minuteProvider));
});

// --- companion --------------------------------------------------------------

/// Brief, debounced, user-triggered poses. Restores the resolver's state after.
class ReactionNotifier extends Notifier<Reaction?> {
  late final _gate = ReactionGate(ref.read(clockProvider));
  Timer? _timer;
  @override
  Reaction? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void trigger(Pose p) {
    if (!_gate.trigger(p)) return;
    state = _gate.current;
    _timer?.cancel();
    _timer = Timer(ReactionGate.hold, () => state = null);
  }

  void clear() {
    _timer?.cancel();
    state = null;
  }
}

final reactionProvider = NotifierProvider<ReactionNotifier, Reaction?>(ReactionNotifier.new);

/// The soonest companion-relevant reminder.
final nextReminderProvider = Provider<(String, DateTime)?>((ref) {
  final s = ref.watch(settingsProvider), now = ref.watch(localNowProvider), today = ref.watch(todayProvider);
  (String, DateTime)? best;
  void offer(String kind, DateTime t) {
    if (t.isAfter(now) && (best == null || t.isBefore(best!.$2))) best = (kind, t);
  }

  final zone = ref.watch(zoneProvider)();
  if (s.remindQuests) {
    for (final v in ref.watch(todayQuestsProvider)) {
      if (!v.done && v.minute != null && v.quest.reminder != null) offer('quest', at(today, v.minute!, zone));
    }
  }
  if (s.remindWater && ref.watch(waterTodayProvider) < s.waterGoal) {
    for (var m = s.waterFrom; m <= s.waterTo; m += s.waterEvery < 15 ? 15 : s.waterEvery) {
      offer('water', at(today, m, zone));
    }
  }
  return best;
});

final poseProvider = Provider<Pose>((ref) {
  final s = ref.watch(settingsProvider), now = ref.watch(localNowProvider), today = ref.watch(todayProvider);
  final quests = ref.watch(todayQuestsProvider), minute = minuteOf(now), next = ref.watch(nextReminderProvider);
  final open = quests.where((v) => !v.done).toList();
  final wroteToday = ref.rows(journalProvider).any((j) => j.day == today && (j.wentWell.isNotEmpty || j.tomorrow.isNotEmpty));
  return resolvePose(
    CompanionContext(
      now: now,
      reaction: ref.watch(reactionProvider),
      session: ref.watch(sessionProvider)?.kind,
      reminder: next?.$1,
      reminderAt: next?.$2,
      sleepFrom: s.sleep,
      wakeAt: s.wake,
      firstMorningOpen: minute < 11 * 60 && s.morningSeen != today,
      openQuests: open.length,
      doneQuests: quests.length - open.length,
      pendingPriority: open.any((v) => v.quest.priority == 2),
      morningPlan: open.isNotEmpty && inWindow(minute, s.wake, s.wake + 150),
      eveningReview: !wroteToday && inWindow(minute, s.reflectionAt - 60, s.sleep),
    ),
  )!;
});

/// A light tap, when wanted.
void buzz(WidgetRef ref) {
  if (ref.read(settingsProvider).haptics) HapticFeedback.lightImpact();
}
