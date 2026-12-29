import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/platform.dart';
import '../app/actions.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/dates.dart';
import '../data/db.dart';
import '../data/repo.dart';
import '../l10n/app_localizations.dart';
import '../l10n/names.dart';
import '../motion/pacer.dart';
import '../scenery/stage.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'focus.dart' show SecondTicker;
import 'quest_editor.dart' show pickDay, pickWeekdays;

List<String> _letters(BuildContext c, String today) => [for (var i = 6; i >= 0; i--) weekdayLetter(c, addDays(today, -i))];

String _clock(WidgetRef ref, int ms) => hhmm(minuteOf(tz.TZDateTime.fromMillisecondsSinceEpoch(ref.read(zoneProvider)(), ms)));

// --- water ------------------------------------------------------------------

class WaterPage extends ConsumerWidget {
  const WaterPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), ml = ref.watch(waterTodayProvider), today = ref.watch(todayProvider);
    final logs = ref.rows(waterProvider).where((w) => w.day == today).toList(), x = ref.watch(statsProvider), repo = ref.read(repoProvider);
    return QuestPage(
      title: l.water,
      subtitle: l.glassSize(s.glass),
      children: [
        SizedBox(
          height: 218,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: l.waterOf(litres(ml), litres(s.waterGoal)),
                  child: _Bottle(s.waterGoal == 0 ? 0 : ml / s.waterGoal, s.motion),
                ),
              ),
              Expanded(child: Center(child: PoseImage(Companion.of(s.companion), Pose.drinkingWater, size: 200))),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text('${l.waterOf(litres(ml), litres(s.waterGoal))} ${l.litreUnit}', textAlign: TextAlign.center, style: context.h(28, w: 700)),
        const SizedBox(height: 8),
        tiles([for (final n in const [150, 250, 500]) PillButton('+$n ${l.ml}', tone: Tone.plain, onTap: () => drink(context, ref, n))]),
        Section(l.thisWeek),
        WeekBars(values: x.last7(x.waterByDay), labels: _letters(context, today), color: Tokens.water, height: 72, unit: l.ml),
        const SizedBox(height: 9),
        if (fullApp) RowsCard([
          InfoRow(
            icon: 'bell',
            title: l.reminders,
            sub: '${l.everyMinutes(spanText(l, Duration(minutes: s.waterEvery)))}, ${l.fromTo(hhmm(s.waterFrom), hhmm(s.waterTo))}',
            onTap: () => _reminders(context),
            trailing: InkSwitch(s.remindWater, label: l.reminders, onChanged: (v) => ref.put({'remindWater': v})),
          ),
        ]),
        const SizedBox(height: 9),
        RowsCard([
          InfoRow(
            title: l.dailyGoal,
            value: '${litres(s.waterGoal)} ${l.litreUnit}',
            onTap: () async {
              final v = await askNumber(context, l.dailyGoal, s.waterGoal, min: 250, max: 10000, unit: l.ml);
              if (v != null) await ref.put({'waterGoal': v});
            },
          ),
          InfoRow(
            title: l.glass,
            value: '${s.glass} ${l.ml}',
            onTap: () async {
              final v = await askNumber(context, l.glass, s.glass, min: 50, max: 1000, unit: l.ml);
              if (v != null) await ref.put({'glass': v});
            },
          ),
        ]),
        Section(l.today, trailing: logs.isEmpty ? null : LinkButton(l.undoLast, size: 12.5, minSize: 40, onTap: repo.undoWater)),
        if (logs.isEmpty)
          Text(l.noWaterYet, style: context.b(13, c: t.muted))
        else
          RowsCard([
            for (final w in logs)
              InfoRow(
                icon: 'drop',
                title: '${w.ml} ${l.ml}',
                sub: _clock(ref, w.at),
                trailing: Pressable(
                  onTap: () async {
                    await repo.deleteWater(w.id);
                    if (context.mounted) toast(context, l.removed, action: l.undo, onAction: () => repo.addWater(w.ml));
                  },
                  label: l.removeNamed('${w.ml} ${l.ml}'),
                  child: SizedBox(width: 44, height: 44, child: Center(child: InkIcon('close', size: 17, color: t.muted))),
                ),
              ),
          ]),
      ],
    );
  }

  Future<void> _reminders(BuildContext context) => openSheet<void>(
    context,
    (_) => Consumer(
      builder: (c, ref, _) {
        final l = c.l, s = ref.watch(settingsProvider);
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: [
            Text(l.reminders, style: c.h(20)),
            Section(l.howOften),
            Pills(items: {for (final m in const [60, 90, 120, 180]) m: spanText(l, Duration(minutes: m))}, value: s.waterEvery, fontSize: 12.5, onChanged: (v) => ref.put({'waterEvery': v})),
            const SizedBox(height: 12),
            tiles([
              Field(
                label: l.from,
                text: hhmm(s.waterFrom),
                onTap: () async {
                  final m = await pickMinute(c, s.waterFrom);
                  if (m != null) await ref.put({'waterFrom': m, if (m > s.waterTo) 'waterTo': m});
                },
              ),
              Field(
                label: l.until,
                text: hhmm(s.waterTo),
                onTap: () async {
                  final m = await pickMinute(c, s.waterTo);
                  if (m != null) await ref.put({'waterTo': m, if (m < s.waterFrom) 'waterFrom': m});
                },
              ),
            ]),
          ],
        );
      },
    ),
  );
}

/// Fills with a spring; the wave shares the scene clock and rests with it.
class _Bottle extends StatelessWidget {
  const _Bottle(this.level, this.mode);
  final double level;
  final MotionMode mode;
  @override
  Widget build(BuildContext context) => SceneStage(
    scene: 'plain',
    mode: mode,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: level.clamp(0, 1)),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (c, v, _) => CustomPaint(painter: _BottlePainter(v.clamp(0, 1), SceneScope.of(c), c.t)),
    ),
  );
}

class _BottlePainter extends CustomPainter {
  _BottlePainter(this.v, this.clock, this.t) : super(repaint: clock);
  final double v;
  final SceneClock? clock;
  final Tokens t;
  @override
  void paint(Canvas c, Size s) {
    final h = s.height, w = h * .485, x = (s.width - w) / 2;
    final edge = t.dark ? t.ink : const Color(0xFF17121F);
    final line = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;
    final cap = RRect.fromRectAndRadius(Rect.fromLTWH(x + w * .25, 3, w * .5, h * .075), const Radius.circular(6));
    final neck = Path()
      ..moveTo(x + w * .28, h * .08)
      ..lineTo(x + w * .28, h * .175)
      ..cubicTo(x + w * .26, h * .22, x + 2, h * .22, x + 2, h * .38)
      ..lineTo(x + 2, h * .9)
      ..quadraticBezierTo(x + 2, h - 3, x + 18, h - 3)
      ..lineTo(x + w - 18, h - 3)
      ..quadraticBezierTo(x + w - 2, h - 3, x + w - 2, h * .9)
      ..lineTo(x + w - 2, h * .38)
      ..cubicTo(x + w - 2, h * .22, x + w * .74, h * .22, x + w * .72, h * .175)
      ..lineTo(x + w * .72, h * .08)
      ..close();
    c.drawPath(neck, Paint()..color = t.card);
    if (v > 0) {
      c.save();
      c.clipPath(neck);
      final top = h - 3 - (h * .84) * v, k = (clock?.time ?? 0) * 1.6;
      final wave = Path()..moveTo(x, h);
      for (var i = 0.0; i <= w; i += 4) {
        wave.lineTo(x + i, top + sin(i / w * 2 * pi + k) * 4);
      }
      wave
        ..lineTo(x + w, h)
        ..close();
      c.drawPath(wave, Paint()..color = Tokens.water);
      c.restore();
    }
    c.drawPath(neck, line);
    c.drawRRect(cap, Paint()..color = t.primary);
    c.drawRRect(cap, line);
  }

  @override
  bool shouldRepaint(_BottlePainter o) => o.v != v || o.t != t;
}

// --- training ---------------------------------------------------------------

const workoutKinds = ['strength', 'walk', 'stretch', 'rest'];
String kindName(AppLocalizations l, String k) => switch (k) {
  'walk' => l.walk,
  'stretch' => l.stretch,
  'rest' => l.rest,
  _ => l.strength,
};
String _kindIcon(String k) => switch (k) {
  'walk' => 'flame',
  'stretch' => 'arrow',
  'rest' => 'moon',
  _ => 'dumbbell',
};

class TrainingPage extends ConsumerWidget {
  const TrainingPage({super.key});

  Future<void> _start(BuildContext context, WidgetRef ref, List<Workout> open) async {
    final l = context.l, today = ref.read(todayProvider);
    final pick = await choose(context, l.startWorkout, {
      for (final w in open) 'w:${w.id}': '${w.title} · ${l.spanMin(w.duration)}',
      for (final k in workoutKinds.take(3)) k: kindName(l, k),
    }, null);
    if (pick == null || !context.mounted) return;
    var title = '', kind = pick, minutes = 30;
    String? occurrence;
    if (pick.startsWith('w:')) {
      final w = open.firstWhere((w) => 'w:${w.id}' == pick);
      (title, kind, minutes, occurrence) = (w.title, w.kind, w.duration, '${w.id}@$today');
    } else {
      final m = await askNumber(context, kindName(l, pick), 30, max: 600, unit: l.minutes);
      if (m == null) return;
      (title, minutes) = (kindName(l, pick), m);
      if (kind == 'stretch') occurrence = 'stretch:${newId()}';
    }
    await ref.read(repoProvider).startSession(kind == 'walk' ? 'walk' : 'workout', minutes, occurrence: occurrence, title: title);
    buzz(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), today = ref.watch(todayProvider), c = Companion.of(s.companion);
    final repo = ref.read(repoProvider), all = ref.rows(workoutsProvider), logs = ref.rows(workoutLogsProvider), x = ref.watch(statsProvider);
    final plan = all.where((w) => w.weekdays == 0 ? w.day == today : w.weekdays & (1 << (weekday(today) - 1)) != 0).toList();
    final doneToday = {for (final g in logs) if (g.day == today) g.id: g}, start = weekStart(today);
    final extra = doneToday.values.where((g) => !plan.any((w) => '${w.id}@$today' == g.id)).toList();
    final open = plan.where((w) => w.kind != 'rest' && !doneToday.containsKey('${w.id}@$today')).toList();
    int count(String k) => logs.where((g) => g.kind == k && g.day.compareTo(start) >= 0 && g.day.compareTo(today) <= 0).length;
    final session = ref.watch(sessionProvider), active = session != null && (session.kind == 'walk' || session.kind == 'workout');

    WorkoutLog? done(Workout w) => doneToday['${w.id}@$today'];
    Future<void> toggle(Workout w) async {
      final id = '${w.id}@$today';
      if (doneToday.containsKey(id)) return repo.undoWorkout(id);
      await repo.logWorkout(id: id, workoutId: w.id, title: w.title, kind: w.kind, minutes: w.kind == 'rest' ? 0 : w.duration);
      buzz(ref);
      ref.read(reactionProvider.notifier).trigger(Pose.happy);
      if (context.mounted) toast(context, w.kind == 'rest' ? l.restLogged : l.workoutLogged, action: l.undo, onAction: () => repo.undoWorkout(id));
    }

    return QuestPage(
      title: l.training,
      subtitle: l.minutesToday(x.trainingByDay[today] ?? 0, s.trainingGoal),
      trailing: RoundButton('plus', color: Tokens.yellow, size: 46, label: l.addWorkout, onTap: () => editWorkout(context, ref)),
      children: [
        Container(
          height: 183,
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: t.outline, width: kOutline)),
          child: SceneStage(
            scene: s.scenery ?? s.theme,
            mode: s.motion,
            radius: 22,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomCenter,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CompanionView(companion: c, pose: Pose.exercising, size: 172),
                  const SizedBox(width: 12),
                  CompanionView(companion: c, pose: Pose.running, size: 136),
                ],
              ),
            ),
          ),
        ),
        if (active) ...[const SizedBox(height: 10), _ActiveWorkout(session)],
        Section(l.today),
        if (plan.isEmpty && extra.isEmpty)
          InkCard(child: Text(l.noTraining, textAlign: TextAlign.center, style: context.b(13.5, c: t.muted)))
        else
          RowsCard([
            for (final w in plan)
              InfoRow(
                icon: _kindIcon(w.kind),
                title: w.title,
                sub: done(w) != null
                    ? '${l.doneAt(_clock(ref, done(w)!.at))}${done(w)!.minutes > 0 ? ' · ${l.minutesN(done(w)!.minutes)}' : ''}'
                    : [if (w.kind != 'rest') l.minutesN(w.duration) else l.restCounts, if (w.minute != null) hhmm(w.minute!)].join(' · '),
                onTap: () => editWorkout(context, ref, w),
                trailing: CheckDot(doneToday.containsKey('${w.id}@$today'), label: l.completeNamed(w.title), onTap: () => toggle(w)),
              ),
            for (final g in extra)
              InfoRow(
                icon: _kindIcon(g.kind),
                title: g.title,
                sub: '${l.doneAt(_clock(ref, g.at))} · ${l.minutesN(g.minutes)}',
                trailing: CheckDot(true, label: l.undoNamed(g.title), onTap: () => repo.undoWorkout(g.id)),
              ),
          ]),
        const SizedBox(height: 9),
        tiles([
          StatTile('${count('strength')}', l.strength),
          StatTile('${count('walk')}', l.walks),
          StatTile('${count('stretch')}', l.stretch),
          StatTile('${count('rest')}', l.rest),
        ], gap: 8),
        Section(l.minutesThisWeek),
        WeekBars(values: x.last7(x.trainingByDay), labels: _letters(context, today), color: Tokens.green, height: 72, unit: l.minutes),
        const SizedBox(height: 11),
        if (!active) PillButton(l.startWorkout, onTap: () => _start(context, ref, open)),
        const SizedBox(height: 8),
        if (!logs.any((g) => g.day == today && g.kind == 'rest') && !plan.any((w) => w.kind == 'rest'))
          LinkButton(
            l.logRest,
            onTap: () async {
              await repo.logWorkout(id: 'rest@$today', title: l.restDay, kind: 'rest', minutes: 0);
              if (context.mounted) toast(context, l.restLogged, action: l.undo, onAction: () => repo.undoWorkout('rest@$today'));
            },
          ),
        RowsCard([
          InfoRow(
            title: l.dailyGoal,
            value: l.minutesN(s.trainingGoal),
            onTap: () async {
              final v = await askNumber(context, l.dailyGoal, s.trainingGoal, max: 600, unit: l.minutes);
              if (v != null) await ref.put({'trainingGoal': v});
            },
          ),
        ]),
        if (all.any((w) => !plan.contains(w))) ...[
          Section(l.schedule),
          RowsCard([
            for (final w in all.where((w) => !plan.contains(w)))
              InfoRow(
                icon: _kindIcon(w.kind),
                title: w.title,
                sub: w.weekdays == 0 ? (w.day == null ? '' : shortDay(context, w.day!)) : maskText(context, w.weekdays),
                onTap: () => editWorkout(context, ref, w),
              ),
          ]),
        ],
        if (logs.any((g) => g.day != today)) ...[
          Section(l.history),
          RowsCard([
            for (final g in logs.where((g) => g.day != today).take(20))
              InfoRow(icon: _kindIcon(g.kind), title: g.title, sub: '${shortDay(context, g.day)}${g.minutes > 0 ? ' · ${l.minutesN(g.minutes)}' : ''}'),
          ]),
        ],
      ],
    );
  }
}

String maskText(BuildContext c, int mask) =>
    mask == 127 ? c.l.everyDay : [for (var i = 0; i < 7; i++) if (mask & (1 << i) != 0) weekdayShort(c, addDays('2024-01-01', i))].join(', ');

class _ActiveWorkout extends ConsumerWidget {
  const _ActiveWorkout(this.s);
  final Session s;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, repo = ref.read(repoProvider), paused = s.status == 'paused';
    return InkCard(
      color: context.t.soft,
      child: Column(
        children: [
          Text(s.title, style: context.b(14.5, w: 900)),
          SecondTicker(
            running: !paused,
            builder: (c) => Text(clockSpan(remaining(ref, s)), style: c.h(38, w: 700)),
          ),
          tiles([
            PillButton(paused ? l.resume : l.pause, height: 44, tone: Tone.plain, onTap: () => paused ? repo.resumeSession(s) : repo.pauseSession(s)),
            PillButton(l.finish, height: 44, onTap: () => repo.settleSession(finishNow: true)),
          ]),
          LinkButton(l.cancel, minSize: 40, onTap: () => repo.cancelSession(s.id)),
        ],
      ),
    );
  }
}

Duration remaining(WidgetRef ref, Session s) =>
    Duration(milliseconds: s.status == 'paused' ? s.remaining! : max(0, s.endsAt! - ref.read(clockProvider)().millisecondsSinceEpoch));

Future<void> editWorkout(BuildContext context, WidgetRef ref, [Workout? w]) async {
  final l = context.l, today = ref.read(todayProvider), title = TextEditingController(text: w?.title ?? '');
  var kind = w?.kind ?? 'strength', mask = w?.weekdays ?? 0, minutes = w?.duration ?? 40;
  var day = w?.day ?? today, minute = w?.minute, reminder = w?.reminder, tried = false;
  await openSheet<void>(
    context,
    (_) => StatefulBuilder(
      builder: (c, set) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Text(w == null ? l.addWorkout : l.editWorkout, style: c.h(20)),
          const SizedBox(height: 8),
          Pills(items: {for (final k in workoutKinds) k: kindName(l, k)}, value: kind, fontSize: 12.5, onChanged: (v) => set(() => kind = v)),
          const SizedBox(height: 10),
          Field(label: l.name, hint: l.workoutHint, controller: title, onChanged: (_) => tried ? set(() {}) : null, error: tried && title.text.trim().isEmpty ? l.needName : null),
          tiles([
            Field(
              label: l.repeat,
              text: mask == 0 ? l.never : maskText(c, mask),
              onTap: () async {
                final r = await choose(c, l.repeat, {0: l.never, 127: l.everyDay, -1: l.chosenDays}, null);
                if (r == null || !c.mounted) return;
                final m = r == -1 ? await pickWeekdays(c, mask == 0 ? 1 << (weekday(day) - 1) : mask) : r;
                if (m != null) set(() => mask = m);
              },
            ),
            if (mask == 0)
              Field(
                label: l.date,
                text: shortDay(c, day),
                onTap: () async {
                  final d = await pickDay(c, day, today);
                  if (d != null) set(() => day = d);
                },
              ),
          ]),
          if (kind != 'rest')
            tiles([
              Field(
                label: l.duration,
                text: l.spanMin(minutes),
                onTap: () async {
                  final v = await askNumber(c, l.duration, minutes, max: 600, unit: l.minutes);
                  if (v != null) set(() => minutes = v);
                },
              ),
              Field(
                label: l.time,
                text: minute == null ? null : hhmm(minute!),
                hint: l.noTime,
                onTap: () async {
                  final m = await pickMinute(c, minute);
                  if (m != null) set(() => minute = m);
                },
              ),
              if (fullApp) Field(
                label: l.reminder,
                text: reminderText(l, reminder),
                onTap: () async {
                  final r = await choose(c, l.reminder, {for (final m in const [-1, 0, 10, 30, 60]) m: reminderText(l, m < 0 ? null : m)}, reminder ?? -1, note: minute == null ? l.reminderNeedsTime : null);
                  if (r != null) set(() => reminder = r < 0 ? null : r);
                },
              ),
            ]),
          PillButton(
            l.save,
            onTap: () async {
              if (title.text.trim().isEmpty) return set(() => tried = true);
              await ref
                  .read(repoProvider)
                  .saveWorkout(
                    WorkoutsCompanion.insert(
                      id: w?.id ?? newId(),
                      title: title.text.trim(),
                      kind: kind,
                      weekdays: Value(mask),
                      day: Value(mask == 0 ? day : null),
                      minute: Value(minute),
                      duration: Value(minutes),
                      reminder: Value(reminder),
                    ),
                  );
              if (c.mounted) Navigator.pop(c);
            },
          ),
          if (w != null)
            LinkButton(
              l.delete,
              onTap: () async {
                if (!await confirm(c, l.deleteWorkoutTitle, l.historyStays, l.delete, danger: true)) return;
                await ref.read(repoProvider).deleteWorkout(w.id);
                if (c.mounted) Navigator.pop(c);
              },
            ),
        ],
      ),
    ),
  );
}

// --- habits -----------------------------------------------------------------

const _habitColor = {
  'reading': Tokens.orange,
  'running': Tokens.green,
  'thinking': Tokens.pink,
  'relaxing': Tokens.teal,
  'drinking_water': Tokens.water,
  'exercising': Tokens.red,
};

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  /// Suggestions only. Nothing is created until one is tapped.
  List<(String, String, int, int, String, String)> _ideas(AppLocalizations l) => [
    (l.ideaReading, l.unitPages, 20, 5, 'reading', 'intelligence'),
    (l.ideaStudying, l.unitHours, 2, 1, 'studying', 'focus'),
    (l.ideaWalking, l.unitSteps, 8000, 1000, 'running', 'vitality'),
    (l.ideaSleep, l.unitBefore23, 1, 1, 'sleeping', 'vitality'),
    (l.ideaProgramming, l.minutes, 30, 10, 'thinking', 'creativity'),
    (l.ideaMeditation, l.minutes, 10, 5, 'relaxing', 'discipline'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, today = ref.watch(todayProvider), bit = 1 << (weekday(today) - 1), repo = ref.read(repoProvider);
    final c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    final all = ref.rows(habitsProvider).where((h) => !h.archived).toList(), due = all.where((h) => h.weekdays & bit != 0).toList();
    final amount = {for (final g in ref.rows(habitLogsProvider)) if (g.day == today) g.habitId: g.amount};
    final ideas = _ideas(l).where((i) => !all.any((h) => h.title == i.$1)).toList();
    return QuestPage(
      title: l.habits,
      subtitle: l.smallAndSteady,
      trailing: RoundButton('plus', color: Tokens.yellow, size: 46, label: l.addHabit, onTap: () => editHabit(context, ref)),
      children: [
        for (final h in due)
          () {
            final a = amount[h.id] ?? 0, done = a >= h.target;
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkCard(
                padding: const EdgeInsetsDirectional.fromSTEB(7, 4, 6, 4),
                onTap: () => _log(context, h),
                child: Row(
                  children: [
                    PoseImage(c, Pose.of(h.pose), size: 68),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.title, style: context.b(14.5, w: 900)),
                          Text(h.target == 1 ? h.unit : l.amountOf(_big(a), _big(h.target), h.unit), style: context.b(12.5, c: t.muted)),
                          const SizedBox(height: 4),
                          ProgressPill(a / h.target, color: _habitColor[h.pose] ?? t.primary),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    CheckDot(
                      done,
                      label: done ? l.undoNamed(h.title) : l.completeNamed(h.title),
                      onTap: () async {
                        await repo.logHabit(h, done ? 0 : h.target);
                        if (done) return;
                        buzz(ref);
                        ref.read(reactionProvider.notifier).trigger(h.pose == 'reading' ? Pose.reading : Pose.happy);
                      },
                    ),
                  ],
                ),
              ),
            );
          }(),
        if (all.length > due.length) ...[
          Section(l.notToday),
          RowsCard([for (final h in all.where((h) => !due.contains(h))) InfoRow(title: h.title, sub: maskText(context, h.weekdays), onTap: () => editHabit(context, ref, h))]),
        ],
        if (all.length < 3 && ideas.isNotEmpty) ...[
          Section(l.ideas),
          RowsCard([
            for (final i in ideas)
              InfoRow(
                leading: PoseImage(c, Pose.of(i.$5), size: 38),
                title: i.$1,
                sub: i.$3 == 1 ? i.$2 : '${_big(i.$3)} ${i.$2}',
                trailing: InkIcon('plus', size: 18, color: t.link, width: 2.8, label: l.add),
                onTap: () => repo.saveHabit(
                  HabitsCompanion.insert(id: newId(), title: i.$1, unit: i.$2, target: i.$3, step: Value(i.$4), pose: Value(i.$5), skill: Value(i.$6), sort: Value(all.length)),
                ),
              ),
          ]),
        ],
      ],
    );
  }

  static String _big(int n) => '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

  Future<void> _log(BuildContext context, Habit h) => openSheet<void>(
    context,
    (_) => Consumer(
      builder: (c, ref, _) {
        final l = c.l, today = ref.watch(todayProvider), repo = ref.read(repoProvider);
        final logs = {for (final g in ref.rows(habitLogsProvider)) if (g.habitId == h.id) g.day: g.amount}, a = logs[today] ?? 0;
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: [
            Text(h.title, style: c.h(20)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RoundButton('minus', size: 52, label: l.less, onTap: () => repo.logHabit(h, a - h.step)),
                Expanded(
                  child: Pressable(
                    onTap: () async {
                      final v = await askNumber(c, h.title, a, min: 0, max: 1000000, unit: h.unit);
                      if (v != null) await repo.logHabit(h, v);
                    },
                    child: Column(
                      children: [
                        Text(_big(a), style: c.h(34, w: 700)),
                        Text(l.ofGoal(_big(h.target), h.unit), textAlign: TextAlign.center, style: c.b(13, c: c.t.muted)),
                      ],
                    ),
                  ),
                ),
                RoundButton('plus', size: 52, color: Tokens.yellow, label: l.more, onTap: () => repo.logHabit(h, a + h.step)),
              ],
            ),
            Section(l.last7),
            WeekBars(values: [for (var i = 6; i >= 0; i--) logs[addDays(today, -i)] ?? 0], labels: _letters(c, today), color: _habitColor[h.pose] ?? c.t.primary, unit: h.unit),
            const SizedBox(height: 8),
            LinkButton(
              l.editHabit,
              onTap: () {
                Navigator.pop(c);
                editHabit(context, ref, h);
              },
            ),
          ],
        );
      },
    ),
  );
}

Future<void> editHabit(BuildContext context, WidgetRef ref, [Habit? h]) async {
  final l = context.l, repo = ref.read(repoProvider), title = TextEditingController(text: h?.title ?? ''), unit = TextEditingController(text: h?.unit ?? '');
  final count = ref.read(habitsProvider).value?.length ?? 0, comp = Companion.of(ref.read(settingsProvider).companion);
  var target = h?.target ?? 10, step = h?.step ?? 1, mask = h?.weekdays ?? 127, pose = h?.pose ?? 'happy', skill = h?.skill ?? 'discipline', tried = false;
  int? reminder = h?.reminder;
  await openSheet<void>(
    context,
    (_) => StatefulBuilder(
      builder: (c, set) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Text(h == null ? l.addHabit : l.editHabit, style: c.h(20)),
          const SizedBox(height: 8),
          SizedBox(
            height: 68,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final p in const ['happy', 'reading', 'studying', 'running', 'exercising', 'sleeping', 'thinking', 'relaxing', 'drinking_water', 'eating'])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: InkCard(radius: 16, padding: const EdgeInsets.all(4), color: pose == p ? c.t.soft : null, selected: pose == p, label: poseName(l, p), onTap: () => set(() => pose = p), child: PoseImage(comp, Pose.of(p), size: 52)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Field(label: l.name, controller: title, onChanged: (_) => tried ? set(() {}) : null, error: tried && title.text.trim().isEmpty ? l.needName : null),
          Field(label: l.unit, hint: l.unitHint, controller: unit, maxLength: 24),
          tiles([
            Field(
              label: l.target,
              text: '$target',
              onTap: () async {
                final v = await askNumber(c, l.target, target, max: 1000000);
                if (v != null) set(() => target = v);
              },
            ),
            Field(
              label: l.step,
              text: '$step',
              onTap: () async {
                final v = await askNumber(c, l.step, step, max: 1000000);
                if (v != null) set(() => step = v);
              },
            ),
          ]),
          tiles([
            Field(
              label: l.days,
              text: maskText(c, mask),
              onTap: () async {
                final m = await pickWeekdays(c, mask);
                if (m != null) set(() => mask = m);
              },
            ),
            if (fullApp) Field(
              label: l.reminder,
              text: reminder == null ? l.off : hhmm(reminder!),
              onTap: () async {
                if (reminder != null) return set(() => reminder = null);
                final m = await pickMinute(c, 20 * 60);
                if (m != null) set(() => reminder = m);
              },
            ),
          ]),
          Field(
            label: l.skill,
            text: skillName(l, skill),
            onTap: () async {
              final r = await choose(c, l.skill, {for (final k in skillIcon.keys) k: skillName(l, k)}, skill);
              if (r != null) set(() => skill = r);
            },
          ),
          PillButton(
            l.save,
            onTap: () async {
              if (title.text.trim().isEmpty) return set(() => tried = true);
              await repo.saveHabit(
                HabitsCompanion.insert(
                  id: h?.id ?? newId(),
                  title: title.text.trim(),
                  unit: unit.text.trim(),
                  target: target,
                  step: Value(step),
                  weekdays: Value(mask),
                  reminder: Value(reminder),
                  pose: Value(pose),
                  skill: Value(skill),
                  sort: Value(h?.sort ?? count),
                ),
              );
              if (c.mounted) Navigator.pop(c);
            },
          ),
          if (h != null)
            LinkButton(
              l.delete,
              onTap: () async {
                if (!await confirm(c, l.deleteHabitTitle, l.deleteHabitBody, l.delete, danger: true)) return;
                await repo.deleteHabit(h.id);
                if (c.mounted) Navigator.pop(c);
              },
            ),
        ],
      ),
    ),
  );
}
