import '../core/dates.dart';

enum Freq { daily, weekly, monthly }

/// A wall-clock repeat rule. Stored as `freq;interval;weekdayMask;until`.
class Recurrence {
  const Recurrence(this.freq, {this.interval = 1, this.weekdays = 0, this.until});

  final Freq freq;
  final int interval;

  /// Bit 0 = Monday. Only used by [Freq.weekly]; zero means the start weekday.
  final int weekdays;

  /// Inclusive last day.
  final String? until;

  static Recurrence? parse(String s) {
    if (s.isEmpty) return null;
    final p = s.split(';');
    return Recurrence(
      Freq.values.byName(p[0]),
      interval: int.parse(p[1]),
      weekdays: int.parse(p[2]),
      until: p.length > 3 && p[3].isNotEmpty ? p[3] : null,
    );
  }

  String encode() => '${freq.name};$interval;$weekdays;${until ?? ''}';

  Recurrence endingOn(String day) =>
      Recurrence(freq, interval: interval, weekdays: weekdays, until: day);

  bool occursOn(String start, String day) {
    if (day.compareTo(start) < 0) return false;
    if (until != null && day.compareTo(until!) > 0) return false;
    switch (freq) {
      case Freq.daily:
        return daysBetween(start, day) % interval == 0;
      case Freq.weekly:
        final mask = weekdays == 0 ? 1 << (weekday(start) - 1) : weekdays;
        if (mask & (1 << (weekday(day) - 1)) == 0) return false;
        return daysBetween(weekStart(start), weekStart(day)) ~/ 7 % interval == 0;
      case Freq.monthly:
        final a = dayDate(start), b = dayDate(day);
        final months = (b.year - a.year) * 12 + b.month - a.month;
        if (months % interval != 0) return false;
        // The 31st falls back to the last day of shorter months.
        final last = DateTime.utc(b.year, b.month + 1, 0).day;
        return b.day == (a.day > last ? last : a.day);
    }
  }
}
