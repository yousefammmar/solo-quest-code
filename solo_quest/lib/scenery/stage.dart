import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../motion/pacer.dart';
import 'painters.dart';

/// The shared clock of one visible scene. Painters listen to it directly, so
/// a tick repaints layers and never rebuilds the page around them.
class SceneClock extends ChangeNotifier {
  SceneClock(this.pacer);
  final ScenePacer pacer;
  double time = 0;
  int tier = 0;

  /// Vsync times of the last unique samples, for the profile report.
  final stamps = <int>[];
  static bool recording = false;

  void tick(Duration vsync) {
    final f = pacer.tick(vsync);
    if (f == Frame.skip) return;
    time = pacer.time;
    if (recording && f == Frame.sample) stamps.add(vsync.inMicroseconds);
    notifyListeners();
  }
}

class SceneScope extends InheritedWidget {
  const SceneScope({super.key, required this.clock, required super.child});
  final SceneClock clock;
  static SceneClock? of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<SceneScope>()?.clock;
  @override
  bool updateShouldNotify(SceneScope o) => o.clock != clock;
}

/// The most recently active clock, read by the performance page.
final lastScene = ValueNotifier<SceneClock?>(null);

/// Draws scenery behind [child] and owns the single ticker for both.
class SceneStage extends StatefulWidget {
  const SceneStage({super.key, required this.scene, required this.mode, this.child, this.light = DayLight.day, this.radius = 0, this.sky = false});
  final String scene;
  final MotionMode mode;
  final Widget? child;
  final DayLight light;
  final double radius;

  /// Skip the foreground, for full-page skies.
  final bool sky;

  @override
  State<SceneStage> createState() => _SceneStageState();
}

class _SceneStageState extends State<SceneStage> with SingleTickerProviderStateMixin {
  late final clock = SceneClock(ScenePacer(mode: widget.mode));
  late final Ticker _ticker = createTicker(clock.tick);
  final _governor = QualityGovernor();
  late final AppLifecycleListener _life;
  Duration? _prevFrame;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onHide: () => _ticker.muted = true,
      onShow: () {
        clock.pacer.reset();
        _ticker.muted = !TickerMode.valuesOf(context).enabled;
      },
    );
    SchedulerBinding.instance.addTimingsCallback(_timings);
  }

  void _timings(List<FrameTiming> frames) {
    if (!mounted || !_ticker.isTicking) return;
    final budget = 1000 / clock.pacer.hz;
    for (final f in frames) {
      final at = Duration(microseconds: f.timestampInMicroseconds(FramePhase.rasterFinish));
      final dt = _prevFrame == null ? 0.0 : (at - _prevFrame!).inMicroseconds / 1000;
      _prevFrame = at;
      final ui = f.buildDuration.inMicroseconds / 1000, raster = f.rasterDuration.inMicroseconds / 1000;
      if (_governor.add(workMs: ui > raster ? ui : raster, budgetMs: budget, dtMs: dt.clamp(0, 100))) {
        // Order: particles and glow, then parallax and interpolation, then rate.
        clock.tier = _governor.tier;
        clock.pacer
          ..interpolation = _governor.tier < 2
          ..slowdown = _governor.tier < 3 ? 1 : 2;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    clock.pacer.hz = View.of(context).display.refreshRate.clamp(30, 240).toDouble();
    _sync();
  }

  @override
  void didUpdateWidget(SceneStage old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    clock.pacer.mode = MediaQuery.disableAnimationsOf(context) ? MotionMode.reduced : widget.mode;
    final live = TickerMode.valuesOf(context).enabled;
    if (clock.pacer.mode == MotionMode.reduced) {
      _ticker.stop();
    } else {
      if (!_ticker.isActive) {
        clock.pacer.reset();
        _ticker.start();
      }
      if (live) lastScene.value = clock;
    }
    if (!live) clock.pacer.reset();
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_timings);
    if (lastScene.value == clock) lastScene.value = null;
    _life.dispose();
    _ticker.dispose();
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = sceneArt[widget.scene] ?? sceneArt['cloud']!;
    return SceneScope(
      clock: clock,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: StillPainter(art.back, widget.scene), isComplex: true)),
            RepaintBoundary(child: CustomPaint(painter: MovingPainter(art.move, clock))),
            if (!widget.sky) RepaintBoundary(child: CustomPaint(painter: StillPainter(art.front, '${widget.scene}.front'), isComplex: true)),
            if (widget.light != DayLight.day) CustomPaint(painter: LightPainter(widget.light)),
            ?widget.child,
          ],
        ),
      ),
    );
  }
}

/// A motionless scene for thumbnails.
class SceneThumb extends StatelessWidget {
  const SceneThumb(this.scene, {super.key, this.child});
  final String scene;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final art = sceneArt[scene] ?? sceneArt['cloud']!;
    return RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: StillPainter((c, s) {
            art.back(c, s);
            art.move(c, s, 0, 0);
            art.front(c, s);
          }, 'thumb.$scene'),
          child: child,
        ),
      ),
    );
  }
}
