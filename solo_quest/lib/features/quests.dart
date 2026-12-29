import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/platform.dart';
import '../app/actions.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/dates.dart';
import '../domain/progress.dart';
import '../domain/quests.dart';
import '../domain/recurrence.dart';
import '../l10n/names.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'quest_editor.dart';

class QuestsPage extends ConsumerStatefulWidget {
  const QuestsPage({super.key});
  @override
  ConsumerState<QuestsPage> createState() => _QuestsPageState();
}

class _QuestsPageState extends ConsumerState<QuestsPage> {
  String _tab = 'daily', _query = '';
  bool _search = false, _reorder = false;
  String? _skill;
  int? _priority;
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  bool _match(QuestView v) =>
      (_query.isEmpty || '${v.title} ${v.description}'.toLowerCase().contains(_query.toLowerCase())) &&
      (_skill == null || v.quest.skill == _skill) &&
      (_priority == null || v.quest.priority == _priority);

  Future<void> _filter() async {
    final l = context.l;
    await openSheet<void>(
      context,
      (_) => StatefulBuilder(
        builder: (c, set) {
          void both(VoidCallback f) {
            set(f);
            setState(() {});
          }

          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              Text(l.filter, style: c.h(20)),
              Section(l.priority),
              Pills<int>(items: {-1: l.any, 0: l.low, 1: l.medium, 2: l.high}, value: _priority ?? -1, onChanged: (v) => both(() => _priority = v < 0 ? null : v)),
              Section(l.skill),
              RowsCard([
                for (final s in ['', ...skills])
                  InfoRow(
                    title: s.isEmpty ? l.any : skillName(l, s),
                    icon: s.isEmpty ? null : skillIcon[s],
                    minHeight: 48,
                    onTap: () => both(() => _skill = s.isEmpty ? null : s),
                    trailing: (_skill ?? '') == s ? InkIcon('check', size: 18, color: c.t.link, width: 3, label: l.selected) : const SizedBox(width: 18),
                  ),
              ]),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, today = ref.watch(todayProvider);
    final ready = ref.watch(questsReadyProvider), s = ref.watch(settingsProvider), c = Companion.of(s.companion);
    final loadError = ref.watch(questsProvider).hasError;
    final day = ref.watch(todayQuestsProvider), overdue = ref.watch(overdueProvider), undated = ref.watch(undatedProvider).where((v) => !v.done && v.quest.kind == 'daily').toList();
    final weekly = ref.watch(weekliesProvider), bosses = ref.watch(bossesProvider), done = ref.watch(doneProvider);
    final archived = ref.rows(questsProvider).where((q) => q.archived).toList();
    final nDone = day.where((v) => v.done).length;

    if (!ready && !loadError) return _Loading(c);
    if (loadError) {
      return MessagePage(title: l.navQuests, companion: c, pose: Pose.thinking, headline: l.somethingWrong, body: l.savedOnPhone, action: l.tryAgain, onAction: () => ref.invalidate(questsProvider), root: true);
    }

    final nothing = day.isEmpty && overdue.isEmpty && undated.isEmpty && weekly.isEmpty && bosses.isEmpty && done.isEmpty && archived.isEmpty;
    if (nothing) {
      return MessagePage(title: l.navQuests, sub: l.nothingPlanned, companion: c, pose: Pose.thinking, headline: l.noQuestsYet, body: l.addSmallTask, action: l.addAQuest, onAction: () => editQuest(context, day: today), root: true);
    }

    Widget group(String title, List<QuestView> v, {String? note}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (v.isNotEmpty) Section(title, trailing: note == null ? null : Text(note, style: context.b(12.5, w: 800, c: t.link))),
        for (final x in v) Padding(padding: const EdgeInsets.only(bottom: 8), child: QuestTile(x)),
      ],
    );

    final open = day.where((v) => !v.done && _match(v)).toList(), finished = day.where((v) => v.done && _match(v)).toList();
    final List<Widget> body = switch (_tab) {
      'weekly' => [
        for (final v in weekly.where(_match)) Padding(padding: const EdgeInsets.only(bottom: 9), child: WeeklyCard(v)),
        if (weekly.isEmpty) _Nothing(l.noWeekly, l.addWeekly, () => editQuest(context, day: today, kind: 'weekly')),
      ],
      'boss' => [
        for (final v in bosses.where(_match)) Padding(padding: const EdgeInsets.only(bottom: 9), child: BossCard(v)),
        if (bosses.isEmpty) _Nothing(l.noBoss, l.addBoss, () => editQuest(context, kind: 'boss')),
      ],
      'done' => [
        for (final v in done.where(_match).take(100)) Padding(padding: const EdgeInsets.only(bottom: 8), child: QuestTile(v, showDay: true)),
        if (done.isEmpty) _Nothing(l.noneDone, null, null),
        if (archived.isNotEmpty) ...[
          Section(l.archived),
          RowsCard([
            for (final q in archived)
              InfoRow(
                title: q.title,
                trailing: LinkButton(l.restore, onTap: () => ref.read(repoProvider).archive(q.id, false)),
              ),
          ]),
        ],
      ],
      _ => [
        if (finished.isNotEmpty) ...[
          _Peek(c),
          Padding(padding: const EdgeInsets.only(bottom: 8), child: QuestTile(finished.first)),
        ],
        for (final v in open) Padding(padding: const EdgeInsets.only(bottom: 8), child: QuestTile(v)),
        for (final v in finished.skip(1)) Padding(padding: const EdgeInsets.only(bottom: 8), child: QuestTile(v)),
        if (open.isEmpty && finished.isEmpty)
          _Nothing(_query.isEmpty && _skill == null && _priority == null ? l.noneToday : l.noMatch, l.addAQuest, () => editQuest(context, day: today)),
        group(l.overdue, overdue.where(_match).toList(), note: l.noPenalty),
        group(l.anytime, undated.where(_match).toList()),
        if (weekly.isNotEmpty) ...[
          Section(l.weeklyChallenge, trailing: Text(l.daysLeft(7 - weekday(today)), style: context.b(12.5, w: 800, c: t.link))),
          for (final v in weekly.where(_match)) Padding(padding: const EdgeInsets.only(bottom: 9), child: WeeklyCard(v)),
        ],
        for (final v in bosses.where((v) => !v.done && _match(v))) Padding(padding: const EdgeInsets.only(bottom: 9), child: BossCard(v)),
      ],
    };

    return QuestPage(
      root: true,
      title: switch (_tab) {
        'weekly' => l.weeklyQuests,
        'boss' => l.bossQuests,
        'done' => l.doneQuests,
        _ => l.dailyQuests,
      },
      subtitle: l.doneToGo(nDone, day.length - nDone),
      trailing: RoundButton('plus', color: Tokens.yellow, size: 48, label: l.newQuest, onTap: () => editQuest(context, day: today, kind: _tab == 'done' ? 'daily' : _tab)),
      children: [
        Pills(items: {'daily': l.daily, 'weekly': l.weekly, 'boss': l.boss, 'done': l.done}, value: _tab, onChanged: (v) => setState(() => _tab = v)),
        Row(
          children: [
            _Tool('search', l.search, _search, () => setState(() {
              _search = !_search;
              if (!_search) {
                _q.clear();
                _query = '';
              }
            })),
            _Tool('gear', l.filter, _skill != null || _priority != null, _filter),
            if (_tab == 'daily' && open.length > 1) _Tool('undo', l.reorder, _reorder, () => setState(() => _reorder = !_reorder)),
          ],
        ),
        if (_search) Field(label: l.search, controller: _q, onChanged: (v) => setState(() => _query = v.trim())),
        if (_reorder && _tab == 'daily')
          _ReorderCard(open, onDone: () => setState(() => _reorder = false))
        else
          ...body,
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool(this.icon, this.text, this.on, this.onTap);
  final String icon, text;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: on,
    minSize: 44,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(end: 14, top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkIcon(icon, size: 16, color: on ? context.t.link : context.t.muted, width: 2.4),
          const SizedBox(width: 5),
          Text(text, style: context.b(12.5, w: 800, c: on ? context.t.link : context.t.muted)),
        ],
      ),
    ),
  );
}

/// The companion peeks over the first finished quest.
class _Peek extends StatelessWidget {
  const _Peek(this.c);
  final Companion c;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 26,
    child: OverflowBox(
      alignment: AlignmentDirectional.bottomEnd,
      maxHeight: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ClipRect(child: Align(alignment: Alignment.topCenter, heightFactor: .72, child: PoseImage(c, Pose.peeking, size: 60))),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14, bottom: 2),
            child: Transform.rotate(
              angle: .1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF17121F), width: 2)),
                child: Text(context.l.nice, style: context.h(13, w: 600, c: const Color(0xFF17121F))),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Nothing extends StatelessWidget {
  const _Nothing(this.text, this.action, this.onTap);
  final String text;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkCard(
    child: Column(
      children: [
        Text(text, textAlign: TextAlign.center, style: context.b(14, c: context.t.muted)),
        if (action != null) LinkButton(action!, onTap: onTap),
      ],
    ),
  );
}

class _ReorderCard extends ConsumerWidget {
  const _ReorderCard(this.items, {required this.onDone});
  final List<QuestView> items;
  final VoidCallback onDone;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    void move(int from, int to) {
      final ids = [for (final v in items) v.quest.id];
      ids.insert(to, ids.removeAt(from));
      ref.read(repoProvider).reorder(ids);
    }

    return Column(
      children: [
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          proxyDecorator: (c, _, _) => Material(color: Colors.transparent, child: c),
          onReorderItem: move,
          children: [
            for (final (i, v) in items.indexed)
              Padding(
                key: ValueKey(v.id),
                padding: const EdgeInsets.only(bottom: 8),
                child: InkCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(v.title, style: context.b(14.5, w: 800))),
                      // Buttons do the same job without dragging.
                      for (final (icon, to, text) in [('minus', i - 1, l.moveUp), ('plus', i + 1, l.moveDown)])
                        Pressable(
                          onTap: to < 0 || to >= items.length ? null : () => move(i, to),
                          label: '$text, ${v.title}',
                          child: SizedBox(
                            width: 44,
                            height: 48,
                            child: Center(
                              child: Opacity(
                                opacity: to < 0 || to >= items.length ? .3 : 1,
                                child: RotatedBox(quarterTurns: icon == 'minus' ? 1 : 3, child: const InkIcon('back', size: 18, width: 2.6)),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        PillButton(l.done, tone: Tone.soft, onTap: onDone),
      ],
    );
  }
}

String questLine(BuildContext context, WidgetRef ref, QuestView v, {bool showDay = false}) {
  final l = context.l;
  if (v.done) {
    final d = tz.TZDateTime.fromMillisecondsSinceEpoch(ref.read(zoneProvider)(), v.row!.doneAt!);
    final at = hhmm(minuteOf(d));
    return '${showDay ? '${shortDay(context, v.row!.doneDay!)}, $at' : l.doneAt(at)} · ${l.skillGrew(skillName(l, v.quest.skill))}';
  }
  return [
    difficultyName(l, v.quest.difficulty),
    if (v.day != null && v.day != ref.read(todayProvider)) shortDay(context, v.day!),
    if (v.minute != null) hhmm(v.minute!),
    if (v.steps.isNotEmpty) l.stepsOf(v.stepsDoneCount, v.steps.length) else if (v.repeats) l.repeatsShort else skillName(l, v.quest.skill),
  ].join(' · ');
}

class QuestTile extends ConsumerWidget {
  const QuestTile(this.v, {super.key, this.showDay = false});
  final QuestView v;
  final bool showDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t;
    final late = v.overdue(ref.watch(todayProvider), ref.watch(localNowProvider.select(minuteOf)));
    return InkCard(
      radius: 20,
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 13, 4),
      onTap: () => context.push('/quests/view/${Uri.encodeComponent(v.id)}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Row(
          children: [
            Builder(builder: (c) => CheckDot(v.done, label: v.done ? l.undoNamed(v.title) : l.completeNamed(v.title), onTap: () => toggleQuest(c, ref, v))),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    v.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.b(14.5, w: 800, height: 1.2).copyWith(decoration: v.done ? TextDecoration.lineThrough : null, decorationThickness: 2),
                  ),
                  Text(questLine(context, ref, v, showDay: showDay), style: context.b(12, c: t.muted)),
                  if (late && !v.done) Text(l.stillTime, style: context.b(12, c: t.link, w: 800)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Tag(xpText(v.xp), color: v.done ? Tokens.yellow : null),
          ],
        ),
      ),
    );
  }
}

class WeeklyCard extends ConsumerWidget {
  const WeeklyCard(this.v, {super.key});
  final QuestView v;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return InkCard(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 10, 4, 6),
      onTap: () => context.push('/quests/view/${Uri.encodeComponent(v.id)}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.title, style: context.b(14.5, w: 800)),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(child: ProgressPill(v.count / v.total)),
                    const SizedBox(width: 8),
                    Text('${v.count} / ${v.total}', style: context.b(12.5, w: 800)),
                    const SizedBox(width: 8),
                    Tag(xpText(v.xp), color: v.done ? Tokens.yellow : null),
                  ],
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
          Builder(builder: (c) => CheckDot(v.done, size: 28, label: v.done ? l.undoNamed(v.title) : l.completeNamed(v.title), onTap: () => toggleQuest(c, ref, v))),
        ],
      ),
    );
  }
}

class BossCard extends ConsumerWidget {
  const BossCard(this.v, {super.key});
  final QuestView v;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    return InkCard(
      color: context.t.soft,
      padding: const EdgeInsetsDirectional.fromSTEB(13, 13, 12, 12),
      onTap: () => context.push('/quests/view/${Uri.encodeComponent(v.id)}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tag(v.done ? l.defeated : l.bossQuest, color: Tokens.yellow, size: 12),
                const SizedBox(height: 4),
                Text(v.title, style: context.h(17, w: 500)),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(child: ProgressPill(v.count / v.total, color: Tokens.red, height: 13)),
                    const SizedBox(width: 9),
                    Text('${v.count} / ${v.total}', style: context.b(12.5, w: 800)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          PoseImage(c, v.done ? Pose.celebrating : Pose.exercising, size: 82),
        ],
      ),
    );
  }
}

/// Skeleton rows while the first query runs.
class _Loading extends StatelessWidget {
  const _Loading(this.c);
  final Companion c;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget bar(double w, double h) => Container(width: w, height: h, decoration: BoxDecoration(color: t.track, borderRadius: BorderRadius.circular(h / 2)));
    return Semantics(
      liveRegion: true,
      child: QuestPage(
        root: true,
        title: context.l.navQuests,
        subtitle: context.l.loadingDay,
        children: [
          Center(child: PoseImage(c, Pose.running, size: 190)),
          const SizedBox(height: 10),
          for (var i = 0; i < 4; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkCard(
                child: SizedBox(
                  height: 32,
                  child: Row(
                    children: [
                      bar(28, 28),
                      const SizedBox(width: 10),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(200, 12), bar(130, 10)]),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Centred companion, headline and actions: empty, error and blocked states.
class MessagePage extends StatelessWidget {
  const MessagePage({super.key, required this.title, this.sub, required this.companion, required this.pose, required this.headline, required this.body, required this.action, required this.onAction, this.second, this.onSecond, this.root = false, this.inShell = true, this.busy = false});
  final String title, headline, body, action;
  final String? sub, second;
  final Companion companion;
  final Pose pose;
  final VoidCallback? onAction, onSecond;
  final bool root, inShell, busy;
  @override
  Widget build(BuildContext context) => QuestPage(
    title: title,
    subtitle: sub,
    root: root,
    inShell: inShell,
    children: [
      const SizedBox(height: 40),
      Center(child: PoseImage(companion, pose, size: 280)),
      const SizedBox(height: 10),
      Text(headline, textAlign: TextAlign.center, style: context.h(24, w: 600)),
      const SizedBox(height: 6),
      Text(body, textAlign: TextAlign.center, style: context.b(14, c: context.t.muted)),
      const SizedBox(height: 18),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: PillButton(action, onTap: onAction, busy: busy)),
      if (second != null) LinkButton(second!, onTap: onSecond),
    ],
  );
}

class QuestDetailPage extends ConsumerWidget {
  const QuestDetailPage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, v = ref.watch(questViewProvider(id)), repo = ref.read(repoProvider);
    final c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion)));
    if (v == null) {
      if (!ref.watch(questsReadyProvider)) return _Loading(c);
      return MessagePage(title: l.questDetails, companion: c, pose: Pose.thinking, headline: l.questGone, body: l.questGoneBody, action: l.navQuests, onAction: () => context.go('/quests'));
    }
    final today = ref.watch(todayProvider), q = v.quest;
    final when = v.day == null
        ? l.anytime
        : [v.day == today ? l.today : shortDay(context, v.day!), if (v.minute != null) hhmm(v.minute!)].join(', ');
    return QuestPage(
      title: l.questDetails,
      subtitle: v.done
          ? l.done
          : v.steps.isNotEmpty
          ? l.stepsDone(v.stepsDoneCount, v.steps.length)
          : l.countOf(v.count, v.total),
      children: [
        InkCard(
          color: t.soft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Tag(q.kind == 'boss' ? l.bossQuest : q.kind == 'weekly' ? l.weeklyChallenge : q.priority == 2 ? l.mainQuest : l.dailyQuest, color: Tokens.yellow, size: 12),
              const SizedBox(height: 4),
              Text(v.title, style: context.h(20, w: 600)),
              if (v.description.isNotEmpty) Text(v.description, style: context.b(13.5, c: t.muted)),
            ],
          ),
        ),
        const SizedBox(height: 9),
        RowsCard([
          InfoRow(
            icon: 'calendar',
            title: when,
            sub: q.deadline != null ? l.dueOn(plainDay(context, q.deadline!)) : (v.repeats ? recurrenceText(context, l, Recurrence.parse(v.quest.recurrence)) : l.tapToMove),
            onTap: v.done ? null : () => moveQuest(context, ref, v),
          ),
          InfoRow(icon: skillIcon[q.skill], title: skillName(l, q.skill), sub: '${difficultyName(l, q.difficulty)} · ${xpText(v.xp)}'),
          if (fullApp) InfoRow(
            icon: 'bell',
            title: l.reminder,
            sub: v.minute == null && q.reminder != null ? l.reminderNeedsTime : reminderText(l, q.reminder),
            trailing: InkSwitch(q.reminder != null, label: l.reminder, onChanged: (on) => repo.setReminder(q.id, on ? 15 : null)),
          ),
        ]),
        if (v.steps.isNotEmpty) ...[
          Section(l.subtasks),
          RowsCard([
            for (final s in v.steps)
              InfoRow(
                title: s.title,
                minHeight: 48,
                trailing: CheckDot(v.done || v.stepsDone.contains(s.id), size: 27, label: s.title, onTap: v.done ? null : () => repo.toggleStep(v, s.id)),
              ),
          ]),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            PoseImage(c, v.done ? Pose.happy : Pose.onTaskCard, size: 118),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  if (!v.done) ...[
                    PillButton(l.startFocus, tone: Tone.soft, onTap: () => context.push('/focus?quest=${Uri.encodeComponent(v.id)}')),
                    const SizedBox(height: 9),
                  ],
                  Builder(
                    builder: (c) => PillButton(
                      v.done ? l.undo : (v.total > 1 && v.steps.isEmpty ? l.addOne : l.completeQuest),
                      tone: v.done ? Tone.plain : Tone.yellow,
                      onTap: () => toggleQuest(c, ref, v),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        LinkButton(l.editOrDelete, onTap: () => _more(context, ref, v)),
      ],
    );
  }

  Future<void> _more(BuildContext context, WidgetRef ref, QuestView v) async {
    final l = context.l, repo = ref.read(repoProvider);
    final pick = await choose(context, v.title, {
      'edit': l.edit,
      if (!v.done) 'move': l.move,
      if (v.repeats && !v.done) 'skip': l.skipOnce,
      'archive': l.archive,
      'delete': l.delete,
    }, null);
    if (pick == null || !context.mounted) return;
    switch (pick) {
      case 'edit':
        await editQuest(context, view: v);
      case 'move':
        await moveQuest(context, ref, v);
      case 'skip':
        await repo.skip(v);
        if (context.mounted) goBack(context);
      case 'archive':
        await repo.archive(v.quest.id, true);
        if (!context.mounted) return;
        toast(context, l.archivedToast, action: l.undo, onAction: () => repo.archive(v.quest.id, false));
        goBack(context);
      case 'delete':
        if (!await confirm(context, l.deleteQuestTitle, v.repeats ? l.deleteSeriesBody : l.deleteQuestBody, l.delete, danger: true)) return;
        await repo.deleteQuest(v.quest.id);
        if (context.mounted) goBack(context);
    }
  }
}

/// The non-drag way to reschedule.
Future<void> moveQuest(BuildContext context, WidgetRef ref, QuestView v) async {
  final l = context.l, today = ref.read(todayProvider), repo = ref.read(repoProvider);
  final pick = await choose(context, l.move, {'today': l.today, 'tomorrow': l.tomorrow, 'week': l.nextWeek, 'pick': l.pickDateTime}, null);
  if (pick == null || !context.mounted) return;
  var minute = v.minute;
  final day = switch (pick) {
    'today' => today,
    'tomorrow' => addDays(today, 1),
    'week' => addDays(today, 7),
    _ => await pickDay(context, v.day, today),
  };
  if (day == null || !context.mounted) return;
  if (pick == 'pick') minute = await pickMinute(context, v.minute) ?? v.minute;
  await repo.reschedule(v, day, minute);
  if (context.mounted) toast(context, l.movedTo(shortDay(context, day)));
}
