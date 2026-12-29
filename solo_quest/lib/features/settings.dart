import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app/coordinator.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/platform.dart';
import '../core/dates.dart';
import '../domain/progress.dart';
import '../l10n/names.dart';
import '../motion/pacer.dart';
import '../scenery/stage.dart';
import '../services/backup.dart';
import '../services/emails.dart';
import '../services/google.dart';
import '../services/home_widgets.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'hero.dart' show wornTitle;
import 'home.dart' show companionName;
import 'prayer.dart' show ExactAlarmNote, testReminder;
import 'quests.dart' show MessagePage;

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, s = ref.watch(settingsProvider);
    return QuestPage(
      title: l.settings,
      inShell: false,
      trailing: PoseImage(Companion.of(s.companion), Pose.encouraging, size: 64),
      children: [
        RowsCard([
          InfoRow(icon: 'shield', title: l.profileAndCompanion, onTap: () => context.push('/profile')),
          if (fullApp) InfoRow(icon: 'bell', title: l.notifications, onTap: () => context.push('/notification-settings')),
          InfoRow(icon: 'prayer', title: l.prayerAndLocation, onTap: () => context.go('/prayer/reminders')),
          if (fullApp) InfoRow(icon: 'calendar', title: l.googleCalendar, onTap: () => context.push('/google')),
        ]),
        const SizedBox(height: 12),
        RowsCard([
          InfoRow(title: l.theme, value: themeName(l, s.theme), onTap: () => context.push('/theme')),
          InfoRow(
            title: l.language,
            value: switch (s.locale) {
              'en' => 'English',
              'ar' => 'العربية',
              _ => l.phoneLanguage,
            },
            onTap: () async {
              final r = await choose(context, l.language, {'': l.phoneLanguage, 'en': 'English', 'ar': 'العربية'}, s.locale ?? '');
              if (r != null) await ref.put({'locale': r.isEmpty ? null : r});
            },
          ),
          InfoRow(
            title: l.darkMode,
            value: s.brightness == 'system' ? l.followsPhone : null,
            trailing: InkSwitch(
              s.brightness == 'dark' || (s.brightness == 'system' && MediaQuery.platformBrightnessOf(context) == Brightness.dark),
              label: l.darkMode,
              onChanged: (v) => ref.put({'brightness': v ? 'dark' : 'light'}),
            ),
          ),
          InfoRow(
            title: l.followPhone,
            trailing: InkSwitch(s.brightness == 'system', label: l.followPhone, onChanged: (v) => ref.put({'brightness': v ? 'system' : 'light'})),
          ),
          InfoRow(
            title: l.reduceMotion,
            trailing: InkSwitch(s.reduceMotion, label: l.reduceMotion, onChanged: (v) => ref.put({'reduceMotion': v})),
          ),
          InfoRow(
            title: l.batterySaver,
            sub: l.batterySaverSub,
            trailing: InkSwitch(s.batterySaver, label: l.batterySaver, onChanged: (v) => ref.put({'batterySaver': v})),
          ),
          InfoRow(
            title: l.motion,
            value: MediaQuery.disableAnimationsOf(context)
                ? l.motionReduced
                : switch (s.motion) {
                    MotionMode.reduced => l.motionReduced,
                    MotionMode.saver => l.motionSaver,
                    MotionMode.balanced => l.motionBalanced,
                  },
          ),
          InfoRow(
            title: l.haptics,
            trailing: InkSwitch(s.haptics, label: l.haptics, onChanged: (v) => ref.put({'haptics': v})),
          ),
        ]),
        const SizedBox(height: 12),
        RowsCard([
          if (fullApp) ...[
            InfoRow(title: l.homeWidgets, onTap: () => context.push('/widgets')),
            InfoRow(title: l.backup, value: s.lastBackup == null ? l.off : null, onTap: () => context.push('/backup')),
            InfoRow(title: l.emails, value: s.mailOn ? null : l.off, onTap: () => context.push('/emails')),
          ],
          InfoRow(title: l.exportData, onTap: () => _export(context, ref)),
          if (!fullApp) InfoRow(title: l.importData, onTap: () => _import(context, ref)),
          InfoRow(title: l.deleteEverything, onTap: () => context.push('/delete')),
        ]),
        if (!kReleaseMode) ...[
          const SizedBox(height: 12),
          RowsCard([InfoRow(title: 'Pose gallery (developer)', onTap: () => context.push('/dev/gallery')), InfoRow(title: 'Frame timing (developer)', onTap: () => context.push('/dev/performance'))]),
        ],
        const SizedBox(height: 14),
        if (!fullApp)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              l.webLimits,
              textAlign: TextAlign.center,
              style: context.b(13, c: context.t.muted),
            ),
          ),
        Text(
          l.credits,
          textAlign: TextAlign.center,
          style: context.b(12, c: context.t.muted),
        ),
        LinkButton(
          l.licenses,
          size: 13,
          onTap: () => showLicensePage(context: context, applicationName: 'Solo Quest'),
        ),
      ],
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    if (!await confirm(context, l.importData, l.importBody, l.chooseFile)) return;
    try {
      final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['json']);
      if (f == null) return;
      await Backup(ref.read(dbProvider), FileCopy(utf8.decode(await f.readAsBytes()))).merge();
      if (context.mounted) toast(context, l.importDone);
    } catch (_) {
      if (context.mounted) toast(context, l.importFailed);
    }
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    if (!await confirm(context, l.exportData, l.exportBody, l.exportAction) || !context.mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & const Size(200, 200);
    final name = 'solo_quest_${ref.read(todayProvider)}.json';
    if (kIsWeb) {
      final bytes = utf8.encode(await ref.read(repoProvider).exportJson());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/json')],
          fileNameOverrides: [name],
        ),
      );
      return;
    }
    final f = File('${(await getTemporaryDirectory()).path}/$name');
    try {
      await f.writeAsString(await ref.read(repoProvider).exportJson());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(f.path, mimeType: 'application/json')],
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (context.mounted) toast(context, l.saveFailed);
    } finally {
      f.delete().ignore();
    }
  }
}

// --- profile and companion --------------------------------------------------

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late final _name = TextEditingController(text: ref.read(settingsProvider).name);
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, s = ref.watch(settingsProvider), x = ref.watch(statsProvider), c = Companion.of(s.companion);
    final reached = ranks.where((r) => x.level.level >= r.$1).map((r) => r.$2).toList();
    return QuestPage(
      title: l.profile,
      inShell: false,
      children: [
        InkCard(
          color: context.t.soft,
          onTap: () => context.push('/companion'),
          child: Row(
            children: [
              PoseImage(c, Pose.happy, size: 104),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(companionName(l, c), style: context.h(18)),
                    Text(l.changeCompanion, style: context.b(13, c: context.t.link, w: 800)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Field(label: l.yourName, controller: _name, maxLength: 40, onChanged: (v) => ref.put({'name': v.trim()})),
        RowsCard([
          InfoRow(
            title: l.title,
            value: wornTitle(l, s, x),
            onTap: () async {
              final r = await choose(context, l.title, {'': l.automatic, for (final r in reached) '$r:${x.topSkill}': titleFor(l, r, x.topSkill)}, s.title ?? '');
              if (r != null) await ref.put({'title': r.isEmpty ? null : r});
            },
          ),
          InfoRow(title: l.character, onTap: () => context.go('/hero/character')),
        ]),
        const SizedBox(height: 12),
        SleepFields(ref),
        Text(l.sleepNote, style: context.b(12.5, c: context.t.muted)),
      ],
    );
  }
}

/// Wake and sleep times; shared with onboarding.
class SleepFields extends StatelessWidget {
  const SleepFields(this.ref, {super.key, this.stacked = false});
  final WidgetRef ref;
  final bool stacked;
  @override
  Widget build(BuildContext context) {
    final l = context.l, s = ref.watch(settingsProvider);
    final f = [
      Field(
        label: l.wakeTime,
        text: hhmm(s.wake),
        onTap: () async {
          final m = await pickMinute(context, s.wake);
          if (m != null) await ref.put({'wake': m});
        },
      ),
      Field(
        label: l.sleepTime,
        text: hhmm(s.sleep),
        onTap: () async {
          final m = await pickMinute(context, s.sleep);
          if (m != null) await ref.put({'sleep': m});
        },
      ),
    ];
    return stacked ? Column(children: f) : tiles(f);
  }
}

class CompanionPicker extends ConsumerWidget {
  const CompanionPicker({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, now = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    final still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkCard(
          color: t.soft,
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: still ? 100 : 240),
            transitionBuilder: (w, a) => FadeTransition(
              opacity: a,
              child: still
                  ? w
                  : ScaleTransition(
                      scale: Tween(begin: .95, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
                      child: w,
                    ),
            ),
            child: Row(
              key: ValueKey(now),
              children: [
                PoseImage(now, Pose.happy, size: 148),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(companionName(l, now), style: context.h(19)),
                      Text(l.moodsN(Pose.values.length), style: context.b(12.5, c: t.muted, w: 800)),
                      const SizedBox(height: 8),
                      Tag(l.selected, color: Tokens.yellow, size: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Section(l.moreCompanions),
        for (var i = 0; i < Companion.values.length; i += 4)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: tiles([
              for (final c in Companion.values.skip(i).take(4))
                InkCard(
                  radius: 18,
                  padding: const EdgeInsets.fromLTRB(2, 6, 2, 7),
                  color: c == now ? t.soft : null,
                  selected: c == now,
                  onTap: () {
                    buzz(ref);
                    ref.put({'companion': c.name});
                  },
                  child: Column(
                    children: [
                      PoseImage(c, Pose.happy, size: 72),
                      const SizedBox(height: 2),
                      Text(companionName(l, c), textAlign: TextAlign.center, maxLines: 2, style: context.b(11.5, w: 900, height: 1.1)),
                    ],
                  ),
                ),
              // Keeps a short last row in the same columns.
              for (var gap = Companion.values.length; gap < i + 4; gap++) const SizedBox(),
            ], gap: 7),
          ),
      ],
    );
  }
}

class CompanionPage extends StatelessWidget {
  const CompanionPage({super.key});
  @override
  Widget build(BuildContext context) => QuestPage(title: context.l.chooseCompanion, subtitle: context.l.progressStays, inShell: false, children: const [CompanionPicker()]);
}

// --- theme ------------------------------------------------------------------

class ThemePage extends ConsumerWidget {
  const ThemePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), c = Companion.of(s.companion);
    const pose = {'cloud': Pose.sleeping, 'night': Pose.encouraging, 'garden': Pose.reading, 'summit': Pose.excited, 'pastel': Pose.celebrating};
    Widget card(String id) {
      final k = tokensFor(id, dark: id == 'night');
      return Pressable(
        onTap: () => ref.put({'theme': id, 'scenery': null}),
        label: themeName(l, id),
        selected: s.theme == id,
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.outline, width: s.theme == id ? 3.4 : kOutline),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox(
                  height: 92,
                  width: double.infinity,
                  child: SceneThumb(id, child: Center(child: PoseImage(c, pose[id]!, size: 86))),
                ),
              ),
              const SizedBox(height: 5),
              Text(themeName(l, id), textAlign: TextAlign.center, style: context.h(14, w: 500)),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final x in [k.primary, k.soft, k.ink])
                    Container(
                      width: 17,
                      height: 17,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: x,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: t.dark ? t.ink : t.outline, width: 1.5),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return QuestPage(
      title: l.theme,
      subtitle: l.coloursFollow,
      inShell: false,
      children: [
        tiles([card('cloud'), card('night')], gap: 11),
        const SizedBox(height: 11),
        tiles([card('garden'), card('summit')], gap: 11),
        const SizedBox(height: 11),
        tiles([card('pastel'), const SizedBox.shrink()], gap: 11),
        const SizedBox(height: 12),
        RowsCard([
          InfoRow(
            title: l.followTime,
            sub: l.followTimeSub,
            trailing: InkSwitch(s.followTime, label: l.followTime, onChanged: (v) => ref.put({'followTime': v})),
          ),
        ]),
        Section(l.scenery),
        RowsCard([
          InfoRow(
            title: l.scenery,
            sub: l.scenerySub,
            value: s.scenery == null ? l.matchesTheme : placeName(l, s.scenery!),
            onTap: () async {
              final r = await choose(context, l.scenery, {'': l.matchesTheme, for (final id in themeIds) id: placeName(l, id)}, s.scenery ?? '');
              if (r != null) await ref.put({'scenery': r.isEmpty ? null : r});
            },
          ),
        ]),
      ],
    );
  }
}

// --- notifications ----------------------------------------------------------

/// Asks the system at the moment a reminder is wanted. True when allowed.
Future<bool> askNotifications(BuildContext context, WidgetRef ref) async {
  final before = ref.read(notifyAllowedProvider);
  var ok = before == true;
  if (!ok) {
    try {
      ok = await ref.read(portProvider).request();
    } catch (_) {}
    await ref.read(notifyAllowedProvider.notifier).refresh();
    ref.read(schedulerProvider).reconcile().ignore();
  }
  return ok;
}

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, s = ref.watch(settingsProvider), ok = ref.watch(notifyAllowedProvider);
    Widget toggle(String icon, String title, String sub, String key, bool on, [VoidCallback? open]) => InfoRow(
      icon: icon,
      title: title,
      sub: sub,
      onTap: open,
      trailing: InkSwitch(
        on,
        label: title,
        onChanged: (v) async {
          await ref.put({key: v});
          if (v && context.mounted && ok != true && !await askNotifications(context, ref) && context.mounted) context.push('/reminders-off');
        },
      ),
    );
    return QuestPage(
      title: l.notifications,
      subtitle: ok == false ? l.remindersOff : l.youChoose,
      inShell: false,
      children: [
        if (ok == false) ...[
          InkCard(
            color: context.t.danger,
            onTap: () => context.push('/reminders-off'),
            child: Row(
              children: [
                const InkIcon('bell_off'),
                const SizedBox(width: 10),
                Expanded(child: Text(l.remindersOffBanner, style: context.b(13.5, w: 800))),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        RowsCard([
          toggle('prayer', l.prayerTimes, l.eachPrayer, 'remindPrayer', s.remindPrayer, () => context.go('/prayer/reminders')),
          toggle('quest', l.navQuests, l.atTimeYouSet, 'remindQuests', s.remindQuests),
          toggle('drop', l.water, l.everyMinutes(spanText(l, Duration(minutes: s.waterEvery))), 'remindWater', s.remindWater, () => context.push('/water')),
          toggle('check', l.habits, l.atTimeYouSet, 'remindHabits', s.remindHabits, () => context.push('/habits')),
          toggle('dumbbell', l.training, l.atTimeYouSet, 'remindTraining', s.remindTraining, () => context.push('/training')),
          toggle('moon', l.endOfDay, hhmm(s.reflectionAt), 'remindReflection', s.remindReflection, () async {
            final m = await pickMinute(context, s.reflectionAt);
            if (m != null) await ref.put({'reflectionAt': m});
          }),
        ]),
        Section(l.quietHours),
        RowsCard([
          InfoRow(
            title: l.quietHours,
            sub: l.quietNote,
            trailing: InkSwitch(s.quiet, label: l.quietHours, onChanged: (v) => ref.put({'quiet': v})),
          ),
          if (s.quiet) ...[
            InfoRow(
              title: l.from,
              value: hhmm(s.quietFrom),
              onTap: () async {
                final m = await pickMinute(context, s.quietFrom);
                if (m != null) await ref.put({'quietFrom': m});
              },
            ),
            InfoRow(
              title: l.until,
              value: hhmm(s.quietTo),
              onTap: () async {
                final m = await pickMinute(context, s.quietTo);
                if (m != null) await ref.put({'quietTo': m});
              },
            ),
          ],
          InfoRow(
            title: l.privatePreviews,
            sub: l.privatePreviewsSub,
            trailing: InkSwitch(s.privatePreviews, label: l.privatePreviews, onChanged: (v) => ref.put({'privatePreviews': v})),
          ),
        ]),
        const SizedBox(height: 12),
        PillButton(l.testReminder, tone: Tone.soft, onTap: () => testReminder(context, ref, 'quest')),
        const SizedBox(height: 8),
        Text(
          l.deliveryNote,
          textAlign: TextAlign.center,
          style: context.b(12.5, c: context.t.muted),
        ),
        const ExactAlarmNote(),
      ],
    );
  }
}

class RemindersOffPage extends ConsumerWidget {
  const RemindersOffPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    // Coming back from phone settings with alerts on closes this page.
    ref.listen(notifyAllowedProvider, (was, now) {
      if (was == false && now == true) goBack(context);
    });
    return MessagePage(
      title: l.remindersOff,
      inShell: false,
      companion: Companion.of(ref.watch(settingsProvider.select((s) => s.companion))),
      pose: Pose.holdingClock,
      headline: l.cannotRemind,
      body: l.cannotRemindBody,
      action: l.openPhoneSettings,
      onAction: () async {
        // The system dialog still works if it was never answered.
        if (await askNotifications(context, ref)) return;
        await openAppSettings();
      },
      second: l.continueWithout,
      onSecond: () => goBack(context),
    );
  }
}

class SyncErrorPage extends ConsumerWidget {
  const SyncErrorPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, sync = ref.watch(syncProvider);
    return MessagePage(
      title: l.sync,
      inShell: false,
      companion: Companion.of(ref.watch(settingsProvider.select((s) => s.companion))),
      pose: Pose.thinking,
      headline: l.somethingWrong,
      body: l.savedOnPhone,
      busy: sync.busy,
      action: l.tryAgain,
      onAction: () async {
        final n = ref.read(syncProvider.notifier);
        final ok = ref.read(settingsProvider).googleAccount == null || sync.needsConsent ? await n.connect() : await n.refresh().then((_) => ref.read(syncProvider).error == null);
        if (ok && context.mounted) goBack(context);
      },
      second: l.workOffline,
      onSecond: () => goBack(context),
    );
  }
}

class InboxPage extends ConsumerWidget {
  const InboxPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, items = ref.rows(inboxProvider), fresh = items.where((i) => !i.read).length, repo = ref.read(repoProvider);
    final c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion))), today = ref.watch(todayProvider);
    String when(int ms) {
      final d = tz.TZDateTime.fromMillisecondsSinceEpoch(ref.read(zoneProvider)(), ms), k = dayKey(d);
      return k == today ? hhmm(minuteOf(d)) : dayMonth(context, k);
    }

    return QuestPage(
      title: l.notifications,
      subtitle: l.nNew(fresh),
      inShell: false,
      trailing: items.isEmpty
          ? !fullApp
                ? null
                : RoundButton('gear', label: l.settings, onTap: () => context.push('/notification-settings'))
          : LinkButton(
              l.clearAll,
              size: 13,
              onTap: () async {
                if (await confirm(context, l.clearAll, fullApp ? l.clearAllBody : '', l.clearAll)) await repo.clearInbox();
              },
            ),
      children: [
        if (items.isEmpty) ...[
          const SizedBox(height: 60),
          Center(child: PoseImage(c, Pose.relaxing, size: 210)),
          Text(l.allQuiet, textAlign: TextAlign.center, style: context.h(21)),
          if (fullApp)
            Text(
              l.allQuietBody,
              textAlign: TextAlign.center,
              style: context.b(13.5, c: t.muted),
            ),
        ],
        for (final i in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: InkCard(
              padding: const EdgeInsetsDirectional.fromSTEB(11, 5, 12, 5),
              color: i.read ? null : t.soft,
              onTap: () {
                repo.readInbox(i.id);
                openRoute(GoRouter.of(context), i.route);
              },
              child: Row(
                children: [
                  SizedBox(
                    width: 58,
                    height: 60,
                    child: Center(
                      // Prayer entries stay free of companions.
                      child: i.kind.startsWith('prayer') || i.kind == 'renew'
                          ? InkIcon('prayer', size: 27, color: t.dark ? const Color(0xFF7FD3BC) : Tokens.prayer)
                          : PoseImage(c, switch (i.kind) {
                              'water' => Pose.holdingBottle,
                              'exercise' => Pose.exercising,
                              'reflection' => Pose.holdingChecklist,
                              'focus' => Pose.studying,
                              'habit' => Pose.reading,
                              'unlock' => Pose.celebrating,
                              _ => Pose.holdingClock,
                            }, size: 58),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(i.title, style: context.b(14, w: 900)),
                        if (i.body.isNotEmpty) Text(i.body, style: context.b(12.5, c: t.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(when(i.at), style: context.b(12, w: 900)),
                ],
              ),
            ),
          ),
        if (fresh > 0) LinkButton(l.markAllRead, onTap: repo.readInbox),
      ],
    );
  }
}

/// Destination pages are shown in place; everything else opens on top.
void openRoute(GoRouter r, String route) =>
    const ['/home', '/quests', '/calendar', '/prayer', '/hero'].any((p) => route == p || (route.startsWith('$p/') || route.startsWith('$p?'))) ? r.go(route) : r.push(route);

// --- home-screen widgets ----------------------------------------------------

/// How the native widgets look, with live values and a real "add" button.
class WidgetsPage extends ConsumerWidget {
  const WidgetsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), c = Companion.of(s.companion), next = ref.watch(nextPrayerProvider);
    final quests = ref.watch(todayQuestsProvider), done = quests.where((q) => q.done).length, ml = ref.watch(waterTodayProvider);
    Widget pin(int i, Widget child) => Pressable(
      label: l.addWidget(['', l.nextPrayer, l.streak, l.today, l.water][i + 1]),
      onTap: () async {
        if (isAndroid && !demoBuild && (await HomeWidget.isRequestPinWidgetSupported() ?? false)) {
          await HomeWidget.requestPinWidget(androidName: widgetKinds[i]);
        } else if (context.mounted) {
          toast(context, l.holdToAdd);
        }
      },
      child: child,
    );
    return QuestPage(
      title: l.homeWidgets,
      subtitle: l.fourDesigns,
      inShell: false,
      children: [
        tiles([
          pin(
            0,
            InkCard(
              child: SizedBox(
                height: 128,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.nextPrayer, style: context.b(12.5, w: 900)),
                    Text(next == null ? l.setLocation : prayerName(l, next.name), style: context.h(22)),
                    if (next != null) Text('${hhmm(minuteOf(next.time))} · ${spanText(l, next.time.difference(ref.watch(minuteProvider)))}', style: context.b(12.5, w: 900)),
                  ],
                ),
              ),
            ),
          ),
          pin(
            1,
            InkCard(
              color: t.soft,
              child: SizedBox(
                height: 128,
                child: Column(
                  children: [
                    Expanded(child: PoseImage(c, Pose.happy, size: 105)),
                    Text(l.streakDays(ref.watch(statsProvider.select((x) => x.streak))), style: context.b(13, w: 900)),
                  ],
                ),
              ),
            ),
          ),
        ], gap: 12),
        const SizedBox(height: 12),
        pin(
          2,
          InkCard(
            child: Row(
              children: [
                PoseImage(c, Pose.holdingChecklist, size: 108),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l.today} · ${l.countOf(done, quests.length)}', style: context.b(14, w: 900)),
                      for (final q in quests.where((q) => !q.done).take(3))
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('${q.minute == null ? '' : '${hhmm(q.minute!)} '}${q.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.b(12.5, w: 800)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        pin(
          3,
          InkCard(
            child: Row(
              children: [
                PoseImage(c, Pose.holdingBottle, size: 82),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l.waterOf(litres(ml), litres(s.waterGoal))} ${l.litreUnit}', style: context.b(14, w: 900)),
                      const SizedBox(height: 5),
                      ProgressPill(s.waterGoal == 0 ? 0 : ml / s.waterGoal, color: Tokens.water),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Tokens.yellow,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.outline, width: 2),
                  ),
                  child: const InkIcon('plus', color: Tokens.onYellow, width: 2.6),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l.holdToAdd,
          textAlign: TextAlign.center,
          style: context.b(13, c: t.muted),
        ),
        Text(
          l.widgetRefresh,
          textAlign: TextAlign.center,
          style: context.b(12.5, c: t.muted),
        ),
      ],
    );
  }
}

// --- backup and deletion ----------------------------------------------------

final backupStoreProvider = Provider<Future<BackupStore> Function()>(
  (ref) => () async {
    final auth = ref.read(authProvider);
    await auth.firebaseInit(ios: isIOS);
    return FirestoreStore(await auth.firebaseUid());
  },
);

/// False in builds without account keys; the page then says so.
final backupReadyProvider = Provider<bool>((_) => GoogleConfig.backup);

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});
  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function(Backup) f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f(Backup(ref.read(dbProvider), await ref.read(backupStoreProvider)()));
    } catch (e) {
      _error = '$e';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _sync() => _run((b) async {
    final l = context.l;
    // Joining data is always an explicit choice.
    if (ref.read(settingsProvider).lastBackup == null && await b.exists()) {
      if (!mounted) return;
      final r = await choose(context, l.backupFound, {'merge': l.mergeBackup, 'replace': l.replaceBackup}, null, note: l.backupFoundBody);
      if (r == null) return;
      if (r == 'merge') await b.merge();
    }
    await b.upload();
    await ref.put({'lastBackup': ref.read(clockProvider)().millisecondsSinceEpoch});
    if (mounted) toast(context, l.backupDone);
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), can = ref.watch(backupReadyProvider);
    final last = s.lastBackup == null ? null : tz.TZDateTime.fromMillisecondsSinceEpoch(ref.read(zoneProvider)(), s.lastBackup!);
    return QuestPage(
      title: l.backup,
      subtitle: last == null ? l.notBackedUp : l.backedUpAt('${shortDay(context, dayKey(last))}, ${hhmm(minuteOf(last))}'),
      inShell: false,
      children: [
        Center(child: PoseImage(Companion.of(s.companion), Pose.encouraging, size: 170)),
        const SizedBox(height: 10),
        RowsCard([InfoRow(icon: 'check', title: l.backedUpTitle, sub: l.backedUpList), InfoRow(icon: 'shield', title: l.staysTitle, sub: l.staysList)]),
        const SizedBox(height: 12),
        if (!can) ...[
          PillButton(l.continueGoogle, tone: Tone.plain, onTap: null),
          const SizedBox(height: 8),
          Text(
            l.backupNotConfigured,
            textAlign: TextAlign.center,
            style: context.b(13, c: t.muted),
          ),
        ] else ...[
          PillButton(last == null ? l.continueGoogle : l.backUpNow, busy: _busy, onTap: _sync),
          if (last != null)
            LinkButton(
              l.restore,
              onTap: () => _run((b) async {
                await b.merge();
                if (context.mounted) toast(context, l.restored);
              }),
            ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 10),
          InkCard(
            color: t.danger,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.backupFailed, style: context.b(14, w: 900)),
                Text(l.savedOnPhone, style: context.b(12.5, c: t.muted)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class DeletePage extends ConsumerStatefulWidget {
  const DeletePage({super.key});
  @override
  ConsumerState<DeletePage> createState() => _DeletePageState();
}

class _DeletePageState extends ConsumerState<DeletePage> {
  final _word = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l = context.l, s = ref.read(settingsProvider);
    setState(() => _busy = true);
    // The cloud copy goes first. If that fails nothing local is touched.
    if (s.lastBackup != null || s.mailTo != null) {
      try {
        await (await ref.read(backupStoreProvider)()).delete();
        if (s.mailTo != null) {
          final mail = await ref.read(mailStoreProvider)(ask: true);
          if (mail != null) await clearMail(mail.store);
        }
        await ref.read(authProvider).deleteFirebaseUser();
      } catch (_) {
        if (!mounted) return;
        setState(() => _busy = false);
        return toast(context, l.cloudDeleteFailed);
      }
    }
    if (s.googleAccount != null) await ref.read(syncProvider.notifier).disconnect();
    final own = s.ownAdhan;
    if (own != null) File(own).delete().ignore();
    await ref.read(dbProvider).wipe();
    ref.read(settingsProvider.notifier).reset();
    await ref.read(schedulerProvider).reconcile();
    if (mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, cloud = ref.watch(settingsProvider.select((s) => s.lastBackup != null || s.mailTo != null));
    final ok = _word.text.trim().toLowerCase() == l.deleteWord.toLowerCase();
    return QuestPage(
      title: l.deleteEverything,
      inShell: false,
      children: [
        InkCard(
          color: context.t.danger,
          child: Text('${l.deleteAllBody}${cloud ? ' ${l.deleteCloudToo}' : ''}', style: context.b(14, w: 800)),
        ),
        const SizedBox(height: 12),
        PillButton(l.exportFirst, tone: Tone.plain, onTap: () => const SettingsPage()._export(context, ref)),
        const SizedBox(height: 16),
        Field(label: l.typeToDelete(l.deleteWord), controller: _word, onChanged: (_) => setState(() {})),
        PillButton(l.deleteEverything, tone: Tone.danger, busy: _busy, onTap: ok ? _delete : null),
      ],
    );
  }
}
