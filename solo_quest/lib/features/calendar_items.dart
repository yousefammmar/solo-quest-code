import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app/providers.dart';
import '../core/dates.dart';
import '../domain/prayer.dart';
import '../domain/quests.dart';
import '../ui/theme.dart';

enum ItemKind { prayer, event, quest, workout }

/// One line on the calendar, whatever its source.
class CalendarItem {
  const CalendarItem(this.kind, this.day, this.minute, this.title, this.color, {this.end, this.length = 30, this.quest, this.source, this.recurring = false, this.done = false});
  final ItemKind kind;
  final String day, title;
  final int? minute, end;
  final int length;
  final Color color;
  final QuestView? quest;

  /// Calendar name for events; prayer key for prayers.
  final String? source;
  final bool recurring, done;
}

Color questColor(QuestView v) => switch (v.quest.skill) {
  'intelligence' || 'focus' => Tokens.skill['focus']!,
  'strength' || 'vitality' => Tokens.green,
  _ => Tokens.pink,
};

Color hexColor(String s) => Color(int.tryParse('FF${s.replaceFirst('#', '')}', radix: 16) ?? 0xFF4A90E2);

/// Everything on the inclusive days [from]..[to], in time order.
final calendarProvider = Provider.family<List<CalendarItem>, (String, String)>((ref, r) {
  final (from, to) = r;
  final s = ref.watch(settingsProvider), zone = ref.watch(zoneProvider)();
  final out = <CalendarItem>[];
  if (s.calPrayer && s.prayer != null) {
    for (var d = from; d.compareTo(to) <= 0; d = addDays(d, 1)) {
      final t = prayerTimes(s.prayer!, d);
      for (final p in obligatory) {
        final x = tz.TZDateTime.from(t[p]!, zone);
        out.add(CalendarItem(ItemKind.prayer, dayKey(x), minuteOf(x), p, Tokens.prayer, source: p, length: 15, end: x.millisecondsSinceEpoch));
      }
    }
  }
  if (s.calRead) {
    final cals = {for (final c in ref.rows(gCalendarsProvider)) if (c.account == s.googleAccount && c.selected) c.id: c};
    for (final e in ref.rows(gEventsProvider)) {
      final c = cals[e.calendarId];
      if (c == null || e.account != s.googleAccount) continue;
      final color = hexColor(c.color);
      if (e.allDay) {
        for (var d = e.day.compareTo(from) < 0 ? from : e.day; d.compareTo(e.endDay) < 0 && d.compareTo(to) <= 0; d = addDays(d, 1)) {
          out.add(CalendarItem(ItemKind.event, d, null, e.title, color, source: c.name, recurring: e.recurring, end: at(addDays(d, 1), 0, zone).millisecondsSinceEpoch));
        }
        continue;
      }
      // Absolute instants are placed in the zone the phone is in now.
      final a = tz.TZDateTime.fromMillisecondsSinceEpoch(zone, e.start!), day = dayKey(a);
      if (day.compareTo(from) < 0 || day.compareTo(to) > 0) continue;
      out.add(
        CalendarItem(ItemKind.event, day, minuteOf(a), e.title, color, source: c.name, recurring: e.recurring, end: e.end, length: ((e.end! - e.start!) / 60000).round()),
      );
    }
  }
  for (final v in ref.watch(rangeProvider(r))) {
    out.add(CalendarItem(ItemKind.quest, v.day!, v.minute, v.title, questColor(v), quest: v, length: v.quest.duration, done: v.done, recurring: v.repeats));
  }
  for (final w in ref.rows(workoutsProvider)) {
    for (var d = from; d.compareTo(to) <= 0; d = addDays(d, 1)) {
      if (w.weekdays == 0 ? w.day == d : w.weekdays & (1 << (weekday(d) - 1)) != 0) {
        out.add(CalendarItem(ItemKind.workout, d, w.minute, w.title, Tokens.green, length: w.duration, recurring: w.weekdays != 0));
      }
    }
  }
  return out..sort((a, b) {
    final c = a.day.compareTo(b.day);
    return c != 0 ? c : (a.minute ?? -1).compareTo(b.minute ?? -1);
  });
});
