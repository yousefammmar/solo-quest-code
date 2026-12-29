import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/platform.dart';
import '../app/coordinator.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../core/dates.dart';
import '../domain/prayer.dart';
import '../domain/quests.dart';
import '../l10n/names.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'calendar_items.dart';
import 'quest_editor.dart';

String itemTitle(BuildContext c, CalendarItem i) => i.kind == ItemKind.prayer ? prayerName(c.l, i.title) : i.title;

String itemSub(BuildContext c, CalendarItem i) => switch (i.kind) {
  ItemKind.prayer => c.l.prayer,
  ItemKind.event => i.recurring ? '${i.source} · ${c.l.repeatsShort}' : i.source ?? c.l.navCalendar,
  ItemKind.workout => c.l.exercise,
  ItemKind.quest => i.done
      ? c.l.done
      : i.quest!.quest.deadline != null
      ? c.l.deadlineOn(weekdayName(c, i.quest!.quest.deadline!))
      : skillName(c.l, i.quest!.quest.skill),
};

/// "Synced 2 minutes ago", or why not. Never claims a sync that did not happen.
String syncText(BuildContext context, WidgetRef ref) {
  final l = context.l, s = ref.watch(settingsProvider), sync = ref.watch(syncProvider), now = ref.watch(minuteProvider);
  if (s.googleAccount == null) return l.onThisPhone;
  if (sync.busy) return l.syncing;
  if (s.lastSync == null) return s.lastSyncError == null ? l.notSyncedYet : l.syncFailed;
  final ago = now.difference(DateTime.fromMillisecondsSinceEpoch(s.lastSync!)).inMinutes;
  final text = ago < 1 ? l.syncedNow : ago < 60 ? l.syncedAgo(ago) : l.syncedAt(_stamp(context, ref, s.lastSync!));
  return s.lastSyncError == null ? text : '${l.offline} · $text';
}

String _stamp(BuildContext context, WidgetRef ref, int ms) {
  final zone = ref.read(zoneProvider)(), i = DateTime.fromMillisecondsSinceEpoch(ms), d = localDay(i, zone);
  final t = hhmm(minuteOf(at(d, 0, zone).add(i.difference(at(d, 0, zone)))));
  return d == ref.read(todayProvider) ? t : '${shortDay(context, d)}, $t';
}

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key, this.day, this.view});
  final String? day, view;
  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late String _view = widget.view ?? 'day';
  late String _day = widget.day ?? ref.read(todayProvider);

  @override
  void didUpdateWidget(CalendarPage old) {
    super.didUpdateWidget(old);
    if (widget.day != null && widget.day != old.day) {
      _day = widget.day!;
      _view = 'day';
    }
  }

  void _step(int n) => setState(() {
    if (_view == 'month') {
      final d = dayDate(_day);
      _day = dayKey(DateTime.utc(d.year, d.month + n));
    } else {
      _day = addDays(_day, _view == 'week' ? 7 * n : n);
    }
  });

  void _open(String d) => setState(() {
    _day = d;
    _view = 'day';
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l, today = ref.watch(todayProvider), s = ref.watch(settingsProvider);
    final ws = weekStart(_day), thisWeek = ws == weekStart(today);
    final (title, sub, pose) = switch (_view) {
      'week' => (thisWeek ? l.thisWeek : l.week, l.range(dayMonth(context, ws), dayMonth(context, addDays(ws, 6))), Pose.running),
      'month' => (monthYear(context, _day), hijriMonthYear(addDays(monthStart(_day), 14), s.hijriAdjust, context.arabic), Pose.studying),
      _ => (plainDay(context, _day), syncText(context, ref), Pose.holdingChecklist),
    };
    final google = s.googleAccount != null;
    return GestureDetector(
      // A flick moves one day, week or month; the arrows do the same.
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 350) _step((v < 0) == (Directionality.of(context) == TextDirection.ltr) ? 1 : -1);
      },
      child: QuestPage(
        title: title,
        subtitle: sub,
        onBack: () => context.go('/home'),
        trailing: PoseImage(Companion.of(s.companion), pose, size: 66),
        onRefresh: google ? () => ref.read(syncProvider.notifier).refresh() : null,
        children: [
          Pills(items: {'day': l.day, 'week': l.week, 'month': l.month}, value: _view, onChanged: (v) => setState(() => _view = v)),
          Row(
            children: [
              _Arrow('back', l.previous, () => _step(-1)),
              Expanded(
                child: LinkButton(_day == today ? l.today : l.backToToday, size: 13, onTap: () => setState(() => _day = today)),
              ),
              _Arrow('next', l.next, () => _step(1)),
            ],
          ),
          ...switch (_view) {
            'week' => [_WeekView(ws, onOpen: _open)],
            'month' => [_MonthView(_day, onOpen: _open)],
            _ => [_DayView(_day)],
          },
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LinkButton(l.addQuest, onTap: () => editQuest(context, day: _day)),
              if (fullApp) ...[
                const SizedBox(width: 24),
                LinkButton(google ? l.googleCalendar : l.connectGoogle, onTap: () => context.push('/google')),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow(this.icon, this.label, this.onTap);
  final String icon, label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) =>
      Pressable(onTap: onTap, label: label, minSize: 48, child: Center(widthFactor: 2.6, child: InkIcon(icon, size: 18, width: 2.8, color: context.t.link)));
}

/// Items that share any time become one cluster and sit side by side.
List<List<CalendarItem>> clusters(List<CalendarItem> items) {
  final out = <List<CalendarItem>>[];
  var end = -1;
  for (final i in items) {
    final m = i.minute!;
    if (out.isNotEmpty && m < end) {
      out.last.add(i);
    } else {
      out.add([i]);
      end = -1;
    }
    // A prayer marker is a moment; it never hides what follows.
    final e = m + (i.kind == ItemKind.prayer ? 1 : i.length);
    if (e > end) end = e;
  }
  return out;
}

class _DayView extends ConsumerStatefulWidget {
  const _DayView(this.day);
  final String day;
  @override
  ConsumerState<_DayView> createState() => _DayViewState();
}

class _DayViewState extends ConsumerState<_DayView> {
  bool _dragging = false;

  Future<void> _drop(QuestView v, int minute) async {
    await ref.read(repoProvider).reschedule(v, widget.day, minute);
    buzz(ref);
    if (mounted) toast(context, context.l.movedTo(hhmm(minute)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, day = widget.day;
    final items = ref.watch(calendarProvider((day, day)));
    final allDay = items.where((i) => i.minute == null).toList(), timed = clusters(items.where((i) => i.minute != null).toList());
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: InkCard(child: Text(l.freeDay, textAlign: TextAlign.center, style: context.b(14, c: context.t.muted))),
      );
    }
    final movable = items.any((i) => i.quest != null && !i.done);
    // The hint sits in the widest gap of the working day.
    var hint = timed.length;
    if (movable) {
      var best = 0;
      for (var i = 0; i < timed.length; i++) {
        final end = _endOf(timed[i]), next = i + 1 < timed.length ? timed[i + 1].first.minute! : 22 * 60;
        if (end >= 9 * 60 && next - end > best) {
          best = next - end;
          hint = i;
        }
      }
    }
    Widget slot(int minute, bool visible) => DragTarget<QuestView>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => _drop(d.data, minute),
      builder: (_, over, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: visible || _dragging ? 40 : 0,
        margin: EdgeInsetsDirectional.only(start: 48, bottom: visible || _dragging ? 6 : 0),
        child: visible || _dragging
            ? CustomPaint(
                painter: _Dashed(context.t.ink, over.isEmpty ? null : context.t.soft),
                child: Center(
                  child: FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(_dragging ? hhmm(minute) : l.dragHint, style: context.b(12.5, w: 800)),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in allDay) Padding(padding: const EdgeInsets.only(bottom: 6), child: _Line(l.allDay, [_card(i)])),
        if (_dragging) slot(6 * 60, false),
        for (final (n, c) in timed.indexed) ...[
          Padding(padding: const EdgeInsets.only(bottom: 6), child: _Line(hhmm(c.first.minute!), [for (final i in c) _card(i, own: c.length > 1)])),
          if (movable) slot(_endOf(c), n == hint),
        ],
      ],
    );
  }

  int _endOf(List<CalendarItem> c) {
    final e = c.map((i) => i.minute! + (i.kind == ItemKind.prayer ? 15 : i.length)).reduce((a, b) => a > b ? a : b);
    return ((e + 14) ~/ 15 * 15).clamp(0, 23 * 60 + 45);
  }

  Widget _card(CalendarItem i, {bool own = false}) {
    final card = _ItemCard(i, showTime: own);
    if (i.quest == null || i.done) return card;
    return LongPressDraggable<QuestView>(
      data: i.quest!,
      onDragStarted: () {
        buzz(ref);
        setState(() => _dragging = true);
      },
      onDragEnd: (_) => mounted ? setState(() => _dragging = false) : null,
      feedback: Material(color: Colors.transparent, child: SizedBox(width: 260, child: Opacity(opacity: .92, child: _ItemCard(i)))),
      childWhenDragging: Opacity(opacity: .35, child: card),
      child: card,
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.time, this.cards);
  final String time;
  final List<Widget> cards;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 48,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(top: 8, end: 4),
          child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(time, style: context.b(12.5, w: 800))),
        ),
      ),
      Expanded(
        child: cards.length == 2
            ? tiles(cards, gap: 6)
            : Column(children: [for (final (i, c) in cards.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 5), child: c)]),
      ),
    ],
  );
}

class _ItemCard extends StatelessWidget {
  const _ItemCard(this.i, {this.showTime = false});
  final CalendarItem i;
  final bool showTime;
  @override
  Widget build(BuildContext context) => InkCard(
    radius: 15,
    padding: const EdgeInsetsDirectional.fromSTEB(9, 5, 8, 5),
    onTap: switch (i.kind) {
      ItemKind.quest => () => context.push('/quests/view/${Uri.encodeComponent(i.quest!.id)}'),
      ItemKind.prayer => () => context.go('/prayer'),
      ItemKind.workout => () => context.push('/training'),
      // Events from other calendars are read-only here.
      ItemKind.event => () => toast(context, context.l.eventReadOnly(i.source ?? '')),
    },
    child: Row(
      children: [
        Container(width: 6, height: 30, decoration: BoxDecoration(color: i.color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                itemTitle(context, i),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.b(13.5, w: 800, height: 1.2).copyWith(decoration: i.done ? TextDecoration.lineThrough : null),
              ),
              Text('${showTime && i.minute != null ? '${hhmm(i.minute!)} · ' : ''}${itemSub(context, i)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.b(11.5, c: context.t.muted)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Dashed extends CustomPainter {
  const _Dashed(this.color, this.fill);
  final Color color;
  final Color? fill;
  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius((Offset.zero & s).deflate(1), const Radius.circular(14));
    if (fill != null) c.drawRRect(r, Paint()..color = fill!);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    for (final m in (Path()..addRRect(r)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        c.drawPath(m.extractPath(d, d + 5.5), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed o) => o.color != color || o.fill != fill;
}

class _WeekView extends ConsumerWidget {
  const _WeekView(this.start, {required this.onOpen});
  final String start;
  final ValueChanged<String> onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, today = ref.watch(todayProvider);
    final items = ref.watch(calendarProvider((start, addDays(start, 6)))).where((i) => i.kind != ItemKind.prayer).toList();
    return Column(
      children: [
        for (var i = 0; i < 7; i++)
          () {
            final d = addDays(start, i), own = items.where((x) => x.day == d).toList();
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkCard(
                color: d == today ? t.soft : null,
                padding: const EdgeInsetsDirectional.fromSTEB(13, 7, 10, 7),
                onTap: () => onOpen(d),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 36),
                  child: Row(
                    children: [
                      SizedBox(width: 68, child: Text('${weekdayShort(context, d)} ${dayDate(d).day}', style: context.h(14.5, w: 500))),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (own.isNotEmpty)
                              Row(
                                children: [
                                  for (final x in own.take(5))
                                    Flexible(
                                      child: Container(
                                        height: 12,
                                        constraints: const BoxConstraints(maxWidth: 46),
                                        margin: const EdgeInsetsDirectional.only(end: 4),
                                        decoration: BoxDecoration(color: x.color, borderRadius: BorderRadius.circular(5), border: Border.all(color: t.outline, width: 1.4)),
                                      ),
                                    ),
                                  if (own.length > 5) Text('+${own.length - 5}', style: context.b(11, w: 800)),
                                ],
                              ),
                            const SizedBox(height: 2),
                            Text(
                              own.isEmpty ? l.nothingPlanned : own.map((x) => x.title).join(', '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.b(12.5, c: own.isEmpty ? t.muted : t.ink),
                            ),
                          ],
                        ),
                      ),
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

class _MonthView extends ConsumerWidget {
  const _MonthView(this.day, {required this.onOpen});
  final String day;
  final ValueChanged<String> onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, today = ref.watch(todayProvider), s = ref.watch(settingsProvider);
    final first = monthStart(day), start = weekStart(first), last = dayDate(first);
    final end = dayKey(DateTime.utc(last.year, last.month + 1, 0)), weeks = daysBetween(start, end) ~/ 7 + 1;
    final items = ref.watch(calendarProvider((start, addDays(start, weeks * 7 - 1)))).where((i) => i.kind != ItemKind.prayer).toList();
    final marks = <String, List<Color>>{};
    for (final i in items) {
      final m = marks[i.day] ??= [];
      if (!m.contains(i.color) && m.length < 3) m.add(i.color);
    }
    final from = first.compareTo(today) > 0 ? first : today;
    final upcoming = ref
        .watch(calendarProvider((from, addDays(from, 30))))
        .where((i) => i.kind != ItemKind.prayer && !i.done && !i.recurring && (i.day.compareTo(today) > 0 || i.kind == ItemKind.quest))
        .take(4)
        .toList();
    final cals = ref.rows(gCalendarsProvider).where((c) => c.account == s.googleAccount && c.selected && !c.owned).take(4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkCard(
          padding: const EdgeInsets.fromLTRB(7, 8, 7, 8),
          child: Column(
            children: [
              Row(
                children: [
                  for (var i = 0; i < 7; i++) Expanded(child: Center(child: FittedBox(child: Text(weekdayLetter(context, addDays(start, i)), style: context.b(11.5, w: 800))))),
                ],
              ),
              for (var w = 0; w < weeks; w++)
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      () {
                        final d = addDays(start, w * 7 + i), here = d.startsWith(day.substring(0, 7)), m = marks[d] ?? const <Color>[];
                        return Expanded(
                          child: Pressable(
                            onTap: () => onOpen(d),
                            label: '${plainDay(context, d)}, ${l.nItems(items.where((x) => x.day == d).length)}',
                            selected: d == today,
                            child: Container(
                              height: 48,
                              margin: const EdgeInsets.all(1),
                              decoration: d == today
                                  ? BoxDecoration(color: t.soft, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.outline, width: kOutline))
                                  : null,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  MediaQuery.withClampedTextScaling(
                                    maxScaleFactor: 1.4,
                                    child: Text('${dayDate(d).day}', style: context.b(13, w: 800, c: here ? t.ink : t.muted.withValues(alpha: .65))),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (final c in m)
                                        Container(
                                          width: m.length == 1 ? 14 : 8,
                                          height: 5,
                                          margin: const EdgeInsets.symmetric(horizontal: .8),
                                          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
                                        ),
                                      if (m.isEmpty) const SizedBox(height: 5),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }(),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 10,
          runSpacing: 5,
          children: [
            for (final (c, n) in [
              for (final x in cals) (hexColor(x.color), x.name),
              (Tokens.skill['focus']!, l.study),
              (Tokens.green, l.exercise),
              (Tokens.prayer, l.prayer),
              (Tokens.pink, l.personal),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text(n, style: context.b(12, w: 800)),
                ],
              ),
          ],
        ),
        Section(l.upcoming),
        if (upcoming.isEmpty) Text(l.nothingPlanned, style: context.b(13, c: t.muted)),
        for (final i in upcoming)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _Line(i.day.startsWith(day.substring(0, 7)) ? '${dayDate(i.day).day}' : shortDay(context, i.day).split(' ').skip(1).join(' '), [
              InkCard(
                radius: 15,
                padding: const EdgeInsetsDirectional.fromSTEB(9, 5, 8, 5),
                onTap: () => onOpen(i.day),
                child: Row(
                  children: [
                    Container(width: 6, height: 30, decoration: BoxDecoration(color: i.color, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(i.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.b(13.5, w: 800, height: 1.2)),
                          Text(weekdayName(context, i.day), style: context.b(11.5, c: t.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ),
      ],
    );
  }
}
