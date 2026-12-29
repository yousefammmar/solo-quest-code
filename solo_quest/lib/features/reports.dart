import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/dates.dart';
import '../data/db.dart';
import '../data/repo.dart';
import '../l10n/app_localizations.dart';
import '../l10n/names.dart';
import '../scenery/stage.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'calendar_items.dart';
import 'quests.dart' show moveQuest;

// --- daily summary ----------------------------------------------------------

class SummaryPage extends ConsumerWidget {
  const SummaryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, today = ref.watch(todayProvider), x = ref.watch(statsProvider), s = ref.watch(settingsProvider);
    final all = ref.watch(todayQuestsProvider), done = ref.watch(doneProvider).where((v) => v.row!.doneDay == today).toList();
    final planned = {for (final v in all) v.id, for (final v in done) v.id}.length, open = all.where((v) => !v.done).toList();
    // Everything whose plan was today but now sits on a later day.
    final moved = ref.watch(rangeProvider((addDays(today, 1), addDays(today, 60)))).where((v) => v.originalDay == today || (!v.repeats && v.quest.day == today)).toList();
    final good = planned > 0 && done.length * 2 >= planned;
    return QuestPage(
      title: l.dailySummary,
      subtitle: plainDay(context, today),
      children: [
        InkCard(
          color: t.soft,
          child: Row(
            children: [
              PoseImage(Companion.of(s.companion), done.isEmpty ? Pose.relaxing : Pose.eating, size: 138),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(good ? l.goodDay : l.quietDay, style: context.h(20)),
                    Text(planned == 0 ? l.nothingPlanned : l.finishedOf(done.length, planned), style: context.b(13.5, c: t.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        tiles([
          StatTile('+${x.xpByDay[today] ?? 0}', l.xpToday),
          StatTile('${litres(x.waterByDay[today] ?? 0)} ${l.litreUnit}', l.water),
          StatTile(l.shortMin(x.trainingByDay[today] ?? 0), l.exercise),
        ], gap: 8),
        const SizedBox(height: 8),
        tiles([StatTile(l.shortMin(x.focusByDay[today] ?? 0), l.focus), StatTile('${done.length}/$planned', l.navQuests), StatTile('${x.streak}', l.dayStreak)], gap: 8),
        if (done.isNotEmpty) ...[
          Section(l.finished),
          RowsCard([
            for (final v in done)
              InfoRow(
                icon: 'check',
                title: v.title,
                minHeight: 46,
                trailing: Text('+${v.xp}', style: context.b(13, w: 900, c: t.link)),
                onTap: () => context.push('/quests/view/${Uri.encodeComponent(v.id)}'),
              ),
          ]),
        ],
        if (open.isNotEmpty) ...[
          Section(l.stillOpen, trailing: Text(l.noPenalty, style: context.b(12.5, c: t.muted))),
          RowsCard([
            for (final v in open)
              InfoRow(
                icon: 'quest',
                title: v.title,
                trailing: LinkButton(l.move, size: 13, minSize: 44, onTap: () => moveQuest(context, ref, v)),
              ),
          ]),
        ],
        if (moved.isNotEmpty) ...[
          Section(l.movedLater),
          RowsCard([for (final v in moved) InfoRow(icon: 'calendar', title: v.title, sub: '${shortDay(context, v.day!)} · ${l.noPenalty}')]),
        ],
        const SizedBox(height: 12),
        PillButton(l.writeReflection, onTap: () => context.push('/reflection')),
        LinkButton(l.weeklyStats, onTap: () => context.go('/hero/weekly')),
      ],
    );
  }
}

// --- weekly statistics ------------------------------------------------------

/// Minutes per area over seven days, from real logs only.
Map<String, int> timeSpent(WidgetRef ref, String today) {
  final from = addDays(today, -6), x = ref.watch(statsProvider), now = ref.watch(minuteProvider).millisecondsSinceEpoch;
  var study = x.last7(x.focusByDay).fold(0, (a, b) => a + b), personal = 0;
  // A quest worked on in a focus session is already counted there.
  final focused = {for (final s in ref.rows(sessionsProvider)) if (s.kind == 'focus' && s.status == 'done') s.occurrenceId};
  for (final v in ref.watch(doneProvider)) {
    final d = v.row!.doneDay!;
    if (d.compareTo(from) < 0 || d.compareTo(today) > 0 || focused.contains(v.id)) continue;
    const {'intelligence', 'focus'}.contains(v.quest.skill) ? study += v.quest.duration : personal += v.quest.duration;
  }
  final events = ref.watch(calendarProvider((from, today))).where((i) => i.kind == ItemKind.event && i.minute != null && i.end! <= now).fold(0, (a, i) => a + i.length);
  return {'study': study, 'events': events, 'exercise': x.last7(x.trainingByDay).fold(0, (a, b) => a + b), 'personal': personal};
}

class WeeklyPage extends ConsumerWidget {
  const WeeklyPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, today = ref.watch(todayProvider), x = ref.watch(statsProvider), s = ref.watch(settingsProvider);
    final labels = [for (var i = 6; i >= 0; i--) weekdayShort(context, addDays(today, -i))], water = x.last7(x.waterByDay);
    final time = timeSpent(ref, today), sum = time.values.fold(0, (a, b) => a + b);
    return QuestPage(
      title: l.weeklyStats,
      subtitle: l.range(dayMonth(context, addDays(today, -6)), dayMonth(context, today)),
      trailing: PoseImage(Companion.of(s.companion), Pose.excited, size: 62),
      children: [
        tiles([
          StatTile('${x.last7(x.xpByDay).fold(0, (a, b) => a + b)}', 'XP'),
          StatTile('${x.last7(x.questsByDay).fold(0, (a, b) => a + b)}', l.navQuests),
          StatTile('${water.where((v) => s.waterGoal > 0 && v >= s.waterGoal).length}/7', l.waterDays),
        ], gap: 8),
        Section(l.xpByDay),
        WeekBars(values: x.last7(x.xpByDay), labels: labels, color: context.t.primary, height: 72, unit: 'XP'),
        Section(l.focusMinutes),
        WeekBars(values: x.last7(x.focusByDay), labels: labels, color: Tokens.teal, height: 72, unit: l.minutes),
        Section(l.whereTime),
        InkCard(
          padding: const EdgeInsets.fromLTRB(13, 7, 13, 7),
          child: sum == 0
              ? Text(l.noTimeYet, textAlign: TextAlign.center, style: context.b(13, c: context.t.muted))
              : Column(
                  children: [
                    for (final (k, name, c) in [
                      ('study', l.study, context.t.primary),
                      ('events', l.events, Tokens.blue),
                      ('exercise', l.exercise, Tokens.green),
                      ('personal', l.personal, Tokens.pink),
                    ])
                      MergeSemantics(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(flex: 4, child: Text(name, style: context.b(12.5, w: 900))),
                              Expanded(flex: 9, child: ProgressPill(time[k]! / sum, color: c)),
                              SizedBox(width: 44, child: Text('${(time[k]! * 100 / sum).round()}%', textAlign: TextAlign.end, style: context.b(12.5, w: 900))),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// --- journal ----------------------------------------------------------------

const moods = {'great': Pose.happy, 'okay': Pose.thinking, 'tired': Pose.sleeping, 'rough': Pose.encouraging};
String moodName(AppLocalizations l, String m) => switch (m) {
  'great' => l.moodGreat,
  'okay' => l.moodOkay,
  'tired' => l.moodTired,
  'rough' => l.moodRough,
  _ => '',
};

class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key, this.day});
  final String? day;
  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  late final String _day = widget.day ?? ref.read(todayProvider);
  final _note = TextEditingController();
  String _mood = '';
  bool _loaded = false, _dirty = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref.read(repoProvider).saveJournal(_day, JournalCompanion(mood: Value(_mood), note: Value(_note.text.trim())));
    if (!mounted) return;
    setState(() => _dirty = false);
    FocusScope.of(context).unfocus();
    toast(context, context.l.entrySaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, c = Companion.of(ref.watch(settingsProvider.select((s) => s.companion))), entries = ref.watch(journalProvider);
    final mine = entries.value?.where((e) => e.day == _day).firstOrNull, today = _day == ref.watch(todayProvider);
    if (!_loaded && entries.hasValue) {
      _loaded = true;
      _mood = mine?.mood ?? '';
      _note.text = mine?.note ?? '';
    }
    final earlier = (entries.value ?? const []).where((e) => e.day.compareTo(_day) < 0).take(30).toList();
    const line = 28.0;
    final scaler = MediaQuery.textScalerOf(context);
    final style = context.b(14.5, w: 700).copyWith(height: line / 14.5);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (did, _) async {
        if (did) return;
        await _save();
        if (context.mounted) goBack(context);
      },
      child: QuestPage(
        title: l.journal,
        subtitle: today ? l.privateToYou : plainDay(context, _day),
        trailing: PoseImage(c, Pose.reading, size: 70),
        children: [
          Padding(padding: const EdgeInsetsDirectional.only(start: 4, bottom: 4), child: Text(l.howWasToday, style: context.b(12.5, w: 900))),
          tiles([
            for (final m in moods.entries)
              InkCard(
                radius: 18,
                padding: const EdgeInsets.fromLTRB(2, 5, 2, 6),
                color: _mood == m.key ? t.soft : null,
                selected: _mood == m.key,
                onTap: () => setState(() {
                  _mood = _mood == m.key ? '' : m.key;
                  _dirty = true;
                }),
                child: Column(children: [PoseImage(c, m.value, size: 62), Text(moodName(l, m.key), style: context.b(11.5, w: 900))]),
              ),
          ], gap: 7),
          const SizedBox(height: 11),
          InkCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(today ? l.today : weekdayName(context, _day), style: context.h(15, w: 500)),
                CustomPaint(
                  painter: _Lines(t.divider, scaler.scale(line)),
                  child: TextField(
                    controller: _note,
                    minLines: 7,
                    maxLines: null,
                    maxLength: 10000,
                    style: style,
                    strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
                    onChanged: (_) => _dirty ? null : setState(() => _dirty = true),
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(border: InputBorder.none, isCollapsed: true, counterText: '', hintText: l.writeHere, hintStyle: style.copyWith(color: t.muted)),
                  ),
                ),
              ],
            ),
          ),
          if (earlier.isNotEmpty) ...[
            Section(l.earlierEntries),
            RowsCard([
              for (final e in earlier)
                InfoRow(
                  icon: 'book',
                  title: daysBetween(e.day, _day) < 7 ? weekdayName(context, e.day) : shortDay(context, e.day),
                  sub: [if (e.mood.isNotEmpty) moodName(l, e.mood), if (e.note.isNotEmpty) e.note.split('\n').first else if (e.wentWell.isNotEmpty) e.wentWell].join(' · '),
                  onTap: () => context.push('/journal?day=${e.day}'),
                  trailing: const SizedBox.shrink(),
                ),
            ]),
          ],
          const SizedBox(height: 11),
          PillButton(l.saveEntry, onTap: _dirty ? _save : null),
          if (today) LinkButton(l.endOfDay, onTap: () => context.push('/reflection')),
        ],
      ),
    );
  }
}

class _Lines extends CustomPainter {
  const _Lines(this.c, this.step);
  final Color c;
  final double step;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = c
      ..strokeWidth = 1.2;
    for (var y = step; y <= s.height + 1; y += step) {
      canvas.drawLine(Offset(0, y - 1), Offset(s.width, y - 1), p);
    }
  }

  @override
  bool shouldRepaint(_Lines o) => o.c != c || o.step != step;
}

// --- end of day -------------------------------------------------------------

class ReflectionPage extends ConsumerStatefulWidget {
  const ReflectionPage({super.key});
  @override
  ConsumerState<ReflectionPage> createState() => _ReflectionPageState();
}

class _ReflectionPageState extends ConsumerState<ReflectionPage> {
  // Written shortly after midnight, it still belongs to the evening before.
  late final String _day = () {
    final n = ref.read(localNowProvider), today = ref.read(todayProvider);
    return n.hour < 4 ? addDays(today, -1) : today;
  }();
  final _well = TextEditingController(), _better = TextEditingController(), _next = TextEditingController();
  bool _loaded = false, _makeQuest = true, _busy = false;

  @override
  void dispose() {
    _well.dispose();
    _better.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final repo = ref.read(repoProvider), text = _next.text.trim(), l = context.l;
    await repo.saveJournal(_day, JournalCompanion(wentWell: Value(_well.text.trim()), improve: Value(_better.text.trim()), tomorrow: Value(text)));
    // One quest per evening: saving again edits it instead of adding another.
    if (_makeQuest && text.isNotEmpty) {
      final id = 'reflection-$_day', old = await repo.view('$id@once');
      if (old == null || (!old.done && old.title != text)) {
        await repo.saveQuest(QuestDraft(id: id, title: text, day: old?.day ?? addDays(_day, 1), minute: old?.minute, priority: 2));
      }
      if (mounted) toast(context, l.tomorrowReady);
    }
    if (mounted) goBack(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, s = ref.watch(settingsProvider), entries = ref.watch(journalProvider);
    if (!_loaded && entries.hasValue) {
      _loaded = true;
      final e = entries.value!.where((e) => e.day == _day).firstOrNull;
      _well.text = e?.wentWell ?? '';
      _better.text = e?.improve ?? '';
      _next.text = e?.tomorrow ?? '';
    }
    final h = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    SizedBox(
                      height: h < 700 ? 230 : 300,
                      child: SceneStage(
                        scene: 'night',
                        mode: s.motion,
                        child: Stack(
                          children: [
                            Align(
                              alignment: const Alignment(0, .92),
                              child: CompanionView(companion: Companion.of(s.companion), pose: Pose.relaxing, size: h < 700 ? 160 : 224),
                            ),
                            Positioned(
                              top: MediaQuery.paddingOf(context).top + 2 < 36 ? 36 : MediaQuery.paddingOf(context).top + 2,
                              left: 60,
                              right: 60,
                              child: Semantics(header: true, child: Text(l.endOfTheDay, textAlign: TextAlign.center, style: context.h(23, w: 600, c: Colors.white))),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 9, 16, 12),
                      child: Column(
                        children: [
                          Field(label: l.wentWell, controller: _well, maxLength: 500),
                          Field(label: l.toImprove, controller: _better, maxLength: 500),
                          Field(label: l.topTomorrow, controller: _next),
                          Row(
                            children: [
                              Expanded(child: Text(l.makeQuest, style: context.b(13.5, w: 800))),
                              InkSwitch(_makeQuest, label: l.makeQuest, onChanged: (v) => setState(() => _makeQuest = v)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(children: [PillButton(l.goodNight, onTap: _save, busy: _busy), LinkButton(l.skipTonight, onTap: () => goBack(context))]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
