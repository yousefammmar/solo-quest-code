import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/resolver.dart';
import '../domain/quests.dart';
import '../motion/pacer.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'providers.dart';

/// Where XP sparks land while Home is showing.
final xpBarKey = GlobalKey(debugLabel: 'xp-bar');

OverlayEntry? _sparks;

void cancelSparks() {
  _sparks?.remove();
  _sparks = null;
}

/// Up to eight sparks fly to the XP bar in 350 ms. Purely visual: the reward
/// is already saved, touches pass through, and a newer burst replaces this one.
void flySparks(BuildContext context, MotionMode mode) {
  if (mode == MotionMode.reduced || MediaQuery.disableAnimationsOf(context)) return;
  final from = context.findRenderObject() as RenderBox?, bar = xpBarKey.currentContext;
  final to = bar?.findRenderObject() as RenderBox?;
  if (from == null || to == null || !to.attached || !to.hasSize || !TickerMode.valuesOf(bar!).enabled) return;
  final a = from.localToGlobal(from.size.center(Offset.zero)), b = to.localToGlobal(to.size.centerLeft(const Offset(30, 0)));
  cancelSparks();
  late final OverlayEntry e;
  e = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        onEnd: () {
          if (_sparks == e) cancelSparks();
        },
        builder: (_, t, _) => CustomPaint(size: Size.infinite, painter: _SparkPainter(a, b, t, mode == MotionMode.saver ? 4 : 8)),
      ),
    ),
  );
  _sparks = e;
  Overlay.of(context, rootOverlay: true).insert(e);
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.a, this.b, this.t, this.n);
  final Offset a, b;
  final double t;
  final int n;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = Tokens.yellow, line = Paint()
      ..color = Tokens.onYellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < n; i++) {
      final u = Curves.easeInOutCubic.transform(((t - i * .035) / (1 - n * .035)).clamp(0, 1));
      if (u <= 0 || u >= 1) continue;
      final side = Offset(cos(i * 2.4), sin(i * 2.4)) * 26 * sin(u * pi);
      final o = Offset.lerp(a, b, u)! + side;
      c.drawCircle(o, 4.2 - 1.8 * u, p);
      c.drawCircle(o, 4.2 - 1.8 * u, line);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter o) => o.t != t;
}

/// Saves first, then celebrates. The snackbar offers undo.
Future<void> completeQuest(BuildContext context, WidgetRef ref, QuestView v) async {
  final repo = ref.read(repoProvider), mode = ref.read(settingsProvider).motion, l = context.l;
  final done = await repo.complete(v);
  buzz(ref);
  if (done) ref.read(reactionProvider.notifier).trigger(Pose.happy);
  if (!context.mounted) return;
  if (done) flySparks(context, mode);
  final live = ProviderScope.containerOf(context, listen: false);
  toast(
    context,
    done ? l.questDoneXp(v.xp) : l.progressSaved(v.count + 1, v.total),
    action: l.undo,
    onAction: () async {
      cancelSparks();
      live.read(reactionProvider.notifier).clear();
      await repo.undo(v);
    },
  );
}

Future<void> undoQuest(WidgetRef ref, QuestView v) async {
  cancelSparks();
  ref.read(reactionProvider.notifier).clear();
  await ref.read(repoProvider).undo(v);
}

Future<void> toggleQuest(BuildContext context, WidgetRef ref, QuestView v) =>
    v.done ? undoQuest(ref, v) : completeQuest(context, ref, v);

Future<void> drink(BuildContext context, WidgetRef ref, int ml) async {
  final repo = ref.read(repoProvider), l = context.l;
  await repo.addWater(ml);
  buzz(ref);
  ref.read(reactionProvider.notifier).trigger(Pose.drinkingWater);
  if (context.mounted) toast(context, l.waterAdded(ml), action: l.undo, onAction: repo.undoWater);
}
