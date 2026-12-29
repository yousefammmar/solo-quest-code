import 'package:timezone/timezone.dart' as tz;

/// Injectable "now". Tests pass a fixed function.
typedef Clock = DateTime Function();

String two(int n) => n.toString().padLeft(2, '0');

String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';

/// Calendar arithmetic runs on UTC dates so DST can never add or drop a day.
DateTime dayDate(String key) => DateTime.parse('${key}T00:00:00Z');

String addDays(String key, int n) => dayKey(dayDate(key).add(Duration(days: n)));

int daysBetween(String a, String b) => dayDate(b).difference(dayDate(a)).inDays;

/// Monday = 1.
int weekday(String key) => dayDate(key).weekday;

String weekStart(String key) => addDays(key, 1 - weekday(key));

String monthStart(String key) => '${key.substring(0, 8)}01';

String localDay(DateTime instant, tz.Location zone) => dayKey(tz.TZDateTime.from(instant, zone));

int minuteOf(DateTime d) => d.hour * 60 + d.minute;

String hhmm(int minute) => '${two(minute ~/ 60 % 24)}:${two(minute % 60)}';

/// Wall-clock time on a local day. Gaps and overlaps resolve via the tz database.
tz.TZDateTime at(String day, int minute, tz.Location zone) {
  final d = dayDate(day);
  return tz.TZDateTime(zone, d.year, d.month, d.day, minute ~/ 60, minute % 60);
}

/// True when [minute] lies in [from, to), where the window may cross midnight.
bool inWindow(int minute, int from, int to) =>
    from <= to ? minute >= from && minute < to : minute >= from || minute < to;
