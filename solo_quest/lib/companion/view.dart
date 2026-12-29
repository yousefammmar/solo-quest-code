import 'dart:math';

import 'package:flutter/material.dart';

import '../scenery/stage.dart';
import 'resolver.dart';

/// One still pose, decoded near its display size.
class PoseImage extends StatelessWidget {
  const PoseImage(this.companion, this.pose, {super.key, this.size = 64, this.shadowOnly = false, this.fit = BoxFit.contain});
  final Companion companion;
  final Pose pose;
  final double size;
  final BoxFit fit;

  /// Silhouette for locked collectibles.
  final bool shadowOnly;

  @override
  Widget build(BuildContext context) {
    final px = min(448, (size * MediaQuery.devicePixelRatioOf(context)).ceil());
    return Image.asset(
      poseAsset(companion, pose),
      width: size,
      height: size,
      cacheWidth: px,
      fit: fit,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      gaplessPlayback: true,
      color: shadowOnly ? const Color(0x73332A4A) : null,
      colorBlendMode: shadowOnly ? BlendMode.srcIn : null,
    );
  }
}

/// The living companion: floats on the scene clock, crossfades between poses
/// with a small settle, and hops once when tapped.
class CompanionView extends StatefulWidget {
  const CompanionView({super.key, required this.companion, required this.pose, required this.size, this.onTap, this.label});
  final Companion companion;
  final Pose pose;
  final double size;
  final VoidCallback? onTap;
  final String? label;

  @override
  State<CompanionView> createState() => _CompanionViewState();
}

class _CompanionViewState extends State<CompanionView> with SingleTickerProviderStateMixin {
  late final _hop = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  DateTime _last = DateTime(0);

  void _tap() {
    final now = DateTime.now();
    if (now.difference(_last) < const Duration(milliseconds: 900)) return;
    _last = now;
    if (!MediaQuery.disableAnimationsOf(context)) _hop.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = SceneScope.of(context), still = MediaQuery.disableAnimationsOf(context);
    final lying = widget.pose == Pose.sleeping || widget.pose == Pose.relaxing;
    final art = RepaintBoundary(
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: still ? 120 : 240),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: still
              ? child
              : ScaleTransition(
                  alignment: Alignment.bottomCenter,
                  scale: Tween(begin: .92, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn)),
                  child: child,
                ),
        ),
        child: PoseImage(widget.companion, widget.pose, size: widget.size, key: ValueKey((widget.companion, widget.pose))),
      ),
    );
    return Semantics(
      label: widget.label,
      image: true,
      button: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: AnimatedBuilder(
          animation: Listenable.merge([clock, _hop]),
          child: art,
          builder: (_, child) {
            final t = clock?.time ?? 0;
            final hop = sin(_hop.value * pi);
            return Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..translateByDouble(0, sin(t * 1.7) * (lying ? 1.2 : 2.6) - hop * 12, 0, 1)
                // Uniform scale only: faces and bodies are never stretched.
                ..scaleByDouble(1 + hop * .04, 1 + hop * .04, 1, 1),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// Warms up only the active companion's likely next poses.
void warmUp(BuildContext context, Companion c, double size) {
  final px = min(448, (size * MediaQuery.devicePixelRatioOf(context)).ceil());
  for (final p in const [Pose.happy, Pose.drinkingWater, Pose.encouraging]) {
    precacheImage(ResizeImage(AssetImage(poseAsset(c, p)), width: px), context);
  }
}
