import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;

import '../app/coordinator.dart';
import '../app/providers.dart';
import '../core/dates.dart';
import '../core/platform.dart';
import '../data/settings.dart';
import '../domain/prayer.dart';
import '../l10n/names.dart';
import '../motion/pacer.dart';
import '../scenery/painters.dart';
import '../scenery/stage.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';

/// Which light the sky has, from the real times of the day.
DayLight prayerLight(PrayerConfig c, DateTime now) {
  final t = prayerTimes(c, localDay(now, c.zone));
  if (now.isBefore(t['fajr']!) || !now.isBefore(t['isha']!)) return DayLight.night;
  if (now.isBefore(t['sunrise']!.add(const Duration(minutes: 25)))) return DayLight.dawn;
  if (!now.isBefore(t['maghrib']!.subtract(const Duration(minutes: 40)))) return DayLight.sunset;
  return DayLight.day;
}

String alertText(BuildContext c, AppSettings s, String p) {
  final l = c.l;
  if (!s.remindPrayer) return l.off;
  final base = switch (s.prayerAlert(p)) {
    'off' => l.off,
    'silent' => l.silent,
    _ => s.adhanSound == 'system' ? l.standardAlert : l.softChime,
  };
  final early = s.prayerAdvance(p);
  return s.prayerAlert(p) == 'off' || early == 0 ? base : '$base · ${l.minEarly(early)}';
}

class PrayerPage extends ConsumerWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), cfg = s.prayer;
    if (cfg == null) return const _NoPlace();
    final now = ref.watch(minuteProvider), today = localDay(now, cfg.zone), times = prayerTimes(cfg, today), next = ref.watch(nextPrayerProvider)!;
    final sky = prayerSky(s.theme, t.dark ? DayLight.night : prayerLight(cfg, now)), ink = sky.night ? Colors.white : const Color(0xFF17121F);
    final logs = {for (final p in ref.rows(prayerLogsProvider)) if (p.day == today) p.prayer};
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: sky.night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: _Sky(sky, s.motion),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(18, max(top + 4, 32), 18, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Pressable(
                        onTap: () => context.push('/place'),
                        child: Row(
                          children: [
                            InkIcon('pin', size: 15, color: ink, width: 2.2),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(s.place!.auto ? l.placeAuto(cityName(l, s.place!.name).split(RegExp('[,،]')).first) : cityName(l, s.place!.name), style: context.b(13, w: 800, c: ink)),
                            ),
                          ],
                        ),
                      ),
                      Text('${hijriText(today, s.hijriAdjust, context.arabic)} · ${fullDate(context, today)}', style: context.b(12.5, w: 800, c: ink)),
                      const SizedBox(height: 8),
                      Semantics(
                        header: true,
                        child: FittedBox(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(prayerName(l, next.name), style: context.h(34, w: 600, c: ink)),
                              if (!context.arabic) ...[
                                const SizedBox(width: 9),
                                Text(arabicPrayer[next.name]!, style: context.h(24, w: 600, c: ink).copyWith(fontFamily: 'Cairo')),
                              ],
                            ],
                          ),
                        ),
                      ),
                      _Countdown(next, ink),
                    ],
                  ),
                ),
              ],
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Column(
                    children: [
                      if (fullApp && ref.watch(notifyAllowedProvider) == false && s.remindPrayer) ...[
                        InkCard(
                          color: t.danger,
                          onTap: () => context.push('/reminders-off'),
                          child: Row(children: [const InkIcon('bell_off'), const SizedBox(width: 10), Expanded(child: Text(l.remindersOffBanner, style: context.b(13.5, w: 800)))]),
                        ),
                        const SizedBox(height: 9),
                      ],
                      InkCard(
                        padding: const EdgeInsets.all(6),
                        radius: 22,
                        child: Column(
                          children: [
                            for (final p in prayerRows)
                              _PrayerRow(
                                name: p,
                                time: times[p]!,
                                next: p == next.name && next.day == today,
                                sub: p == 'sunrise' ? l.forInformation : fullApp ? alertText(context, s, p) : '',
                                mode: p == 'sunrise' || !fullApp ? null : (s.remindPrayer ? s.prayerAlert(p) : 'off'),
                                logged: s.prayerLog && p != 'sunrise' && !times[p]!.isAfter(now) ? logs.contains(p) : null,
                                onLog: (v) => ref.read(repoProvider).togglePrayer(today, p, v),
                                onBell: () {
                                  const order = ['sound', 'silent', 'off'];
                                  final n = s.remindPrayer ? order[(order.indexOf(s.prayerAlert(p)) + 1) % 3] : 'sound';
                                  ref.put({'alert.$p': n, 'remindPrayer': true});
                                },
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: InkCard(
                                padding: const EdgeInsets.all(12),
                                onTap: () => context.push('/prayer/qibla'),
                                child: Row(
                                  children: [
                                    SizedBox.square(dimension: 56, child: CustomPaint(painter: DialPainter(qiblaBearing(cfg.place.lat, cfg.place.lng), 0, t, small: true))),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(l.qibla, style: context.h(15.5, w: 500)),
                                          Text(l.degFromNorth(qiblaBearing(cfg.place.lat, cfg.place.lng).round()), style: context.b(12, c: t.muted)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: InkCard(
                                padding: const EdgeInsets.all(12),
                                onTap: () => context.push('/prayer/reminders'),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(fullApp ? l.adhanSound : l.calcMethod, style: context.h(15.5, w: 500)),
                                    Text(fullApp ? '${soundName(context, s)} · ${methodName(l, s.method)}' : methodName(l, s.method), style: context.b(12, c: t.muted)),
                                    Text(l.settings, style: context.b(12.5, w: 800, c: t.link)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String soundName(BuildContext c, AppSettings s) => switch (s.adhanSound) {
  'system' => c.l.standardAlert,
  'own' => c.l.ownRecording,
  _ => c.l.softChime,
};

/// Calm sky with its own paced ticker. No companion, no effects.
class _Sky extends StatelessWidget {
  const _Sky(this.sky, this.mode);
  final SkyPalette sky;
  final MotionMode mode;
  @override
  Widget build(BuildContext context) => SceneStage(
    scene: 'plain',
    mode: mode,
    child: Builder(builder: (c) => RepaintBoundary(child: CustomPaint(painter: MosquePainter(sky, SceneScope.of(c))))),
  );
}

/// Counts wall-clock seconds, independent of animation.
class _Countdown extends ConsumerStatefulWidget {
  const _Countdown(this.next, this.ink);
  final NextPrayer next;
  final Color ink;
  @override
  ConsumerState<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends ConsumerState<_Countdown> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (TickerMode.valuesOf(context).enabled) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!widget.next.time.isAfter(ref.read(clockProvider)())) ref.read(minuteProvider.notifier).refresh();
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.next.time.difference(ref.read(clockProvider)()), at = hhmm(minuteOf(widget.next.time));
    return Semantics(
      label: '$at, ${context.l.inSpan(spanText(context.l, left))}',
      excludeSemantics: true,
      child: Text('$at · ${context.l.inSpan(clockSpan(left))}', style: context.h(16, w: 600, c: widget.ink)),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({required this.name, required this.time, required this.next, required this.sub, required this.mode, required this.logged, required this.onLog, required this.onBell});
  final String name, sub;
  final DateTime time;
  final bool next;
  final String? mode;
  final bool? logged;
  final ValueChanged<bool> onLog;
  final VoidCallback onBell;
  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 13),
      constraints: const BoxConstraints(minHeight: 50),
      decoration: BoxDecoration(color: next ? t.soft : null, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      text: prayerName(l, name),
                      children: [
                        if (!context.arabic) TextSpan(text: '  ${arabicPrayer[name]}', style: const TextStyle(fontFamily: 'Cairo')),
                      ],
                    ),
                    style: context.b(14.5, w: 800, height: 1.25),
                  ),
                  if (next || sub.isNotEmpty) Text([if (sub.isNotEmpty) sub, if (next) l.nextUp].join(' · '), style: context.b(11.5, c: next ? t.ink : t.muted)),
                ],
              ),
            ),
          ),
          if (logged != null) CheckDot(logged!, size: 22, label: l.logPrayer(prayerName(l, name)), onTap: () => onLog(!logged!)),
          Text(hhmm(minuteOf(time)), style: context.h(17, w: 600)),
          if (mode == null)
            const SizedBox(width: 54)
          else
            Pressable(
              onTap: onBell,
              label: '${prayerName(l, name)}, $sub. ${l.changeAlert}',
              child: SizedBox(
                width: 54,
                height: 48,
                child: Center(child: InkIcon(mode == 'sound' ? 'bell' : 'bell_off', size: 22, fill: mode == 'sound' ? t.soft : null, color: mode == 'off' ? t.muted : t.ink)),
              ),
            ),
        ],
      ),
    );
  }
}

class _NoPlace extends StatelessWidget {
  const _NoPlace();
  @override
  Widget build(BuildContext context) => QuestPage(
    root: true,
    title: context.l.navPrayer,
    subtitle: context.l.prayerNeedsPlace,
    children: [
      const SizedBox(height: 60),
      const Center(child: InkIcon('prayer', size: 120, width: 1.2)),
      const SizedBox(height: 18),
      Text(context.l.setLocation, textAlign: TextAlign.center, style: context.h(22)),
      const SizedBox(height: 6),
      Text(context.l.locationWhy, textAlign: TextAlign.center, style: context.b(14, c: context.t.muted)),
      const SizedBox(height: 18),
      PillButton(context.l.chooseLocation, onTap: () => context.push('/place')),
    ],
  );
}

// --- Qibla ------------------------------------------------------------------

/// Android reports magnetic north, iOS already true north.
Future<double> declination(double lat, double lng) async {
  if (!isAndroid) return 0;
  try {
    return await const MethodChannel('solo_quest/native').invokeMethod<double>('declination', {'lat': lat, 'lng': lng}) ?? 0;
  } catch (_) {
    return 0;
  }
}

class DialPainter extends CustomPainter {
  const DialPainter(this.bearing, this.heading, this.t, {this.small = false});

  /// Degrees from true north.
  final double bearing, heading;
  final Tokens t;
  final bool small;

  @override
  void paint(Canvas c, Size s) {
    final r = s.shortestSide / 2, o = s.center(Offset.zero);
    final line = Paint()
      ..color = t.dark ? t.ink : t.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = small ? 1.6 : 4
      ..strokeCap = StrokeCap.round;
    c.drawCircle(o, r - line.strokeWidth / 2, Paint()..color = t.card);
    c.drawCircle(o, r - line.strokeWidth / 2, line);
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(-heading * pi / 180);
    if (!small) {
      for (var i = 0; i < 24; i++) {
        final main = i % 6 == 0;
        c.save();
        c.rotate(i * pi / 12);
        c.drawLine(Offset(0, -r + 9), Offset(0, -r + (main ? 23 : 17)), line..strokeWidth = main ? 3 : 1.6);
        c.restore();
      }
    }
    for (final (i, x) in (small ? ['N'] : ['N', 'E', 'S', 'W']).indexed) {
      final p = TextPainter(
        text: TextSpan(text: x, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontVariations: const [FontVariation('wght', 800)], fontSize: small ? 7.5 : 20, color: t.ink)),
        textDirection: TextDirection.ltr,
      )..layout();
      final d = r - (small ? 8 : 40), a = i * pi / 2;
      c.save();
      c.translate(d * sin(a), -d * cos(a));
      // Letters stay upright while the dial turns.
      c.rotate(heading * pi / 180);
      p.paint(c, Offset(-p.width / 2, -p.height / 2));
      c.restore();
    }
    c.rotate(bearing * pi / 180);
    final k = r / 148;
    final hand = Path()
      ..moveTo(0, -128 * k)
      ..lineTo(24 * k, 12 * k)
      ..lineTo(0, 0)
      ..lineTo(-24 * k, 12 * k)
      ..close();
    c.drawPath(hand, Paint()..color = const Color(0xFFE2A31C));
    c.drawPath(hand, line..strokeWidth = small ? 1.4 : 2.6);
    if (!small) {
      final box = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0, -124 * k), width: 28 * k, height: 28 * k), const Radius.circular(3));
      c.drawRRect(box, Paint()..color = const Color(0xFF17121F));
      c.drawRect(Rect.fromCenter(center: Offset(0, -128 * k), width: 28 * k, height: 4 * k), Paint()..color = const Color(0xFFE2A31C));
      if (t.dark) c.drawRRect(box, line..strokeWidth = 1.4);
    }
    c.drawCircle(Offset.zero, (small ? 11 : 9) * k, Paint()..color = t.ink);
    c.restore();
  }

  @override
  bool shouldRepaint(DialPainter o) => o.bearing != bearing || o.heading != heading || o.t != t;
}

class QiblaPage extends ConsumerStatefulWidget {
  const QiblaPage({super.key});
  @override
  ConsumerState<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends ConsumerState<QiblaPage> {
  StreamSubscription<CompassEvent>? _sub;
  double _dec = 0;
  double? _heading, _accuracy;
  bool _was = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(settingsProvider).place;
    if (p != null) declination(p.lat, p.lng).then((d) => mounted ? setState(() => _dec = d) : null);
    if (!isAndroid && !isIOS) return;
    _sub = FlutterCompass.events?.listen((e) {
      // Negative means the phone cannot tell true north right now.
      final h = e.heading == null || e.heading! < 0 && isIOS ? null : (e.heading! + _dec + 360) % 360;
      if (mounted) {
        setState(() {
          _heading = h;
          _accuracy = e.accuracy;
        });
      }
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, p = ref.watch(settingsProvider.select((s) => s.place));
    if (p == null) return const _NoPlace();
    final b = qiblaBearing(p.lat, p.lng), h = _heading;
    final off = h == null ? null : ((b - h + 540) % 360) - 180, facing = off != null && off.abs() < 5;
    if (facing && !_was) WidgetsBinding.instance.addPostFrameCallback((_) => buzz(ref));
    _was = facing;
    final poor = h != null && (_accuracy == null || _accuracy! > 25);
    return QuestPage(
      title: l.qibla,
      subtitle: cityName(l, p.name),
      children: [
        const SizedBox(height: 40),
        Semantics(
          label: l.qiblaBearing(b.round()),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 296),
              child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: DialPainter(b, h ?? 0, t))),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Text('${b.round()}°', textAlign: TextAlign.center, style: context.h(32, w: 700)),
        Semantics(
          liveRegion: true,
          child: Text(
            h == null
                ? l.noCompass
                : facing
                ? l.facingQibla
                : l.turnUntilUp,
            textAlign: TextAlign.center,
            style: context.b(14, c: facing ? t.link : t.muted),
          ),
        ),
        const SizedBox(height: 22),
        InkCard(
          child: Text(
            h == null
                ? l.noCompassHelp(b.round())
                : poor
                ? l.calibrate
                : '${l.holdFlat}${_accuracy == null ? '' : ' ${l.accuracy(_accuracy!.round())}'}',
            textAlign: TextAlign.center,
            style: context.b(13, w: 800),
          ),
        ),
      ],
    );
  }
}

// --- reminders --------------------------------------------------------------

class PrayerRemindersPage extends ConsumerWidget {
  const PrayerRemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), through = ref.watch(scheduledThroughProvider).value;
    return QuestPage(
      title: fullApp ? l.prayerReminders : l.prayerAndLocation,
      subtitle: fullApp ? l.eachPrayer : null,
      children: [
        if (fullApp) RowsCard([
          for (final p in obligatory)
            InfoRow(
              icon: s.prayerAlert(p) == 'sound' ? 'bell' : 'bell_off',
              title: prayerName(l, p),
              sub: '${alertText(context, s, p)}${s.prayerAdvance(p) == 0 && s.prayerAlert(p) != 'off' && s.remindPrayer ? ' · ${l.onTime}' : ''}',
              onTap: () => _edit(context, ref, p),
              trailing: InkSwitch(
                s.remindPrayer && s.prayerAlert(p) != 'off',
                label: prayerName(l, p),
                onChanged: (v) => ref.put({'alert.$p': v ? 'sound' : 'off', if (v) 'remindPrayer': true}),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        RowsCard([
          if (fullApp) InfoRow(title: l.adhanSound, value: soundName(context, s), onTap: () => _sound(context, ref)),
          InfoRow(
            title: l.calcMethod,
            value: methodName(l, s.method),
            onTap: () async {
              final m = await choose(context, l.calcMethod, {for (final m in methods) m: methodName(l, m)}, s.method, note: l.methodNote);
              if (m != null) await ref.put({'method': m});
            },
          ),
          InfoRow(
            title: l.asrTime,
            value: s.hanafi ? l.hanafi : l.standard,
            onTap: () => ref.put({'hanafi': !s.hanafi}),
          ),
          InfoRow(
            title: l.highLatitude,
            value: latitudeName(l, s.latitudeRule),
            onTap: () async {
              final m = await choose(context, l.highLatitude, {for (final m in latitudeRules) m: latitudeName(l, m)}, s.latitudeRule, note: l.highLatitudeNote);
              if (m != null) await ref.put({'latitudeRule': m});
            },
          ),
          InfoRow(title: l.adjustByHand, value: s.offsets.values.every((v) => v == 0) ? l.zeroMin : l.adjusted, onTap: () => _offsets(context)),
          InfoRow(
            title: l.hijriAdjust,
            value: s.hijriAdjust == 0 ? l.noChange : l.nDays(s.hijriAdjust),
            onTap: () async {
              final d = await choose(context, l.hijriAdjust, {for (var i = -2; i <= 2; i++) i: i == 0 ? l.noChange : '${i > 0 ? '+' : ''}${l.nDays(i)}'}, s.hijriAdjust);
              if (d != null) await ref.put({'hijriAdjust': d});
            },
          ),
          InfoRow(title: l.privateLog, sub: l.privateLogSub, trailing: InkSwitch(s.prayerLog, label: l.privateLog, onChanged: (v) => ref.put({'prayerLog': v}))),
        ]),
        if (fullApp) ...[
        const SizedBox(height: 12),
        PillButton(l.testReminder, tone: Tone.soft, onTap: () => testReminder(context, ref, 'prayer')),
        const SizedBox(height: 10),
        Text(
          through == null
              ? l.nothingScheduled
              : l.scheduledThrough(plainDay(context, localDay(DateTime.fromMillisecondsSinceEpoch(through), ref.read(zoneProvider)()))),
          textAlign: TextAlign.center,
          style: context.b(12.5, c: t.muted),
        ),
        const ExactAlarmNote(),
        ],
      ],
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, String p) => openSheet<void>(
    context,
    (_) => Consumer(
      builder: (c, ref, _) {
        final l = c.l, s = ref.watch(settingsProvider);
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: [
            Text(prayerName(l, p), style: c.h(20)),
            Section(l.alert),
            Pills(items: {'sound': l.sound, 'silent': l.silent, 'off': l.off}, value: s.prayerAlert(p), onChanged: (v) => ref.put({'alert.$p': v, if (v != 'off') 'remindPrayer': true})),
            Section(l.reminderBeforePrayer),
            Pills(items: {0: l.off, 5: l.spanMin(5), 10: l.spanMin(10), 15: l.spanMin(15), 30: l.spanMin(30)}, value: s.prayerAdvance(p), fontSize: 12.5, onChanged: (v) => ref.put({'advance.$p': v})),
          ],
        );
      },
    ),
  );

  Future<void> _offsets(BuildContext context) => openSheet<void>(
    context,
    (_) => Consumer(
      builder: (c, ref, _) {
        final l = c.l, s = ref.watch(settingsProvider);
        final t = s.prayer == null ? null : prayerTimes(s.prayer!, localDay(ref.watch(minuteProvider), s.prayer!.zone));
        void set(String p, int v) => ref.put({
          'offsets': {...s.offsets, p: v.clamp(-60, 60)},
        });
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: [
            Text(l.adjustByHand, style: c.h(20)),
            const SizedBox(height: 4),
            Text(l.adjustNote, style: c.b(13, c: c.t.muted)),
            const SizedBox(height: 10),
            RowsCard([
              for (final p in prayerRows)
                InfoRow(
                  title: prayerName(l, p),
                  sub: t == null ? null : hhmm(minuteOf(t[p]!)),
                  trailing: Row(
                    children: [
                      Pressable(onTap: () => set(p, (s.offsets[p] ?? 0) - 1), label: l.earlier(prayerName(l, p)), child: const SizedBox(width: 48, height: 48, child: Center(child: InkIcon('minus', size: 20)))),
                      SizedBox(width: 34, child: Text('${s.offsets[p] ?? 0}', textAlign: TextAlign.center, style: c.h(16))),
                      Pressable(onTap: () => set(p, (s.offsets[p] ?? 0) + 1), label: l.later(prayerName(l, p)), child: const SizedBox(width: 48, height: 48, child: Center(child: InkIcon('plus', size: 20)))),
                    ],
                  ),
                ),
            ]),
          ],
        );
      },
    ),
  );

  Future<void> _sound(BuildContext context, WidgetRef ref) async {
    final l = context.l, s = ref.read(settingsProvider), sounds = ref.read(soundsProvider);
    final pick = await choose(context, l.adhanSound, {
      'chime': l.softChime,
      'system': l.standardAlert,
      if (s.ownAdhan != null) 'own': l.ownRecording,
      if (!kIsWeb) 'choose': l.chooseRecording,
      if (s.ownAdhan != null) 'play': l.playRecording,
    }, s.adhanSound, note: l.adhanNote);
    switch (pick) {
      case null:
        return;
      case 'play':
        await sounds.preview(file: s.ownAdhan);
      case 'choose':
        final f = await FilePicker.pickFile(type: FileType.audio);
        if (f?.path == null) return;
        // Copied, because picker files are temporary.
        final to = File('${(await getApplicationSupportDirectory()).path}/adhan.${f!.path!.split('.').last}');
        await File(f.path!).copy(to.path);
        await ref.put({'ownAdhan': to.path, 'adhanSound': 'own'});
      case final v:
        await ref.put({'adhanSound': v});
        if (v == 'chime') await sounds.preview();
    }
  }
}

/// Sends one real system notification after two seconds of nothing hidden.
Future<void> testReminder(BuildContext context, WidgetRef ref, String kind) async {
  final l = context.l, port = ref.read(portProvider);
  if (ref.read(notifyAllowedProvider) == false) {
    context.push('/reminders-off');
    return;
  }
  try {
    await port.test(kind, l.testTitle, l.testBody, settings: ref.read(settingsProvider));
    if (context.mounted) toast(context, l.testSent);
  } catch (_) {
    if (context.mounted) toast(context, l.testFailed);
  }
}

/// Android can withhold exact alarms. Say so, and offer the switch.
class ExactAlarmNote extends ConsumerStatefulWidget {
  const ExactAlarmNote({super.key});
  @override
  ConsumerState<ExactAlarmNote> createState() => _ExactAlarmNoteState();
}

class _ExactAlarmNoteState extends ConsumerState<ExactAlarmNote> {
  bool _exact = true;
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final e = await ref.read(portProvider).exactAllowed();
      if (mounted) setState(() => _exact = e);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(minuteProvider, (_, _) => _check());
    if (_exact) return const SizedBox.shrink();
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: InkCard(
        color: context.t.danger,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.inexactTitle, style: context.b(14.5, w: 800)),
            Text(l.inexactBody, style: context.b(12.5, c: context.t.muted)),
            LinkButton(l.allowExact, onTap: () => ref.read(portProvider).requestExact()),
          ],
        ),
      ),
    );
  }
}

// --- place ------------------------------------------------------------------

/// Automatic location, or a city typed or picked by hand.
class PlacePage extends ConsumerStatefulWidget {
  const PlacePage({super.key});
  @override
  ConsumerState<PlacePage> createState() => _PlacePageState();
}

class _PlacePageState extends ConsumerState<PlacePage> {
  final _q = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _auto() async {
    setState(() => _busy = true);
    await findPlace(context, ref);
    if (!mounted) return;
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, now = ref.watch(settingsProvider.select((s) => s.place)), q = _q.text.trim().toLowerCase();
    final found = cities.where((c) => '${c.name} ${cityName(l, c.name)}'.toLowerCase().contains(q)).toList();
    return QuestPage(
      title: l.location,
      subtitle: now == null ? l.notSet : cityName(l, now.name),
      children: [
        PillButton(l.useMyLocation, icon: 'pin', tone: Tone.soft, busy: _busy, onTap: _auto),
        const SizedBox(height: 6),
        Text(l.locationPrivacy, textAlign: TextAlign.center, style: context.b(12.5, c: context.t.muted)),
        const SizedBox(height: 12),
        Field(label: l.searchCity, controller: _q, onChanged: (_) => setState(() {})),
        RowsCard([
          for (final c in found)
            InfoRow(
              title: cityName(l, c.name),
              minHeight: 48,
              onTap: () {
                ref.put({'place': c.toJson()});
                goBack(context);
              },
              trailing: now?.name == c.name && !now!.auto ? InkIcon('check', size: 18, width: 3, color: context.t.link, label: l.selected) : const SizedBox(width: 18),
            ),
          InfoRow(title: l.enterCoordinates, sub: l.enterCoordinatesSub, onTap: () => _coordinates(context, ref)),
        ]),
      ],
    );
  }
}

Future<void> _coordinates(BuildContext context, WidgetRef ref) async {
  final name = TextEditingController(), lat = TextEditingController(), lng = TextEditingController(), l = context.l;
  const kb = TextInputType.numberWithOptions(decimal: true, signed: true);
  final place = await openSheet<Place>(
    context,
    (_) => StatefulBuilder(
      builder: (c, set) {
        final a = double.tryParse(lat.text.trim()), b = double.tryParse(lng.text.trim());
        final ok = name.text.trim().isNotEmpty && a != null && b != null && a.abs() <= 90 && b.abs() <= 180;
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: [
            Text(l.enterCoordinates, style: c.h(20)),
            const SizedBox(height: 8),
            Field(label: l.cityName, controller: name, onChanged: (_) => set(() {})),
            tiles([
              Field(label: l.latitude, hint: '31.95', controller: lat, keyboard: kb, onChanged: (_) => set(() {})),
              Field(label: l.longitude, hint: '35.91', controller: lng, keyboard: kb, onChanged: (_) => set(() {})),
            ]),
            Text(l.usesPhoneZone(ref.read(zoneProvider)().name), style: c.b(12.5, c: c.t.muted)),
            const SizedBox(height: 10),
            PillButton(l.save, onTap: ok ? () => Navigator.pop(c, Place(name.text.trim(), a, b, ref.read(zoneProvider)().name)) : null),
          ],
        );
      },
    ),
  );
  if (place == null) return;
  await ref.put({'place': place.toJson()});
  if (context.mounted) goBack(context);
}

/// Asks once, explains a refusal, and never blocks manual entry.
Future<bool> findPlace(BuildContext context, WidgetRef ref) async {
  final l = context.l;
  final (p, why) = await ref.read(locateProvider)(l.myLocation);
  if (p != null) {
    await ref.put({'place': p.toJson()});
    return true;
  }
  if (!context.mounted) return false;
  final text = switch (why!.name) {
    'off' => l.locationOff,
    'blocked' => l.locationBlocked,
    'denied' => l.locationDenied,
    _ => l.locationFailed,
  };
  why.name == 'blocked' ? toast(context, text, action: l.open, onAction: openAppSettings) : toast(context, text);
  return false;
}
