import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';
import '../data/db.dart';
import '../data/settings.dart';
import '../domain/prayer.dart';
import '../domain/quests.dart';
import '../l10n/app_localizations.dart';
import '../l10n/names.dart';

/// One concrete alert. [key] names the occurrence, so [id] never changes.
class Planned {
  Planned({
    required this.key,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    required this.route,
    this.silent = false,
    this.occurrence,
  });
  final String key, kind, title, body, route;
  final tz.TZDateTime at;
  final bool silent;
  final String? occurrence;

  int get id => stableId(key);
  int get ms => at.millisecondsSinceEpoch;
  String get fingerprint => '$ms|$kind|$title|$body|$route|$silent';
  Map<String, Object?> toJson() => {'k': key, 'kind': kind, 'at': ms, 't': title, 'b': body, 'r': route, 'f': fingerprint};
}

/// FNV-1a folded to 31 bits: the same on every device, launch and isolate.
int stableId(String key) {
  var h = 0x811c9dc5;
  for (final c in key.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}

class PlanInput {
  PlanInput({
    required this.now,
    required this.zone,
    required this.settings,
    required this.l,
    this.quests = const [],
    this.habits = const [],
    this.habitLogs = const [],
    this.workouts = const [],
    this.workoutLogs = const [],
    this.waterToday = 0,
    this.session,
    this.snoozed = const {},
    this.horizonDays = 14,
    this.capacity = 300,
    this.prayerSlots = 140,
  });
  final DateTime now;
  final tz.Location zone;
  final AppSettings settings;
  final AppLocalizations l;

  /// Occurrences in the horizon, done ones included.
  final List<QuestView> quests;
  final List<Habit> habits;
  final List<HabitLog> habitLogs;
  final List<Workout> workouts;
  final List<WorkoutLog> workoutLogs;
  final int waterToday;
  final Session? session;

  /// Occurrence id to snooze deadline in UTC ms.
  final Map<String, int> snoozed;
  final int horizonDays, capacity, prayerSlots;
}

class Plan {
  Plan(this.items, this.through);
  final List<Planned> items;

  /// Last instant up to which prayer alerts are guaranteed to be queued.
  final DateTime? through;
}

/// Turns the whole app state into a bounded list of future alerts. Pure.
Plan planNotifications(PlanInput i) {
  final s = i.settings, l = i.l, today = localDay(i.now, i.zone);
  final prayers = <Planned>[], others = <Planned>[];
  bool soon(tz.TZDateTime t) => t.isAfter(i.now);
  // Quiet hours only silence ambient nudges. Prayer choices always win.
  bool quiet(int m) => s.quiet && inWindow(m, s.quietFrom, s.quietTo);

  final cfg = s.prayer;
  if (cfg != null && s.remindPrayer) {
    final start = localDay(i.now, cfg.zone);
    // Start a day early: a late Isha can belong to yesterday.
    for (var d = -1; d < i.horizonDays; d++) {
      final day = addDays(start, d), times = prayerTimes(cfg, day);
      for (final p in obligatory) {
        final mode = s.prayerAlert(p);
        if (mode == 'off') continue;
        final t = times[p]!, name = prayerName(l, p), clock = hhmm(minuteOf(t));
        final early = s.prayerAdvance(p);
        if (early > 0 && soon(t.subtract(Duration(minutes: early)))) {
          prayers.add(
            Planned(
              key: 'prayer:$day:$p:early',
              kind: 'prayer_early',
              at: t.subtract(Duration(minutes: early)),
              title: l.prayerSoon(name, early),
              body: '${cfg.place.name} · $clock',
              route: '/prayer',
              silent: mode == 'silent',
            ),
          );
        }
        if (soon(t)) {
          prayers.add(
            Planned(
              key: 'prayer:$day:$p',
              kind: 'prayer',
              at: t,
              title: name,
              body: '${cfg.place.name} · $clock',
              route: '/prayer',
              silent: mode == 'silent',
            ),
          );
        }
      }
    }
  }

  if (s.remindQuests) {
    for (final v in i.quests) {
      if (v.done || v.day == null) continue;
      if (v.minute != null && v.quest.reminder != null) {
        final due = at(v.day!, v.minute!, i.zone);
        final t = due.subtract(Duration(minutes: v.quest.reminder!));
        if (soon(t)) {
          others.add(
            Planned(
              key: 'quest:${v.id}',
              kind: 'quest',
              at: t,
              title: v.quest.reminder == 0 ? v.title : l.questAt(v.title, hhmm(v.minute!)),
              body: l.questReminderBody,
              route: '/quests/view/${Uri.encodeComponent(v.id)}',
              occurrence: v.id,
            ),
          );
        }
      }
      final sn = i.snoozed[v.id];
      if (sn != null) {
        final t = tz.TZDateTime.fromMillisecondsSinceEpoch(i.zone, sn);
        if (soon(t)) {
          others.add(
            Planned(
              key: 'snooze:${v.id}',
              kind: 'quest',
              at: t,
              title: v.title,
              body: l.questReminderBody,
              route: '/quests/view/${Uri.encodeComponent(v.id)}',
              occurrence: v.id,
            ),
          );
        }
      }
    }
  }

  for (var d = 0; d < i.horizonDays; d++) {
    final day = addDays(today, d), bit = 1 << (weekday(day) - 1);
    void add(String key, String kind, int minute, String title, String body, String route, {bool ambient = true}) {
      if (ambient && quiet(minute)) return;
      final t = at(day, minute, i.zone);
      if (soon(t)) others.add(Planned(key: key, kind: kind, at: t, title: title, body: body, route: route));
    }

    if (s.remindHabits) {
      for (final h in i.habits) {
        if (h.archived || h.reminder == null || h.weekdays & bit == 0) continue;
        if (i.habitLogs.any((x) => x.habitId == h.id && x.day == day && x.amount >= h.target)) continue;
        add('habit:${h.id}@$day', 'habit', h.reminder!, h.title, l.habitReminderBody, '/habits');
      }
    }
    if (s.remindTraining) {
      for (final w in i.workouts) {
        final onDay = w.weekdays == 0 ? w.day == day : w.weekdays & bit != 0;
        if (!onDay || w.kind == 'rest' || w.minute == null || w.reminder == null) continue;
        if (i.workoutLogs.any((x) => x.id == '${w.id}@$day')) continue;
        add('workout:${w.id}@$day', 'exercise', w.minute! - w.reminder!, w.title, l.trainingReminderBody(hhmm(w.minute!)), '/training');
      }
    }
    if (s.remindWater && !(d == 0 && i.waterToday >= s.waterGoal)) {
      for (var m = s.waterFrom; m <= s.waterTo; m += s.waterEvery < 15 ? 15 : s.waterEvery) {
        add('water:$day:$m', 'water', m, l.waterReminderTitle, l.waterReminderBody, '/water');
      }
    }
    if (s.remindReflection) {
      add('reflect:$day', 'reflection', s.reflectionAt, l.reflectionTitle, l.reflectionReminderBody, '/reflection', ambient: false);
    }
  }

  final ses = i.session;
  if (ses != null && ses.status == 'running' && ses.endsAt! > i.now.millisecondsSinceEpoch) {
    others.add(
      Planned(
        key: 'session:${ses.id}',
        kind: 'focus',
        at: tz.TZDateTime.fromMillisecondsSinceEpoch(i.zone, ses.endsAt!),
        title: l.sessionDoneTitle,
        body: ses.title.isEmpty ? l.sessionDoneBody : ses.title,
        route: ses.kind == 'workout' || ses.kind == 'walk' ? '/training' : '/focus',
      ),
    );
  }

  int byTime(Planned a, Planned b) => a.ms != b.ms ? a.ms.compareTo(b.ms) : a.key.compareTo(b.key);
  prayers.sort(byTime);
  others.sort(byTime);
  // One slot is kept for the "open me" note that ends a truncated queue.
  final room = i.capacity - 1;
  final keptPrayers = prayers.take(
    others.length < room - i.prayerSlots ? room - others.length : i.prayerSlots,
  ).toList();
  final keptOthers = others.take(room - keptPrayers.length).toList();
  final items = [...keptPrayers, ...keptOthers];
  DateTime? through;
  if (keptPrayers.isNotEmpty) {
    final last = keptPrayers.last.at;
    through = last;
    items.add(
      Planned(
        key: 'renew',
        kind: 'renew',
        at: last.add(const Duration(minutes: 5)),
        title: l.renewTitle,
        body: l.renewBody,
        route: '/prayer',
        silent: true,
      ),
    );
  }
  return Plan(items..sort(byTime), through);
}
