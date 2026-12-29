import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/platform.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../domain/prayer.dart';
import '../l10n/names.dart';
import '../motion/pacer.dart';
import '../scenery/stage.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'prayer.dart' show findPlace;
import 'settings.dart';

/// Shown only while the database and time zones load. [progress] is real.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key, required this.progress, this.failed, this.onRetry});
  final double progress;
  final String? failed;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    final l = context.l, still = MediaQuery.disableAnimationsOf(context);
    const ink = Color(0xFF17213F);
    return Scaffold(
      body: SceneStage(
        scene: 'cloud',
        mode: still ? MotionMode.reduced : MotionMode.balanced,
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(24, 40, 24, 50),
          child: Column(
            children: [
              const Spacer(flex: 3),
              Text('Solo Quest', style: context.h(48, w: 700, c: ink)),
              Text(
                l.tagline,
                textAlign: TextAlign.center,
                style: context.b(15, w: 900, c: ink),
              ),
              const SizedBox(height: 22),
              Flexible(
                flex: 14,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: still ? 0 : 1, end: 0),
                  duration: Duration(milliseconds: still ? 0 : 320),
                  curve: Curves.easeOutBack,
                  builder: (_, v, w) => Transform.translate(offset: Offset(0, -26 * v), child: w),
                  child: const PoseImage(Companion.personal, Pose.wakingUp, size: 340),
                ),
              ),
              const Spacer(flex: 4),
              if (failed == null) ...[
                ProgressPill(progress, height: 16),
                const SizedBox(height: 6),
                Text(l.wakingUp, style: context.b(13.5, w: 900, c: ink)),
              ] else ...[
                Text(
                  failed!,
                  textAlign: TextAlign.center,
                  style: context.b(13.5, w: 900, c: ink),
                ),
                const SizedBox(height: 10),
                PillButton(l.tryAgain, onTap: onRetry),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Welcome, how it works, then four numbered steps with two asks between.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  late int _step = ref.read(settingsProvider).setupStep.clamp(0, 6);
  late final TextEditingController _name;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Not lazy: dispose must find it even if the profile step was never shown.
    _name = TextEditingController(text: ref.read(settingsProvider).name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _go(int step) {
    FocusScope.of(context).unfocus();
    // Signing in and reminders are steps 4 and 5; the browser has neither.
    if (!fullApp && (step == 4 || step == 5)) step = step > _step ? 6 : 3;
    setState(() => _step = step);
    // Closing the app midway resumes here.
    ref.put({'setupStep': step});
  }

  Future<void> _finish() async {
    await ref.put({'onboarded': true, 'setupStep': 0});
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (did, _) => did ? null : _go(_step - 1),
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: still ? 100 : 260),
        child: KeyedSubtree(
          key: ValueKey(_step),
          child: switch (_step) {
            0 => _welcome(context),
            1 => _how(context),
            2 => _companion(context),
            3 => _profile(context),
            4 => _account(context),
            5 => _notify(context),
            _ => _prayer(context),
          },
        ),
      ),
    );
  }

  Widget _page({required Pose pose, required double size, required String title, required String sub, Widget? body, int? dot, required List<Widget> actions}) => Scaffold(
    body: SafeArea(
      minimum: const EdgeInsets.only(top: 36, bottom: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height > 780 ? (dot == 0 ? 36 : 6) : 0),
                    Center(child: PoseImage(Companion.of(ref.watch(settingsProvider.select((s) => s.companion))), pose, size: MediaQuery.sizeOf(context).height > 780 ? size : size * .7)),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(title, textAlign: TextAlign.center, style: context.h(25, w: 600)),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        sub,
                        textAlign: TextAlign.center,
                        style: context.b(14.5, c: context.t.muted, w: 800),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ?body,
                  ],
                ),
              ),
              if (dot != null)
                ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: i == dot ? 25 : 11,
                          height: 10,
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: i == dot ? context.t.primary : null,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: context.t.dark ? context.t.ink : context.t.outline, width: 1.6),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(children: actions),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _welcome(BuildContext context) {
    final l = context.l;
    return _page(
      pose: Pose.happy,
      size: 300,
      title: l.welcomeTitle,
      sub: l.welcomeBody,
      dot: 0,
      actions: [
        PillButton(l.getStarted, onTap: () => _go(1)),
        if (fullApp) LinkButton(l.haveAccount, onTap: () => _go(4)),
      ],
    );
  }

  Widget _how(BuildContext context) {
    final l = context.l;
    return _page(
      pose: Pose.encouraging,
      size: 216,
      title: l.howItWorks,
      sub: l.fourThings,
      dot: 1,
      body: RowsCard([
        for (final r in [('quest', l.how1, l.how1Sub), ('prayer', l.how2, fullApp ? l.how2Sub : l.how2SubWeb), ('drop', l.how3, l.how3Sub), ('shield', l.how4, l.how4Sub)])
          InfoRow(icon: r.$1, title: r.$2, sub: r.$3, minHeight: 62),
      ]),
      actions: [
        PillButton(l.next, onTap: () => _go(2)),
        LinkButton(l.skip, onTap: () => _go(2)),
      ],
    );
  }

  Widget _companion(BuildContext context) => QuestPage(
    title: context.l.chooseCompanion,
    subtitle: context.l.changeLater,
    onBack: () => _go(1),
    bottom: PillButton(context.l.continue_, onTap: () => _go(3)),
    children: const [CompanionPicker()],
  );

  Widget _profile(BuildContext context) {
    final l = context.l, s = ref.watch(settingsProvider);
    return QuestPage(
      title: l.createProfile,
      subtitle: fullApp ? l.stepOf(2, 4) : l.stepOf(2, 3),
      onBack: () => _go(2),
      bottom: PillButton(l.continue_, onTap: () => _go(4)),
      children: [
        Center(child: PoseImage(Companion.of(s.companion), Pose.holdingChecklist, size: 176)),
        const SizedBox(height: 10),
        Field(label: l.yourName, hint: l.nameHint, controller: _name, maxLength: 40, onChanged: (v) => ref.put({'name': v.trim()})),
        SleepFields(ref, stacked: true),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4),
          child: Text(l.growFirst, style: context.b(12.5, w: 800)),
        ),
        Pills(items: {'study': l.study, 'fitness': l.fitness, 'focus': l.focus, 'health': l.health}, value: s.grow, fontSize: 12.5, onChanged: (v) => ref.put({'grow': v})),
      ],
    );
  }

  Widget _account(BuildContext context) {
    final l = context.l, can = ref.watch(backupReadyProvider);
    return _page(
      pose: Pose.encouraging,
      size: 262,
      title: l.keepSafe,
      sub: can ? l.keepSafeBody : l.backupNotConfigured,
      body: RowsCard([InfoRow(icon: 'check', title: l.backUpProgress), InfoRow(icon: 'calendar', title: l.connectLater)]),
      actions: [
        PillButton(
          l.continueGoogle,
          tone: Tone.plain,
          busy: _busy,
          onTap: can
              ? () async {
                  await context.push('/backup');
                  if (mounted && ref.read(settingsProvider).lastBackup != null) _go(5);
                }
              : null,
        ),
        LinkButton(l.useWithout, onTap: () => _go(5)),
      ],
    );
  }

  Widget _notify(BuildContext context) {
    final l = context.l, s = ref.watch(settingsProvider);
    InfoRow row(String icon, String title, String sub, String key, bool on) => InfoRow(
      icon: icon,
      title: title,
      sub: sub,
      trailing: InkSwitch(on, label: title, onChanged: (v) => ref.put({key: v})),
    );
    return _page(
      pose: Pose.holdingClock,
      size: 262,
      title: l.canIRemind,
      sub: l.canIRemindBody,
      body: RowsCard([
        row('prayer', l.prayerTimes, l.adhanOrSilent, 'remindPrayer', s.remindPrayer),
        row('quest', l.navQuests, l.atTimeYouSet, 'remindQuests', s.remindQuests),
        row('drop', l.water, l.everyMinutes(spanText(l, Duration(minutes: s.waterEvery))), 'remindWater', s.remindWater),
      ]),
      actions: [
        PillButton(
          l.allowNotifications,
          busy: _busy,
          onTap: () async {
            setState(() => _busy = true);
            await askNotifications(context, ref);
            if (!mounted) return;
            _busy = false;
            _go(6);
          },
        ),
        LinkButton(l.notNow, onTap: () => _go(6)),
      ],
    );
  }

  Widget _prayer(BuildContext context) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), place = s.place;
    const main = ['jordan', 'muslimWorldLeague', 'ummAlQura'];
    final shown = [...main, if (!main.contains(s.method)) s.method];
    return QuestPage(
      title: l.locationSetup,
      subtitle: fullApp ? l.stepOf(4, 4) : l.stepOf(3, 3),
      onBack: () => _go(5),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PillButton(l.finishSetup, onTap: _finish),
          LinkButton(l.cityByHand, onTap: () => context.push('/place')),
        ],
      ),
      children: [
        InkCard(
          padding: const EdgeInsetsDirectional.fromSTEB(13, 6, 13, 6),
          child: Row(
            children: [
              const InkIcon('pin', size: 21),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place == null ? l.notSet : cityName(l, place.name), style: context.b(14.5, w: 900)),
                    Text(place == null ? l.locationWhy : (place.auto ? l.foundAuto : l.chosenByHand), style: context.b(12.5, c: t.muted)),
                  ],
                ),
              ),
              _busy
                  ? const SizedBox(
                      width: 48,
                      height: 48,
                      child: Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator(strokeWidth: 3)),
                    )
                  : LinkButton(
                      place == null ? l.find : l.change,
                      size: 13,
                      onTap: place != null
                          ? () => context.push('/place')
                          : () async {
                              setState(() => _busy = true);
                              await findPlace(context, ref);
                              if (mounted) setState(() => _busy = false);
                            },
                    ),
            ],
          ),
        ),
        Section(l.calcMethod),
        RowsCard([
          for (final m in shown)
            InfoRow(
              title: methodName(l, m),
              sub: m == 'jordan' ? l.methodJordanSub : null,
              onTap: () => ref.put({'method': m}),
              trailing: s.method == m
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkIcon('check', size: 13, width: 3, color: t.link),
                        const SizedBox(width: 4),
                        Text(l.selected, style: context.b(12.5, c: t.link, w: 900)),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
        ]),
        LinkButton(
          l.moreMethods,
          size: 13,
          onTap: () async {
            final m = await choose(context, l.calcMethod, {for (final m in methods) m: methodName(l, m)}, s.method, note: l.methodNote);
            if (m != null) await ref.put({'method': m});
          },
        ),
        Section(l.asrTime),
        Pills(items: {false: l.standard, true: l.hanafi}, value: s.hanafi, onChanged: (v) => ref.put({'hanafi': v})),
        if (!fullApp)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              l.webLimits,
              textAlign: TextAlign.center,
              style: context.b(13, c: t.muted),
            ),
          )
        else ...[
          Section(l.reminderBeforePrayer),
          Pills(
            items: {0: l.off, 5: l.spanMin(5), 10: l.spanMin(10), 15: l.spanMin(15)},
            value: s.prayerAdvance('fajr'),
            fontSize: 12.5,
            onChanged: (v) => ref.put({for (final p in obligatory) 'advance.$p': v}),
          ),
        ],
      ],
    );
  }
}
