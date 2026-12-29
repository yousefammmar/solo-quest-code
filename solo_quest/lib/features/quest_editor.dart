import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform.dart';
import '../app/coordinator.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/dates.dart';
import '../data/repo.dart';
import '../domain/progress.dart';
import '../domain/quests.dart';
import '../domain/recurrence.dart';
import '../l10n/names.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';

Future<void> editQuest(BuildContext context, {QuestView? view, String? day, String? title, String kind = 'daily'}) => openSheet<void>(
  context,
  (_) => QuestEditor(view: view, day: day, title: title, kind: kind),
  peek: Consumer(
    builder: (_, ref, _) => ExcludeSemantics(
      child: ClipRect(
        child: Align(alignment: Alignment.topCenter, heightFactor: .8, child: PoseImage(Companion.of(ref.watch(settingsProvider.select((s) => s.companion))), Pose.peeking, size: 70)),
      ),
    ),
  ),
);

Future<String?> pickDay(BuildContext context, String? initial, String today) async {
  final d = dayDate(initial ?? today);
  final r = await showDatePicker(context: context, initialDate: DateTime(d.year, d.month, d.day), firstDate: DateTime(2020), lastDate: DateTime(d.year + 5, 12, 31));
  return r == null ? null : dayKey(r);
}

class QuestEditor extends ConsumerStatefulWidget {
  const QuestEditor({super.key, this.view, this.day, this.title, this.kind = 'daily'});
  final QuestView? view;
  final String? day, title;
  final String kind;
  @override
  ConsumerState<QuestEditor> createState() => _QuestEditorState();
}

class _QuestEditorState extends ConsumerState<QuestEditor> {
  late final d = widget.view == null ? QuestDraft(day: widget.day, title: widget.title ?? '', kind: widget.kind, skill: _first) : QuestDraft.from(widget.view!);
  late final _title = TextEditingController(text: d.title), _desc = TextEditingController(text: d.description);
  late final _steps = [for (final s in d.steps) (s.$1, TextEditingController(text: s.$2))];
  bool _tried = false, _busy = false;

  String get _first => switch (ref.read(settingsProvider).grow) {
    'fitness' => 'strength',
    'focus' => 'focus',
    'health' => 'vitality',
    _ => 'intelligence',
  };

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    for (final s in _steps) {
      s.$2.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (_title.text.trim().isEmpty || _busy) return;
    final l = context.l, v = widget.view;
    var scope = EditScope.future;
    if (v != null && v.repeats) {
      final pick = await choose(context, l.editWhich, {EditScope.one: l.onlyThisDay, EditScope.future: l.thisAndFuture}, null, note: l.editWhichNote);
      if (pick == null || !mounted) return;
      scope = pick;
    }
    setState(() => _busy = true);
    d
      ..title = _title.text
      ..description = _desc.text.trim()
      ..steps = [for (final s in _steps) (s.$1, s.$2.text)];
    try {
      await ref.read(repoProvider).saveQuest(d, editing: v, scope: scope);
      if (!mounted) return;
      Navigator.pop(context);
      if (fullApp && d.reminder != null && d.minute != null && ref.read(notifyAllowedProvider) == false) toast(context, l.savedNoReminder);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, l.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, today = ref.watch(todayProvider), s = ref.watch(settingsProvider);
    Widget label(String t) => Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4, top: 2),
      child: Text(t, style: context.b(12.5, w: 800)),
    );
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(17, 2, 17, 20),
      children: [
        Semantics(header: true, child: Text(widget.view == null ? l.newQuest : l.editQuest, style: context.h(19, w: 600))),
        const SizedBox(height: 4),
        Field(
          label: l.taskName,
          hint: l.taskNameHint,
          controller: _title,
          fieldKey: const Key('quest-title'),
          onChanged: (_) => _tried ? setState(() {}) : null,
          error: _tried && _title.text.trim().isEmpty ? l.needName : null,
        ),
        Field(label: l.description, hint: l.optional, controller: _desc, maxLength: 1000),
        tiles([
          Field(
            label: l.date,
            text: d.day == null ? null : shortDay(context, d.day!),
            hint: l.anytime,
            onTap: () async {
              final keep = await choose(context, l.date, {'pick': l.pickDate, 'today': l.today, 'tomorrow': l.tomorrow, 'none': l.anytime}, null);
              if (keep == null || !context.mounted) return;
              final day = switch (keep) {
                'today' => today,
                'tomorrow' => addDays(today, 1),
                'none' => null,
                _ => await pickDay(context, d.day, today) ?? d.day,
              };
              setState(() {
                d.day = day;
                if (day == null) {
                  d
                    ..minute = null
                    ..recurrence = null;
                }
              });
            },
          ),
          Field(
            label: l.time,
            text: d.minute == null ? null : hhmm(d.minute!),
            hint: l.noTime,
            onTap: () async {
              if (d.minute != null) {
                final k = await choose(context, l.time, {'pick': l.pickTime, 'none': l.noTime}, null);
                if (k == null || !context.mounted) return;
                if (k == 'none') return setState(() => d.minute = null);
              }
              final m = await pickMinute(context, d.minute);
              if (m != null) {
                setState(() {
                  d.minute = m;
                  d.day ??= today;
                });
              }
            },
          ),
        ], gap: 10),
        label(l.priority),
        Pills(items: {0: l.low, 1: l.medium, 2: l.high}, value: d.priority, onChanged: (v) => setState(() => d.priority = v)),
        const SizedBox(height: 6),
        label(l.difficulty),
        Pills(items: {for (final k in questXp.keys) k: difficultyName(l, k)}, value: d.difficulty, fontSize: 12.5, onChanged: (v) => setState(() => d.difficulty = v)),
        const SizedBox(height: 9),
        tiles([
          Field(
            label: l.repeat,
            text: recurrenceText(context, l, d.recurrence),
            onTap: () async {
              final r = await _pickRepeat(context, d.recurrence, d.day ?? today);
              if (r == null) return;
              setState(() {
                d.recurrence = r.$1;
                if (r.$1 != null) d.day ??= today;
              });
            },
          ),
          if (fullApp)
            Field(
              label: l.reminder,
              text: reminderText(l, d.reminder),
              onTap: () async {
                const none = -1;
                final r = await choose(
                  context,
                  l.reminder,
                  {
                    for (final m in [none, 0, 5, 10, 15, 30, 60, 120, 1440]) m: reminderText(l, m == none ? null : m),
                  },
                  d.reminder ?? none,
                  note: d.minute == null ? l.reminderNeedsTime : null,
                );
                if (r != null) setState(() => d.reminder = r == none ? null : r);
              },
            ),
        ], gap: 10),
        Field(
          label: l.skill,
          text: '${skillName(l, d.skill)} · +${questXp[d.difficulty]} XP',
          onTap: () async {
            final r = await choose(context, l.skill, {for (final k in skills) k: skillName(l, k)}, d.skill);
            if (r != null) setState(() => d.skill = r);
          },
        ),
        tiles([
          Field(
            label: l.type,
            text: switch (d.kind) {
              'weekly' => l.weeklyChallenge,
              'boss' => l.bossQuest,
              _ => l.dailyQuest,
            },
            onTap: () async {
              final r = await choose(context, l.type, {'daily': l.dailyQuest, 'weekly': l.weeklyChallenge, 'boss': l.bossQuest}, d.kind);
              if (r != null) setState(() => d.kind = r);
            },
          ),
          Field(
            label: l.duration,
            text: l.spanMin(d.duration),
            onTap: () async {
              final r = await askNumber(context, l.duration, d.duration, max: 1440, unit: l.minutes);
              if (r != null) setState(() => d.duration = r);
            },
          ),
        ], gap: 10),
        tiles([
          Field(
            label: l.deadline,
            text: d.deadline == null ? null : shortDay(context, d.deadline!),
            hint: l.none,
            onTap: () async {
              if (d.deadline != null) return setState(() => d.deadline = null);
              final r = await pickDay(context, d.day, today);
              if (r != null) setState(() => d.deadline = r);
            },
          ),
          Field(
            label: l.timesNeeded,
            text: '${d.target}',
            onTap: () async {
              final r = await askNumber(context, l.timesNeeded, d.target, max: 99);
              if (r != null) setState(() => d.target = r);
            },
          ),
        ], gap: 10),
        if (fullApp)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.addToCalendar, style: context.b(13.5, w: 800)),
                    if (!s.calExport) Text(l.exportOffHint, style: context.b(12, c: context.t.muted)),
                  ],
                ),
              ),
              InkSwitch(d.export, label: l.addToCalendar, onChanged: (v) => setState(() => d.export = v)),
            ],
          ),
        Row(
          children: [
            Expanded(child: Text(l.subtasks, style: context.b(13.5, w: 800))),
            LinkButton(l.addStep, size: 13, onTap: () => setState(() => _steps.add((null, TextEditingController())))),
          ],
        ),
        for (final (i, st) in _steps.indexed)
          Row(
            key: ObjectKey(st.$2),
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Field(label: l.stepN(i + 1), controller: st.$2),
              ),
              Pressable(
                onTap: () => setState(() => _steps.removeAt(i)),
                label: l.removeStep(i + 1),
                child: const SizedBox(width: 44, height: 58, child: Center(child: InkIcon('close', size: 18))),
              ),
            ],
          ),
        const SizedBox(height: 4),
        PillButton(l.saveQuest, onTap: _save, busy: _busy, height: 48),
      ],
    );
  }
}

/// Resolves to a record so "never" and "dismissed" stay distinct.
Future<(Recurrence?,)?> _pickRepeat(BuildContext context, Recurrence? now, String start) async {
  final l = context.l;
  final kind = await choose(context, l.repeat, {
    'never': l.never,
    'daily': l.everyDay,
    'weekdays': l.weekdays,
    'weekly': l.everyWeek,
    'days': l.chosenDays,
    'monthly': l.everyMonth,
    'gap': l.everyFewDays,
  }, null);
  if (kind == null || !context.mounted) return null;
  switch (kind) {
    case 'never':
      return (null,);
    case 'daily':
      return (const Recurrence(Freq.daily),);
    case 'weekdays':
      return (const Recurrence(Freq.weekly, weekdays: 0x1f),);
    case 'weekly':
      return (const Recurrence(Freq.weekly),);
    case 'monthly':
      return (const Recurrence(Freq.monthly),);
    case 'gap':
      final n = await askNumber(context, l.everyFewDays, 2, min: 2, max: 365, unit: l.days);
      return n == null ? null : (Recurrence(Freq.daily, interval: n),);
  }
  if (!context.mounted) return null;
  final mask = await pickWeekdays(context, now?.weekdays ?? 1 << (weekday(start) - 1));
  return mask == null ? null : (Recurrence(Freq.weekly, weekdays: mask),);
}

/// Bit 0 = Monday.
Future<int?> pickWeekdays(BuildContext context, int initial) {
  var mask = initial;
  return openSheet<int>(
    context,
    (_) => StatefulBuilder(
      builder: (c, set) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Text(c.l.chosenDays, style: c.h(20)),
          const SizedBox(height: 10),
          RowsCard([
            for (var i = 0; i < 7; i++)
              InfoRow(
                title: weekdayName(c, addDays('2024-01-01', i)),
                minHeight: 48,
                trailing: CheckDot(mask & (1 << i) != 0, size: 26, label: weekdayName(c, addDays('2024-01-01', i)), onTap: () => set(() => mask ^= 1 << i)),
              ),
          ]),
          const SizedBox(height: 14),
          PillButton(c.l.save, onTap: mask == 0 ? null : () => Navigator.pop(c, mask)),
        ],
      ),
    ),
  );
}
