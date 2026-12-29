import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/actions.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/dates.dart';
import '../domain/quests.dart';
import '../l10n/app_localizations.dart';
import '../l10n/names.dart';
import '../scenery/painters.dart';
import '../scenery/stage.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'calendar_items.dart';
import 'quest_editor.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      warmUp(context, Companion.of(ref.read(settingsProvider).companion), 170);
      // The waking-up pose belongs to the first open of a local day.
      Future.delayed(const Duration(seconds: 8), () {
        if (mounted) ref.put({'morningSeen': ref.read(todayProvider)});
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t;
    final now = ref.watch(localNowProvider), today = ref.watch(todayProvider), name = ref.watch(settingsProvider.select((s) => s.name));
    final h = now.hour;
    final greet = h < 5 || h >= 22
        ? l.goodNight
        : h < 12
        ? l.goodMorning
        : h < 17
        ? l.goodAfternoon
        : l.goodEvening;
    final unread = ref.rows(inboxProvider).any((i) => !i.read);
    final stats = ref.watch(statsProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              key: const PageStorageKey('home'),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(longDay(context, today), style: context.b(12.5, c: t.muted)),
                          Semantics(
                            header: true,
                            child: Text(name.isEmpty ? '$greet!' : l.greetName(greet, name), maxLines: 2, overflow: TextOverflow.ellipsis, style: context.h(22, w: 600)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    RoundButton('gear', label: l.settings, size: 40, iconSize: 19, onTap: () => context.push('/settings')),
                    const SizedBox(width: 7),
                    RoundButton('bell', label: unread ? l.notificationsNew : l.notifications, badge: unread, onTap: () => context.push('/notifications')),
                  ],
                ),
                const SizedBox(height: 7),
                Pressable(
                  onTap: () => context.go('/hero'),
                  label: l.levelSummary(stats.level.level, stats.level.into, stats.level.need, stats.streak),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                        decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(10)),
                        child: Text(l.lv(stats.level.level), style: context.h(12.5, c: t.onChip, w: 600)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: ProgressPill(stats.level.fraction, key: xpBarKey)),
                      const SizedBox(width: 8),
                      Text('${groupDigits(stats.level.into)} XP', style: context.b(12.5, w: 800)),
                      const SizedBox(width: 9),
                      InkIcon('flame', size: 15, fill: const Color(0xFFFF9A4A), width: 2.4, color: t.dark ? const Color(0xFFFFD9BC) : t.outline),
                      const SizedBox(width: 2),
                      Text(l.nDays(stats.streak), style: context.b(12.5, w: 800)),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                const HomeScene(),
                const SizedBox(height: 9),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      Expanded(child: _PrayerCard()),
                      SizedBox(width: 9),
                      Expanded(child: _QuestCard()),
                    ],
                  ),
                ),
                const _TopThree(),
                const _NextEvents(),
                const SizedBox(height: 9),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      Expanded(child: _WaterCard()),
                      SizedBox(width: 9),
                      Expanded(child: _TrainingCard()),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                PillButton(
                  l.quickAdd,
                  icon: 'plus',
                  height: 46,
                  onTap: () => editQuest(context, day: today),
                ),
                Section(l.moreForToday),
                const _More(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String groupDigits(int n) => '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

String speech(AppLocalizations l, Pose p, String theme) => switch (p) {
  Pose.sleeping => l.sayNight,
  Pose.wakingUp => l.sayMorning,
  Pose.happy => l.sayDone,
  Pose.excited => l.sayUnlock,
  Pose.celebrating => l.sayMilestone,
  Pose.studying => l.sayFocus,
  Pose.reading => l.sayReading,
  Pose.drinkingWater => l.sayWater,
  Pose.running || Pose.exercising => l.sayMove,
  Pose.eating => l.sayMeal,
  Pose.thinking => l.sayEmpty,
  Pose.encouraging => l.sayPending,
  Pose.holdingClock => l.saySoon,
  Pose.holdingBottle => l.sayThirsty,
  Pose.holdingChecklist => l.sayPlan,
  _ => switch (theme) {
    'night' => l.sayThemeNight,
    'garden' => l.sayThemeGarden,
    'summit' => l.sayThemeSummit,
    'pastel' => l.sayThemePastel,
    _ => l.sayThemeCloud,
  },
};

/// The illustrated scene: scenery, companion and one short line.
class HomeScene extends ConsumerWidget {
  const HomeScene({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), pose = ref.watch(poseProvider), l = context.l, t = context.t;
    final scene = s.scenery ?? s.theme, c = Companion.of(s.companion);
    final minute = ref.watch(localNowProvider.select((n) => n.hour * 60 + n.minute));
    final light = s.followTime ? lightAt(minute) : (t.dark && scene != 'night' ? DayLight.night : DayLight.day);
    return Container(
      height: 179,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.outline, width: kOutline),
      ),
      child: SceneStage(
        scene: scene,
        mode: s.motion,
        light: light,
        radius: 22,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 14,
              bottom: 0,
              child: CompanionView(
                companion: c,
                pose: pose,
                size: 172,
                label: l.companionLabel(companionName(l, c), poseName(l, pose.key)),
                onTap: () {
                  buzz(ref);
                  ref.read(reactionProvider.notifier).trigger(Pose.happy);
                },
              ),
            ),
            PositionedDirectional(
              end: 12,
              top: 12,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.4, child: SpeechBubble(speech(l, pose, s.theme), key: ValueKey(pose))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String companionName(AppLocalizations l, Companion c) => c == Companion.personal ? l.myCharacter : c.label;

class _PrayerCard extends ConsumerWidget {
  const _PrayerCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, next = ref.watch(nextPrayerProvider);
    final place = ref.watch(settingsProvider.select((s) => s.place));
    return InkCard(
      padding: const EdgeInsets.fromLTRB(13, 9, 10, 8),
      onTap: () => context.go('/prayer'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkIcon('pin', size: 13, width: 2.4, color: t.ink),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  place == null ? l.nextPrayer : '${l.nextPrayer} · ${cityName(l, place.name).split(RegExp('[,،]')).first}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.b(11.5, w: 800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          if (next == null) ...[
            Text(l.setLocation, style: context.h(17, w: 600)),
            Text(l.setLocationHint, style: context.b(12, c: t.muted)),
          ] else ...[
            FittedBox(child: Text('${prayerName(l, next.name)} ${hhmm(minuteOf(next.time))}', style: context.h(19, w: 600))),
            Text(l.inSpan(spanText(l, next.time.difference(ref.watch(minuteProvider)))), style: context.b(12.5, c: t.muted)),
          ],
        ],
      ),
    );
  }
}

class _QuestCard extends ConsumerWidget {
  const _QuestCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, all = ref.watch(todayQuestsProvider), done = all.where((v) => v.done).toList();
    final today = ref.watch(todayProvider);
    final xp = ref.watch(statsProvider.select((s) => s.xpByDay[today] ?? 0));
    return InkCard(
      padding: const EdgeInsets.fromLTRB(13, 9, 13, 11),
      onTap: () => context.go('/quests'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.dailyQuests, style: context.b(11.5, w: 800))),
              Text(l.countOf(done.length, all.length), style: context.b(11.5, w: 800)),
            ],
          ),
          Text(xpText(xp), style: context.h(19, w: 600)),
          ProgressPill(all.isEmpty ? 0 : done.length / all.length, height: 11),
        ],
      ),
    );
  }
}

class _TopThree extends ConsumerWidget {
  const _TopThree();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider.select((s) => s.companion));
    final today = ref.watch(todayProvider), items = topThree(ref.watch(todayQuestsProvider));
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: Text(l.topThree, style: context.h(16, w: 500))),
              ),
              LinkButton(l.seeAll, size: 12.5, minSize: 40, onTap: () => context.go('/quests')),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 41),
          child: items.isEmpty
              ? InkCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l.topThreeEmpty, style: context.b(13.5, c: t.muted)),
                      ),
                      LinkButton(l.addQuest, onTap: () => editQuest(context, day: today)),
                    ],
                  ),
                )
              : RowsCard([
                  for (final (i, v) in items.indexed)
                    Pressable(
                      onTap: () => context.push('/quests/view/${Uri.encodeComponent(v.id)}'),
                      scale: .985,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 13, end: 2),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 42),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                child: Text('${i + 1}', style: context.h(15, w: 700, c: t.link)),
                              ),
                              Expanded(
                                child: Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.b(14, w: 800, height: 1.15)),
                              ),
                              const SizedBox(width: 6),
                              if (v.minute != null) Text(hhmm(v.minute!), style: context.b(12.5, c: t.muted)),
                              const SizedBox(width: 7),
                              Tag(xpText(v.xp)),
                              Builder(
                                builder: (c) => SizedBox(
                                  height: 42,
                                  child: OverflowBox(
                                    maxHeight: 48,
                                    maxWidth: 48,
                                    minWidth: 48,
                                    child: CheckDot(false, size: 27, label: l.completeNamed(v.title), onTap: () => completeQuest(c, ref, v)),
                                  ),
                                ).constrainWidth(48),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ]),
        ),
        if (items.isNotEmpty)
          PositionedDirectional(
            end: 56,
            top: 3,
            child: IgnorePointer(
              child: ClipRect(
                child: Align(alignment: Alignment.topCenter, heightFactor: .74, child: PoseImage(Companion.of(s), Pose.peeking, size: 54)),
              ),
            ),
          ),
      ],
    );
  }
}

extension on Widget {
  Widget constrainWidth(double w) => SizedBox(width: w, child: this);
}

class _NextEvents extends ConsumerWidget {
  const _NextEvents();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(minuteProvider).millisecondsSinceEpoch, today = ref.watch(todayProvider), l = context.l;
    final next = ref.watch(calendarProvider((today, addDays(today, 1)))).where((e) => e.kind == ItemKind.event && (e.end ?? 0) > now).take(2).toList();
    if (next.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: tiles([
        for (final e in next)
          InkCard(
            radius: 17,
            padding: const EdgeInsetsDirectional.fromSTEB(9, 6, 8, 6),
            onTap: () => context.go('/calendar?day=${e.day}'),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 28,
                  decoration: BoxDecoration(color: e.color, borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.b(12.5, w: 800)),
                      Text('${e.day == today ? '' : '${l.tomorrow} '}${e.minute == null ? l.allDay : hhmm(e.minute!)} · ${l.navCalendar}', style: context.b(11, c: context.t.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ], gap: 9),
    );
  }
}

class _WaterCard extends ConsumerWidget {
  const _WaterCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, ml = ref.watch(waterTodayProvider);
    final (goal, glass) = ref.watch(settingsProvider.select((s) => (s.waterGoal, s.glass)));
    return InkCard(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 7, 8, 9),
      onTap: () => context.push('/water'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.water, style: context.b(11.5, w: 800)),
                    FittedBox(child: Text('${litres(ml)} / ${litres(goal)} ${l.litreUnit}', style: context.h(16, w: 600))),
                  ],
                ),
              ),
              Pressable(
                onTap: () => drink(context, ref, glass),
                label: l.addMl(glass),
                scale: .9,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: t.soft, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const InkIcon('plus', size: 20, width: 2.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 5),
            child: ProgressPill(goal == 0 ? 0 : ml / goal, color: Tokens.water, height: 9),
          ),
        ],
      ),
    );
  }
}

class _TrainingCard extends ConsumerWidget {
  const _TrainingCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, today = ref.watch(todayProvider), s = ref.watch(settingsProvider);
    final min = ref.watch(statsProvider.select((x) => x.trainingByDay[today] ?? 0));
    return InkCard(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 7, 8, 9),
      onTap: () => context.push('/training'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.exercise, style: context.b(11.5, w: 800)),
                    FittedBox(child: Text(l.minutesOf(min, s.trainingGoal), style: context.h(16, w: 600))),
                  ],
                ),
              ),
              PoseImage(Companion.of(s.companion), Pose.exercising, size: 48),
            ],
          ),
          const SizedBox(height: 1),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 5),
            child: ProgressPill(min / s.trainingGoal, color: Tokens.green, height: 9),
          ),
        ],
      ),
    );
  }
}

/// Quiet shortcuts below the designed dashboard.
class _More extends StatelessWidget {
  const _More();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = [
      ('check', l.habits, '/habits'),
      ('timer', l.focus, '/focus'),
      ('book', l.journal, '/journal'),
      ('chart', l.dailySummary, '/summary'),
      ('moon', l.endOfDay, '/reflection'),
      ('gear', l.settings, '/settings'),
    ];
    return LayoutBuilder(
      builder: (_, c) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in all)
            SizedBox(
              width: (c.maxWidth - 16) / 3,
              child: InkCard(
                radius: 18,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                onTap: () => context.push(e.$3),
                child: Column(
                  children: [
                    InkIcon(e.$1),
                    const SizedBox(height: 3),
                    Text(e.$2, textAlign: TextAlign.center, maxLines: 2, style: context.b(12, w: 800, height: 1.15)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
