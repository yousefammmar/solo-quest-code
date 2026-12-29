import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/coordinator.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/dates.dart';
import '../data/settings.dart';
import '../domain/progress.dart';
import '../l10n/app_localizations.dart';
import '../l10n/names.dart';
import '../scenery/stage.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'home.dart' show companionName, groupDigits;

const rarityColor = {'common': Color(0xFFD9DCE3), 'rare': Color(0xFFBFE0FF), 'epic': Color(0xFFDCC9FF), 'legendary': Color(0xFFFFE29B)};
const _ink = Color(0xFF17121F);

/// The worn title: a kept one, or whatever the current rank earns.
String wornTitle(AppLocalizations l, AppSettings s, Stats x) {
  final kept = s.title?.split(':');
  return kept != null && kept.length == 2 ? titleFor(l, kept[0], kept[1]) : titleFor(l, x.level.rank, x.topSkill);
}

/// Outfits are feasible overlays: a coloured aura behind the untouched art.
class Dressed extends ConsumerWidget {
  const Dressed(this.companion, this.pose, {super.key, required this.size});
  final Companion companion;
  final Pose pose;
  final double size;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(settingsProvider.select((s) => s.outfit));
    return CustomPaint(painter: AuraPainter(id), child: PoseImage(companion, pose, size: size));
  }
}

class AuraPainter extends CustomPainter {
  const AuraPainter(this.outfit);
  final String outfit;
  @override
  void paint(Canvas c, Size s) {
    if (outfit == 'everyday') return;
    final color = Color(outfits.firstWhere((o) => o.id == outfit, orElse: () => outfits.first).color);
    final o = Offset(s.width / 2, s.height * .55), r = s.shortestSide * .47;
    c.drawCircle(o, r, Paint()..color = color.withValues(alpha: .38));
    c.drawCircle(
      o,
      r,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(2, s.width * .025),
    );
  }

  @override
  bool shouldRepaint(AuraPainter o) => o.outfit != outfit;
}

// --- hero tab ---------------------------------------------------------------

class HeroPage extends ConsumerStatefulWidget {
  const HeroPage({super.key, this.collection = false});
  final bool collection;
  @override
  ConsumerState<HeroPage> createState() => _HeroPageState();
}

class _HeroPageState extends ConsumerState<HeroPage> {
  late bool _collection = widget.collection;

  @override
  Widget build(BuildContext context) {
    final l = context.l, earned = ref.watch(earnedProvider);
    final n = stickers.where((s) => earned.contains('sticker:${s.pose}')).length;
    return QuestPage(
      root: true,
      title: _collection ? l.yourStickers : l.myProgress,
      subtitle: _collection ? l.stickersUnlocked(n, stickers.length) : l.smallSteps,
      children: [
        Pills(items: {false: l.statistics, true: l.collection}, value: _collection, onChanged: (v) => setState(() => _collection = v)),
        const SizedBox(height: 10),
        ...(_collection ? _collectionView(context) : _statistics(context)),
      ],
    );
  }

  List<Widget> _statistics(BuildContext context) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), x = ref.watch(statsProvider);
    final c = Companion.of(s.companion), week = x.last7(x.xpByDay), chest = nextChest(x.level.level);
    final path = [for (final id in ['reader', 'scholar', 'deep_work', 'master']) skillTrees['mind']!.firstWhere((n) => n.id == id)];
    final maxSkill = skills.map(x.skill).fold(10, max);
    return [
      InkCard(
        color: t.soft,
        padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 13, 10),
        onTap: () => context.push('/hero/character'),
        child: Row(
          children: [
            Dressed(c, Pose.encouraging, size: 96),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${s.name.isEmpty ? l.hero : s.name} · ${l.lv(x.level.level)}', style: context.h(19, w: 700)),
                  Text('${l.rankShort(x.level.rank)} · ${l.titleIs(wornTitle(l, s, x))}', style: context.b(12.5, c: t.muted, w: 800)),
                  const SizedBox(height: 7),
                  ProgressPill(x.level.fraction, height: 15),
                  const SizedBox(height: 3),
                  Text(l.xpToLevel(x.level.need - x.level.into, x.level.level + 1), style: context.b(12, w: 800)),
                ],
              ),
            ),
          ],
        ),
      ),
      Section(l.skills),
      InkCard(
        padding: const EdgeInsets.fromLTRB(13, 6, 13, 6),
        onTap: () => context.push('/hero/character'),
        child: Column(
          children: [
            for (final k in skills)
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: Row(
                    children: [
                      InkIcon(skillIcon[k]!, size: 15, width: 2.4),
                      const SizedBox(width: 8),
                      Expanded(flex: 4, child: Text(skillName(l, k), style: context.b(12.5, w: 800))),
                      Expanded(flex: 9, child: ProgressPill(x.skill(k) / maxSkill, color: Tokens.skill[k], height: 11)),
                      SizedBox(width: 32, child: Text('${x.skill(k)}', textAlign: TextAlign.end, style: context.b(13, w: 900))),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      Section(l.last7, trailing: Text('${groupDigits(week.fold(0, (a, b) => a + b))} XP', style: context.b(12.5, c: t.link, w: 900))),
      GestureDetector(
        onTap: () => context.push('/hero/weekly'),
        child: WeekBars(values: week, labels: [for (var i = 6; i >= 0; i--) weekdayShort(context, addDays(x.today, -i))], color: t.primary, height: 56, unit: 'XP', lastSoft: true),
      ),
      Section(l.intelligenceTree, trailing: LinkButton(l.seeAll, size: 12.5, minSize: 36, onTap: () => context.push('/hero/skills'))),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, n) in path.indexed) ...[
            if (i > 0)
              Expanded(
                child: SizedBox(height: 44, child: CustomPaint(painter: _Link(x.nodeOpen(n), t))),
              ),
            SizedBox(
              width: 66,
              child: Pressable(
                onTap: () => context.push('/hero/skills'),
                child: Column(
                  children: [
                    _Node(n.icon, x.nodeOpen(n), size: 44),
                    const SizedBox(height: 3),
                    Text(x.nodeOpen(n) ? nodeName(l, n.id) : l.locked, textAlign: TextAlign.center, maxLines: 2, style: context.b(11.5, w: 800, height: 1.1)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 10),
      tiles([
        _Mini(const _Chest(open: 0, size: 38), chest == null ? l.allChests : l.chestAt(chest), () => context.push('/hero/inventory')),
        _Mini(const InkIcon('flame', size: 32, fill: Color(0xFFFF9A4A), width: 1.8, color: _ink), l.streakDays(x.streak), () => context.push('/hero/achievements')),
        _Mini(CustomPaint(size: const Size(34, 34), painter: StarPainter(Tokens.yellow)), l.pagesRead(x.metric('pages')), () => context.push('/hero/achievements')),
      ], gap: 8),
      const SizedBox(height: 10),
      RowsCard([
        InfoRow(icon: 'shield', title: l.achievements, sub: l.earnedOf(badges.where((b) => ref.watch(earnedProvider).contains('badge:${b.id}')).length, badges.length), onTap: () => context.push('/hero/achievements')),
        InfoRow(icon: 'cap', title: l.inventory, sub: l.inventorySub, onTap: () => context.push('/hero/inventory')),
        InfoRow(icon: 'chart', title: l.weeklyStats, sub: l.weeklyStatsSub, onTap: () => context.push('/hero/weekly')),
      ]),
    ];
  }

  List<Widget> _collectionView(BuildContext context) {
    final l = context.l, c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    return [
      grid(3, [for (final s in stickers) _StickerCard(c, s)]),
      Section(l.outfits),
      const OutfitRow(),
      Section(l.backgrounds),
      const PlaceRow(),
      const SizedBox(height: 10),
      PillButton(l.inventory, tone: Tone.soft, onTap: () => context.push('/hero/inventory')),
    ];
  }
}

/// Equal cells that grow with their text.
Widget grid(int columns, List<Widget> cells, {double gap = 8}) => Column(
  children: [
    for (var i = 0; i < cells.length; i += columns)
      Padding(
        padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
        child: tiles([for (var j = i; j < i + columns; j++) j < cells.length ? cells[j] : const SizedBox.shrink()], gap: gap),
      ),
  ],
);

class _Mini extends StatelessWidget {
  const _Mini(this.art, this.text, this.onTap);
  final Widget art;
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkCard(
    radius: 18,
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 7),
    onTap: onTap,
    child: Column(
      children: [SizedBox(height: 38, child: Center(child: art)), const SizedBox(height: 2), Text(text, textAlign: TextAlign.center, style: context.b(11.5, w: 900))],
    ),
  );
}

class _StickerCard extends ConsumerWidget {
  const _StickerCard(this.c, this.s);
  final Companion c;
  final Sticker s;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, own = ref.watch(earnedProvider).contains('sticker:${s.pose}'), x = ref.watch(statsProvider), p = Pose.of(s.pose);
    final goal = goalText(l, s.goal.metric, x.metric(s.goal.metric), s.goal.target);
    return InkCard(
      radius: 18,
      color: rarityColor[s.rarity],
      padding: const EdgeInsets.fromLTRB(3, 5, 3, 6),
      label: '${poseName(l, s.pose)}, ${rarityName(l, s.rarity)}, ${own ? l.owned : goal}',
      onTap: () => openSheet<void>(
        context,
        (sheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PoseImage(c, p, size: 210, shadowOnly: !own),
              Text(poseName(l, s.pose), style: sheet.h(22)),
              Text('${rarityName(l, s.rarity)} · ${own ? l.owned : goal}', textAlign: TextAlign.center, style: sheet.b(14, c: sheet.t.muted)),
              if (!own) ...[const SizedBox(height: 10), ProgressPill(x.toward(s.goal))],
              const SizedBox(height: 14),
              PillButton(
                l.useReaction,
                onTap: own
                    ? () {
                        Navigator.pop(sheet);
                        ref.read(reactionProvider.notifier).trigger(p);
                        context.go('/home');
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
      child: Column(
        children: [
          PoseImage(c, p, size: 92, shadowOnly: !own),
          Text(poseName(l, s.pose), textAlign: TextAlign.center, style: context.h(13, w: 500, c: _ink)),
          Text(own ? rarityName(l, s.rarity) : goal, textAlign: TextAlign.center, style: context.b(11, w: 800, c: _ink, height: 1.15)),
        ],
      ),
    );
  }
}

class OutfitRow extends ConsumerWidget {
  const OutfitRow({super.key, this.all = false});
  final bool all;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, earned = ref.watch(earnedProvider), now = ref.watch(settingsProvider.select((s) => s.outfit));
    return grid(4, [
      for (final o in all ? outfits : outfits.take(4))
        () {
          final own = earned.contains('outfit:${o.id}');
          return InkCard(
            radius: 17,
            color: now == o.id ? t.soft : null,
            selected: now == o.id,
            padding: const EdgeInsets.fromLTRB(3, 8, 3, 6),
            label: '${outfitName(l, o.id)}, ${own ? l.owned : l.goalLevel(o.goal.target)}',
            onTap: own ? () => ref.put({'outfit': o.id}) : () => toast(context, l.unlocksAt(l.goalLevel(o.goal.target))),
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Color(o.color).withValues(alpha: own ? 1 : .35),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: t.dark ? t.ink : _ink, width: 2),
                  ),
                  child: now == o.id ? InkIcon('check', size: 16, width: 3.4, color: o.id == 'shadow' || o.id == 'royal' ? Colors.white : _ink) : null,
                ),
                const SizedBox(height: 4),
                Text(own ? outfitName(l, o.id) : l.goalLevel(o.goal.target), textAlign: TextAlign.center, style: context.b(11, w: 800, height: 1.15)),
              ],
            ),
          );
        }(),
    ]);
  }
}

/// Scenery is free to choose and separate from the theme colours.
class PlaceRow extends ConsumerWidget {
  const PlaceRow({super.key, this.all = false});
  final bool all;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), now = s.scenery ?? s.theme;
    return grid(all ? 2 : 4, [
      for (final id in all ? themeIds : themeIds.take(4))
        Pressable(
          onTap: () => ref.put({'scenery': id == s.theme ? null : id}),
          label: placeName(l, id),
          selected: now == id,
          child: Container(
            height: all ? 104 : 62,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.outline, width: now == id ? 3.2 : kOutline),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SceneThumb(id),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      color: Colors.white.withValues(alpha: .86),
                      child: Text(placeName(l, id), textAlign: TextAlign.center, style: context.b(11.5, w: 900, c: _ink)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ]);
  }
}

SkillNode itemNode(Item i) => skillTrees.values.expand((e) => e).firstWhere((n) => n.item == i.id);
bool ownsItem(Item i, Set<String> earned) => earned.contains('node:${itemNode(i).id}');

/// Undoing progress can lock an item again, so ownership is checked here.
List<Item> wornItems(AppSettings s, Set<String> earned) => [
  for (final id in s.equipped)
    for (final i in items)
      if (i.id == id && ownsItem(i, earned)) i,
];

// --- character --------------------------------------------------------------

class CharacterPage extends ConsumerWidget {
  const CharacterPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), x = ref.watch(statsProvider), c = Companion.of(s.companion);
    final worn = wornItems(s, ref.watch(earnedProvider));
    return QuestPage(
      title: c == Companion.personal ? l.myCharacter : companionName(l, c),
      subtitle: '${l.levelN(x.level.level)} · ${wornTitle(l, s, x)}',
      children: [
        Container(
          height: 253,
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: t.outline, width: kOutline)),
          child: SceneStage(
            scene: s.scenery ?? s.theme,
            mode: s.motion,
            radius: 22,
            child: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, .8),
                  child: CustomPaint(
                    painter: AuraPainter(s.outfit),
                    child: CompanionView(companion: c, pose: Pose.excited, size: 190, label: l.companionLabel(companionName(l, c), poseName(l, 'excited'))),
                  ),
                ),
                PositionedDirectional(
                  start: 13,
                  top: 9,
                  end: 100,
                  child: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.h(19, w: 700, c: (s.scenery ?? s.theme) == 'night' ? Colors.white : const Color(0xFF17213F))),
                ),
                PositionedDirectional(end: 12, top: 14, child: Tag(l.rankShort(x.level.rank), color: Tokens.yellow, size: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 9),
        ProgressPill(x.level.fraction, height: 16),
        Text(l.xpOf(groupDigits(x.level.into), groupDigits(x.level.need)), textAlign: TextAlign.end, style: context.b(12, w: 800)),
        const SizedBox(height: 6),
        InkCard(
          child: Semantics(
            label: [for (final k in skills) '${skillName(l, k)} ${x.skill(k)}'].join(', '),
            excludeSemantics: true,
            child: SizedBox(height: 190, child: CustomPaint(size: Size.infinite, painter: RadarPainter([for (final k in _radar) x.skill(k)], [for (final k in _radar) '${skillShort(l, k)} ${x.skill(k)}'], t, context.b(11.5, w: 900)))),
          ),
        ),
        const SizedBox(height: 9),
        if (worn.isEmpty)
          InkCard(child: Text(l.nothingEquipped, textAlign: TextAlign.center, style: context.b(13, c: t.muted)))
        else
          grid(4, [
            for (final i in worn)
              InkCard(
                radius: 17,
                padding: const EdgeInsets.fromLTRB(3, 9, 3, 7),
                onTap: () => context.push('/hero/inventory'),
                child: Column(children: [InkIcon(i.icon, size: 21), const SizedBox(height: 3), Text(itemName(l, i.id), textAlign: TextAlign.center, style: context.b(11, w: 800, height: 1.15))]),
              ),
          ]),
        const SizedBox(height: 12),
        tiles([
          PillButton(l.changeCompanion, tone: Tone.plain, height: 46, onTap: () => context.push('/companion')),
          PillButton(l.inventory, tone: Tone.soft, height: 46, onTap: () => context.push('/hero/inventory')),
        ]),
      ],
    );
  }
}

const _radar = ['strength', 'intelligence', 'focus', 'vitality', 'discipline', 'creativity', 'social'];

class RadarPainter extends CustomPainter {
  const RadarPainter(this.values, this.labels, this.t, this.style);
  final List<int> values;
  final List<String> labels;
  final Tokens t;
  final TextStyle style;
  @override
  void paint(Canvas c, Size s) {
    final o = Offset(s.width / 2, s.height / 2 + 5), r = s.height * .39, n = values.length, top = values.fold(10, max);
    Offset p(int i, double k) => o + Offset(sin(2 * pi * i / n), -cos(2 * pi * i / n)) * r * k;
    Path ring(double Function(int) k) => Path()..addPolygon([for (var i = 0; i < n; i++) p(i, k(i))], true);
    final thin = Paint()
      ..color = t.muted.withValues(alpha: .5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (final k in const [1 / 3, 2 / 3, 1.0]) {
      c.drawPath(ring((_) => k), thin);
    }
    final shape = ring((i) => max(.06, values[i] / top));
    c.drawPath(shape, Paint()..color = t.primary.withValues(alpha: .42));
    c.drawPath(
      shape,
      Paint()
        ..color = t.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < n; i++) {
      final tp = TextPainter(text: TextSpan(text: labels[i], style: style), textDirection: TextDirection.ltr)..layout();
      final at = p(i, 1.0) + Offset(sin(2 * pi * i / n), -cos(2 * pi * i / n)) * 13, dx = sin(2 * pi * i / n);
      tp.paint(c, at - Offset(tp.width * (.5 - dx * .5), tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(RadarPainter o) => o.values.toString() != values.toString() || o.t != t;
}

// --- skill tree -------------------------------------------------------------

class _Node extends StatelessWidget {
  const _Node(this.icon, this.open, {this.size = 58});
  final String icon;
  final bool open;
  final double size;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: open ? t.soft : t.track,
        borderRadius: BorderRadius.circular(size * .44),
        border: Border.all(color: open ? (t.dark ? t.ink : t.outline) : t.muted, width: size > 50 ? 2.6 : 2),
      ),
      alignment: Alignment.center,
      child: InkIcon(icon, size: size * .44, color: open ? t.ink : t.muted, width: 2.2),
    );
  }
}

class _Link extends CustomPainter {
  const _Link(this.open, this.t);
  final bool open;
  final Tokens t;
  @override
  void paint(Canvas c, Size s) => _drawLink(c, Offset(-10, s.height / 2), Offset(s.width + 10, s.height / 2), open ? 1 : 0, t);
  @override
  bool shouldRepaint(_Link o) => o.open != open || o.t != t;
}

void _drawLink(Canvas c, Offset a, Offset b, double grown, Tokens t) {
  final d = b - a, n = d.distance;
  final dash = Paint()
    ..color = t.muted.withValues(alpha: .6)
    ..strokeWidth = 4;
  if (grown < 1) {
    for (var x = 0.0; x < n; x += 11) {
      c.drawLine(a + d * (x / n), a + d * (min(x + 6, n) / n), dash);
    }
  }
  if (grown > 0) {
    c.drawLine(
      a,
      a + d * grown,
      Paint()
        ..color = t.primary
        ..strokeWidth = 5,
    );
  }
}

class SkillTreePage extends ConsumerStatefulWidget {
  const SkillTreePage({super.key});
  @override
  ConsumerState<SkillTreePage> createState() => _SkillTreePageState();
}

class _SkillTreePageState extends ConsumerState<SkillTreePage> {
  String _tab = 'mind';

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, x = ref.watch(statsProvider), nodes = skillTrees[_tab]!;
    final lead = switch (_tab) {
      'mind' => 'intelligence',
      'body' => 'strength',
      'spirit' => 'discipline',
      _ => 'social',
    };
    // The first locked node whose parents are open is the next step.
    final next = nodes.where((n) => !x.nodeOpen(n) && n.parents.every((p) => x.nodeOpen(nodes.firstWhere((e) => e.id == p)))).firstOrNull;
    const step = 110.0;
    return QuestPage(
      title: l.skillTree,
      subtitle: '${skillName(l, lead)} ${x.skill(lead)}',
      children: [
        Pills(items: {'mind': l.mind, 'body': l.body, 'spirit': l.spirit, 'social': l.socialTree}, value: _tab, onChanged: (v) => setState(() => _tab = v)),
        const SizedBox(height: 16),
        // Trees read the same in both directions, so positions stay fixed.
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: step * 3 + 84,
            child: LayoutBuilder(
              builder: (_, c) {
                Offset at(SkillNode n) => Offset(n.x * (c.maxWidth - 90) + 45, n.row * step + 29);
                return TweenAnimationBuilder<double>(
                  key: ValueKey(_tab),
                  tween: Tween(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 300),
                  builder: (_, v, child) => CustomPaint(
                    painter: _TreePainter([
                      for (final n in nodes)
                        for (final p in n.parents) (at(nodes.firstWhere((e) => e.id == p)), at(n), x.nodeOpen(n)),
                    ], v, t),
                    child: child,
                  ),
                  child: Stack(
                    children: [
                      for (final n in nodes)
                        Positioned(
                          left: at(n).dx - 60,
                          top: at(n).dy - 29,
                          width: 120,
                          child: Pressable(
                            onTap: () => _show(n),
                            label: '${nodeName(l, n.id)}, ${x.nodeOpen(n) ? l.unlocked : goalText(l, n.goal.metric, x.metric(n.goal.metric), n.goal.target)}',
                            child: Column(
                              children: [
                                _Node(n.icon, x.nodeOpen(n)),
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  color: t.bg.withValues(alpha: .8),
                                  child: Text(nodeName(l, n.id), style: context.b(12, w: 900)),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkCard(
          child: Row(
            children: [
              PoseImage(Companion.of(ref.watch(settingsProvider.select((s) => s.companion))), next == null ? Pose.celebrating : Pose.thinking, size: 84),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(next == null ? l.treeDone : l.nextNode(nodeName(l, next.id)), style: context.b(15, w: 900)),
                    Text(next == null ? l.treeDoneBody : _need(next, x), style: context.b(13, c: t.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _need(SkillNode n, Stats x) {
    final l = context.l, item = items.where((i) => i.id == n.item).firstOrNull;
    return '${goalText(l, n.goal.metric, x.metric(n.goal.metric), n.goal.target)}${item == null ? '' : '. ${l.unlocksItem(itemName(l, item.id))}'}';
  }

  void _show(SkillNode n) {
    final x = ref.read(statsProvider), l = context.l;
    openSheet<void>(
      context,
      (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Node(n.icon, x.nodeOpen(n), size: 72),
            const SizedBox(height: 8),
            Text(nodeName(l, n.id), style: c.h(21)),
            Text(_need(n, x), textAlign: TextAlign.center, style: c.b(14, c: c.t.muted)),
            const SizedBox(height: 12),
            ProgressPill(x.toward(n.goal)),
          ],
        ),
      ),
    );
  }
}

class _TreePainter extends CustomPainter {
  const _TreePainter(this.links, this.v, this.t);
  final List<(Offset, Offset, bool)> links;
  final double v;
  final Tokens t;
  @override
  void paint(Canvas c, Size s) {
    for (final (a, b, open) in links) {
      _drawLink(c, a, b, open ? v : 0, t);
    }
  }

  @override
  bool shouldRepaint(_TreePainter o) => o.v != v || o.links != links;
}

// --- inventory --------------------------------------------------------------

class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});
  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  String _tab = 'items';
  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), earned = ref.watch(earnedProvider), c = Companion.of(s.companion);
    final worn = [for (final i in wornItems(s, earned)) i.id];
    final mine = [for (final x in stickers) if (earned.contains('sticker:${x.pose}')) x];
    return QuestPage(
      title: l.inventory,
      subtitle: l.itemsEquipped(worn.length),
      children: [
        Pills(items: {'items': l.items, 'outfits': l.outfits, 'places': l.places}, value: _tab, onChanged: (v) => setState(() => _tab = v)),
        const SizedBox(height: 10),
        ...switch (_tab) {
          'outfits' => [
            Center(child: Dressed(c, Pose.happy, size: 190)),
            const SizedBox(height: 8),
            Text(l.outfitNote, textAlign: TextAlign.center, style: context.b(13, c: t.muted)),
            const SizedBox(height: 10),
            const OutfitRow(all: true),
          ],
          'places' => [const PlaceRow(all: true)],
          _ => [
            grid(3, [
              for (final i in items)
                () {
                  final own = ownsItem(i, earned), on = worn.contains(i.id);
                  return InkCard(
                    radius: 18,
                    color: on ? t.soft : null,
                    selected: on,
                    padding: const EdgeInsets.fromLTRB(4, 14, 4, 9),
                    onTap: own
                        ? () => ref.put({'equipped': on ? ([...worn]..remove(i.id)) : [...worn.take(3), i.id]})
                        : () => toast(context, l.unlocksWith(nodeName(l, itemNode(i).id))),
                    child: Opacity(
                      opacity: own ? 1 : .5,
                      child: Column(
                        children: [
                          InkIcon(i.icon, size: 29),
                          const SizedBox(height: 6),
                          Text(itemName(l, i.id), textAlign: TextAlign.center, style: context.b(12.5, w: 900)),
                          Text(own ? skillName(l, i.tag) : l.locked, textAlign: TextAlign.center, style: context.b(11, c: t.muted)),
                        ],
                      ),
                    ),
                  );
                }(),
            ]),
            Section(l.stickerReactions),
            if (mine.isEmpty)
              InkCard(child: Text(l.noStickers, textAlign: TextAlign.center, style: context.b(13, c: t.muted)))
            else
              grid(4, [
                for (final x in mine)
                  InkCard(
                    radius: 17,
                    padding: const EdgeInsets.all(4),
                    label: l.reactWith(poseName(l, x.pose)),
                    onTap: () {
                      ref.read(reactionProvider.notifier).trigger(Pose.of(x.pose));
                      context.go('/home');
                    },
                    child: PoseImage(c, Pose.of(x.pose), size: 74),
                  ),
              ]),
          ],
        },
      ],
    );
  }
}

// --- achievements -----------------------------------------------------------

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, x = ref.watch(statsProvider), earned = ref.watch(earnedProvider);
    final c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    final got = {for (final u in ref.rows(unlocksProvider)) u.id: u.at};
    return QuestPage(
      title: l.achievements,
      subtitle: l.earnedOf(badges.where((b) => earned.contains('badge:${b.id}')).length, badges.length),
      children: [
        for (final b in badges)
          () {
            final own = earned.contains('badge:${b.id}'), at = got['badge:${b.id}'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkCard(
                padding: const EdgeInsetsDirectional.fromSTEB(11, 5, 12, 5),
                child: MergeSemantics(
                  child: Row(
                    children: [
                      PoseImage(c, Pose.of(b.pose), size: 62),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(badgeName(l, b.id), style: context.b(14.5, w: 900)),
                            Text(
                              own && at != null
                                  ? l.earnedOn(dayMonth(context, localDay(DateTime.fromMillisecondsSinceEpoch(at), ref.read(zoneProvider)())))
                                  : goalText(l, b.goal.metric, x.metric(b.goal.metric), b.goal.target),
                              style: context.b(12.5, c: t.muted),
                            ),
                            const SizedBox(height: 4),
                            ProgressPill(own ? 1 : x.toward(b.goal), color: own ? Tokens.yellow : t.primary, height: 11),
                          ],
                        ),
                      ),
                      if (own) ...[const SizedBox(width: 10), Tag(l.done, color: Tokens.yellow, size: 12)],
                    ],
                  ),
                ),
              ),
            );
          }(),
      ],
    );
  }
}

// --- milestones -------------------------------------------------------------

class StarPainter extends CustomPainter {
  const StarPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), r = s.shortestSide / 2 - 2;
    final p = Path()..addPolygon([for (var i = 0; i < 10; i++) o + Offset(sin(i * pi / 5), -cos(i * pi / 5)) * (i.isEven ? r : r * .47)], true);
    c.drawPath(p, Paint()..color = color);
    c.drawPath(
      p,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.6, r * .11)
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(StarPainter o) => o.color != color;
}

const _stars = [
  (.23, .07, 19.0, Color(0xFF8C74E8)),
  (.845, .105, 25.0, Color(0xFFF07BA0)),
  (.12, .14, 33.0, Color(0xFFFFD45B)),
  (.77, .26, 17.0, Color(0xFF5DC98A)),
  (.10, .307, 17.0, Color(0xFF54BCF6)),
  (.87, .425, 37.0, Color(0xFFFFD45B)),
  (.153, .497, 21.0, Color(0xFF8C74E8)),
  (.92, .615, 19.0, Color(0xFF54BCF6)),
];

/// Under 1.5 s from start to rest; any tap skips to the end.
class _Milestone extends ConsumerStatefulWidget {
  const _Milestone({required this.color, required this.pose, required this.poseSize, required this.title, required this.sub, required this.body, required this.actions});
  final Color color;
  final Pose pose;
  final double poseSize;
  final String title, sub;
  final Widget body;
  final List<Widget> actions;
  @override
  ConsumerState<_Milestone> createState() => _MilestoneState();
}

class _MilestoneState extends ConsumerState<_Milestone> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _a.value = 1 : (_a.value == 0 ? _a.forward() : null);
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  Widget _in(double from, double to, Widget child) {
    final c = CurvedAnimation(parent: _a, curve: Interval(from, to, curve: Curves.easeOutBack));
    return AnimatedBuilder(
      animation: c,
      builder: (_, w) => Opacity(opacity: c.value.clamp(0, 1), child: Transform.scale(scale: .7 + .3 * c.value, child: w)),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    final size = MediaQuery.sizeOf(context);
    return Theme(
      // Milestone pages keep their own light paper in every theme.
      data: buildTheme(AppSettings({'theme': 'cloud'}), Brightness.light, arabic: context.arabic),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: widget.color,
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _a.value = 1,
            child: Stack(
              children: [
                ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: _a,
                    builder: (_, _) => Stack(
                      children: [
                        for (final (i, s) in _stars.indexed)
                          Positioned(
                            left: size.width * s.$1 - s.$3 / 2,
                            top: size.height * s.$2 - s.$3 / 2,
                            child: Transform.scale(
                              scale: Curves.easeOutBack.transform(((_a.value - .25 - i * .05) / .3).clamp(0, 1)),
                              child: CustomPaint(size: Size.square(s.$3), painter: StarPainter(s.$4)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  minimum: const EdgeInsets.only(top: 40, bottom: 14),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          children: [
                            Align(alignment: AlignmentDirectional.centerEnd, child: AnimatedBuilder(animation: _a, builder: (_, _) => Visibility.maintain(visible: _a.value < 1, child: LinkButton(l.skip, onTap: () => _a.value = 1)))),
                            Center(child: _in(0, .45, PoseImage(c, widget.pose, size: min(widget.poseSize, size.height * .4)))),
                            _in(
                              .3,
                              .6,
                              Column(
                                children: [
                                  Semantics(header: true, child: Text(widget.title, textAlign: TextAlign.center, style: context.h(26, w: 700))),
                                  Text(widget.sub, textAlign: TextAlign.center, style: context.b(14.5, c: context.t.muted, w: 800)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            _in(.5, .85, widget.body),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Column(children: widget.actions)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

List<String> rewardsBetween(int from, int to) => [for (var i = from + 1; i <= to; i++) ...?levelRewards[i]];

String rewardName(AppLocalizations l, String id) {
  final v = id.split(':');
  return v[0] == 'outfit' ? l.outfitReward(outfitName(l, v[1])) : l.stickerReward(poseName(l, v[1]));
}

class LevelUpPage extends ConsumerStatefulWidget {
  const LevelUpPage({super.key});
  @override
  ConsumerState<LevelUpPage> createState() => _LevelUpPageState();
}

class _LevelUpPageState extends ConsumerState<LevelUpPage> {
  // Frozen at entry: saving must not change what is on screen.
  late final int _from = ref.read(settingsProvider).seenLevel, _to = max(_from, ref.read(statsProvider).level.level);
  late final _rewards = rewardsBetween(_from, _to);
  bool _open = false;

  Future<void> _continue() async {
    final router = GoRouter.of(context);
    await ref.put({'seenLevel': _to});
    if (!mounted) return;
    if (rankFor(_from) != rankFor(_to)) {
      router.pushReplacement('/rank-up?from=${rankFor(_from)}&to=${rankFor(_to)}');
    } else {
      goBack(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, chest = _rewards.isNotEmpty;
    final c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) => did ? null : _continue(),
      child: _Milestone(
        color: const Color(0xFFE7DCFF),
        pose: Pose.excited,
        poseSize: 340,
        title: l.levelReached(_to),
        sub: l.effortAdded,
        body: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: InkCard(
            child: Column(
              children: [
                if (chest)
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: _open ? 1 : 0),
                    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    builder: (_, v, _) => _Chest(open: v, size: 64),
                  ),
                Text(l.newRewards, style: context.b(14, w: 900)),
                Text(
                  [if (chest) l.treasureChest, l.skillsGrew].join(' · '),
                  textAlign: TextAlign.center,
                  style: context.b(13.5, c: const Color(0xFF56607C), w: 800),
                ),
                if (_open)
                  for (final r in _rewards)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (r.startsWith('sticker'))
                            PoseImage(c, Pose.of(r.split(':')[1]), size: 46)
                          else
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(color: Color(outfits.firstWhere((o) => o.id == r.split(':')[1]).color), borderRadius: BorderRadius.circular(10), border: Border.all(color: _ink, width: 2)),
                            ),
                          const SizedBox(width: 10),
                          Flexible(child: Text(rewardName(l, r), style: context.b(14.5, w: 900))),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
        actions: [
          if (chest && !_open) ...[
            PillButton(
              l.openChest,
              onTap: () {
                buzz(ref);
                setState(() => _open = true);
              },
            ),
            LinkButton(l.continue_, onTap: _continue),
          ] else ...[
            PillButton(l.continue_, onTap: _continue),
            const SizedBox(height: 48),
          ],
        ],
      ),
    );
  }
}

class RankUpPage extends ConsumerWidget {
  const RankUpPage({super.key, required this.from, required this.to});
  final String from, to;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, skill = ref.watch(statsProvider.select((s) => s.topSkill));
    Widget badge(String r, double size, Color c) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(size * .42), border: Border.all(color: _ink, width: size > 80 ? 3 : 2.2)),
      child: FittedBox(child: Text(r, style: context.h(size * .44, w: 700, c: const Color(0xFF17213F)))),
    );
    return _Milestone(
      color: const Color(0xFFFFF5D9),
      pose: Pose.celebrating,
      poseSize: 320,
      title: l.rankN(to),
      sub: l.newTitle(titleFor(l, to, skill)),
      body: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          badge(from, 76, const Color(0xFFDFE3EA)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: InkIcon('arrow', size: 28, color: Color(0xFF17213F))),
          badge(to, 104, Tokens.yellow),
        ],
      ),
      actions: [
        PillButton(
          l.wearTitle,
          onTap: () {
            ref.put({'title': '$to:$skill'});
            goBack(context);
          },
        ),
        LinkButton(
          l.keepTitle,
          onTap: () {
            if (ref.read(settingsProvider).title == null) ref.put({'title': '$from:$skill'});
            goBack(context);
          },
        ),
      ],
    );
  }
}

/// A small chest whose lid lifts from 0 to 1.
class _Chest extends StatelessWidget {
  const _Chest({required this.open, required this.size});
  final double open, size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size * 1.15, size), painter: _ChestPainter(open));
}

class _ChestPainter extends CustomPainter {
  const _ChestPainter(this.open);
  final double open;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.6, w * .045)
      ..strokeJoin = StrokeJoin.round;
    if (open > 0) {
      c.drawCircle(Offset(w / 2, h * .5), w * .42 * open, Paint()..color = const Color(0xFFFFE27A).withValues(alpha: .7));
    }
    final box = RRect.fromRectAndRadius(Rect.fromLTRB(w * .08, h * .5, w * .92, h * .92), Radius.circular(w * .06));
    c.drawRRect(box, Paint()..color = const Color(0xFFB9743C));
    c.drawRRect(box, line);
    c.save();
    c.translate(w * .08, h * .5);
    c.rotate(-.55 * open);
    c.translate(-w * .08, -h * .5 - h * .06 * open);
    final lid = RRect.fromRectAndCorners(Rect.fromLTRB(w * .08, h * .16, w * .92, h * .5), topLeft: Radius.circular(w * .22), topRight: Radius.circular(w * .22));
    c.drawRRect(lid, Paint()..color = const Color(0xFFD08C4C));
    c.drawRRect(lid, line);
    c.restore();
    final lock = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w / 2, h * .54), width: w * .2, height: h * .22), Radius.circular(w * .04));
    c.drawRRect(lock, Paint()..color = Tokens.yellow);
    c.drawRRect(lock, line);
  }

  @override
  bool shouldRepaint(_ChestPainter o) => o.open != open;
}
