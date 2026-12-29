import 'dart:ui' show FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../l10n/names.dart';
import '../scenery/stage.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'home.dart' show HomeScene;

/// Developer only: every companion in every pose on every scene.
class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});
  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  Companion _c = Companion.personal;
  String _scene = 'cloud';
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(children: [for (final c in Companion.values) Padding(padding: const EdgeInsets.all(3), child: ChoiceChip(label: Text(c.label), selected: c == _c, onSelected: (_) => setState(() => _c = c)))]),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [for (final s in themeIds) Padding(padding: const EdgeInsets.all(3), child: ChoiceChip(label: Text(s), selected: s == _scene, onSelected: (_) => setState(() => _scene = s)))]),
          ),
          Expanded(
            child: GridView.extent(
              maxCrossAxisExtent: 190,
              padding: const EdgeInsets.all(8),
              children: [
                for (final p in Pose.values)
                  SceneThumb(
                    _scene,
                    child: Column(children: [Expanded(child: PoseImage(_c, p, size: 160)), ColoredBox(color: Colors.white, child: Text(p.key, style: const TextStyle(color: Colors.black)))]),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

double percentile(List<double> v, double p) => v.isEmpty ? 0 : (v..sort())[((v.length - 1) * p).round()];

/// Developer only: counts unique scene samples separately from drawn frames.
class PerformancePage extends ConsumerStatefulWidget {
  const PerformancePage({super.key});
  @override
  ConsumerState<PerformancePage> createState() => _PerformancePageState();
}

class _PerformancePageState extends ConsumerState<PerformancePage> {
  final _frames = <FrameTiming>[];
  String _report = '';
  bool _on = false;

  void _add(List<FrameTiming> f) => _frames.addAll(f);

  Future<void> _record() async {
    final clock = lastScene.value;
    if (clock == null) return setState(() => _report = 'No animated scene is active.');
    final hz = View.of(context).display.refreshRate, binding = WidgetsBinding.instance;
    clock.stamps.clear();
    _frames.clear();
    SceneClock.recording = _on = true;
    setState(() {});
    binding.addTimingsCallback(_add);
    await Future<void>.delayed(const Duration(seconds: 30));
    binding.removeTimingsCallback(_add);
    SceneClock.recording = _on = false;
    final s = clock.stamps, budget = 1000 / hz;
    final gaps = [for (var i = 1; i < s.length; i++) (s[i] - s[i - 1]) / 1000];
    final ui = [for (final f in _frames) f.buildDuration.inMicroseconds / 1000], raster = [for (final f in _frames) f.rasterDuration.inMicroseconds / 1000];
    final span = s.length < 2 ? 1 : (s.last - s.first) / 1e6;
    if (!mounted) return;
    setState(
      () => _report =
          'refresh ${hz.toStringAsFixed(1)} Hz, mode ${clock.pacer.mode.name}, tier ${clock.tier}\n'
          'scene samples/s ${((s.length - 1) / span).toStringAsFixed(2)} (${s.length} in ${span.toStringAsFixed(1)} s)\n'
          'p95 gap ${percentile(gaps, .95).toStringAsFixed(2)} ms\n'
          'frames drawn ${_frames.length}\n'
          'p95 UI ${percentile(ui, .95).toStringAsFixed(2)} ms, p95 raster ${percentile(raster, .95).toStringAsFixed(2)} ms\n'
          'over budget (${budget.toStringAsFixed(2)} ms): UI ${ui.where((x) => x > budget).length}, raster ${raster.where((x) => x > budget).length}',
    );
    debugPrint('PERF $_report');
  }

  @override
  Widget build(BuildContext context) => QuestPage(
    title: 'Frame timing',
    subtitle: '30 seconds on this device',
    inShell: false,
    children: [
      const HomeScene(),
      const SizedBox(height: 12),
      PillButton(_on ? 'Recording…' : 'Record', onTap: _on ? null : _record),
      const SizedBox(height: 12),
      SelectableText(_report, style: context.b(14)),
      if (_report.isNotEmpty) LinkButton('Copy', onTap: () => Clipboard.setData(ClipboardData(text: _report))),
      Text(themeName(context.l, ref.watch(settingsProvider.select((s) => s.theme)))),
    ],
  );
}
