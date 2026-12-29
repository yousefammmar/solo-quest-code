import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/progress.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'providers.dart';

/// Five destinations with their own preserved stacks.
class Shell extends ConsumerWidget {
  const Shell(this.nav, {super.key});
  final StatefulNavigationShell nav;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Milestones open once, after the reward is already saved.
    ref.listen(levelUpProvider, (_, to) {
      if (to != null) WidgetsBinding.instance.addPostFrameCallback((_) => context.mounted ? context.push('/level-up') : null);
    });
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: nav,
      bottomNavigationBar: NavBar(index: nav.currentIndex, onTap: (i) => nav.goBranch(i, initialLocation: i == nav.currentIndex)),
    );
  }
}

/// The level reached beyond the last one celebrated, or null.
final levelUpProvider = Provider<int?>((ref) {
  if (!ref.watch(statsReadyProvider)) return null;
  final level = ref.watch(statsProvider.select((s) => s.level.level));
  final seen = ref.watch(settingsProvider.select((s) => s.seenLevel));
  return level > seen ? level : null;
});

bool ranksUp(int from, int to) => rankFor(from) != rankFor(to);

class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t, l = context.l;
    final items = [('home', l.navHome), ('quest', l.navQuests), ('calendar', l.navCalendar), ('prayer', l.navPrayer), ('shield', l.navHero)];
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 13),
      child: Align(
        heightFactor: 1,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.all(5),
          constraints: const BoxConstraints(maxWidth: 560),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(33),
            border: Border.all(color: t.outline, width: kOutline),
            boxShadow: [BoxShadow(color: t.shadow, offset: const Offset(0, 3))],
          ),
          child: Row(
            children: [
              for (final (i, e) in items.indexed)
                Expanded(
                  child: Pressable(
                    onTap: () => onTap(i),
                    label: e.$2,
                    selected: i == index,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      constraints: const BoxConstraints(minHeight: 53),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(color: i == index ? t.soft : t.soft.withValues(alpha: 0), borderRadius: BorderRadius.circular(20)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkIcon(e.$1, size: 24, width: 2),
                          const SizedBox(height: 1),
                          MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.25,
                            child: FittedBox(child: Text(e.$2, style: context.b(11.5, w: i == index ? 900 : 700))),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
