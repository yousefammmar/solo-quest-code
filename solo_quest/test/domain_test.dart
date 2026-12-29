import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/core/dates.dart';
import 'package:solo_quest/domain/prayer.dart';
import 'package:solo_quest/domain/progress.dart';
import 'package:solo_quest/domain/recurrence.dart';
import 'package:solo_quest/l10n/app_localizations.dart';
import 'package:solo_quest/l10n/names.dart';
import 'package:timezone/timezone.dart' as tz;

import 'helpers.dart';

void main() {
  setUpAll(initZones);

  group('recurrence', () {
    test('weekdays, intervals and until', () {
      const r = Recurrence(Freq.weekly, weekdays: 0x1f, until: '2027-01-08');
      expect(r.occursOn('2026-12-28', '2027-01-01'), isTrue);
      expect(r.occursOn('2026-12-28', '2027-01-02'), isFalse);
      expect(r.occursOn('2026-12-28', '2027-01-11'), isFalse);
      const second = Recurrence(Freq.weekly, interval: 2);
      expect(second.occursOn('2026-12-28', '2027-01-04'), isFalse);
      expect(second.occursOn('2026-12-28', '2027-01-11'), isTrue);
      expect(Recurrence.parse(r.encode())!.encode(), r.encode());
    });
    test('the 31st lands on the last day of short months', () {
      const r = Recurrence(Freq.monthly);
      expect(r.occursOn('2027-01-31', '2027-02-28'), isTrue);
      expect(r.occursOn('2027-01-31', '2027-03-31'), isTrue);
      expect(r.occursOn('2027-01-31', '2027-03-28'), isFalse);
    });
  });

  group('time zones', () {
    test('a wall-clock time keeps its hour across a clock change', () {
      final z = tz.getLocation('America/New_York');
      final before = at('2026-03-07', 540, z), after = at('2026-03-08', 540, z);
      expect((before.hour, after.hour), (9, 9));
      expect(after.difference(before), const Duration(hours: 23));
    });
    test('a time inside the skipped hour still resolves on that day', () {
      final t = at('2026-03-08', 150, tz.getLocation('America/New_York'));
      expect(dayKey(t), '2026-03-08');
      expect(t.hour, anyOf(1, 3));
    });
    test('the same instant is a different day in another zone', () {
      final t = DateTime.utc(2026, 12, 28, 22);
      expect(localDay(t, amman), '2026-12-29');
      expect(localDay(t, tz.getLocation('America/New_York')), '2026-12-28');
    });
  });

  group('prayer', () {
    const place = Place('Amman, Jordan', 31.9539, 35.9106, 'Asia/Amman');
    const cfg = PrayerConfig(place: place);

    test('times are in order and Asr moves later for Hanafi', () {
      final t = prayerTimes(cfg, '2026-12-28');
      for (var i = 1; i < prayerRows.length; i++) {
        expect(t[prayerRows[i]]!.isAfter(t[prayerRows[i - 1]]!), isTrue, reason: prayerRows[i]);
      }
      final h = prayerTimes(const PrayerConfig(place: place, hanafi: true), '2026-12-28');
      expect(h['asr']!.isAfter(t['asr']!), isTrue);
      expect(h['fajr'], t['fajr']);
    });

    test('close to published third-party figures for Amman, 9 Nov 2026', () {
      // Informational websites, not an official timetable. See docs/PRAYER.md.
      final t = prayerTimes(cfg, '2026-11-09');
      const want = {'fajr': '05:36', 'sunrise': '06:59', 'dhuhr': '12:20', 'asr': '15:19', 'maghrib': '17:40', 'isha': '19:04'};
      for (final e in want.entries) {
        final m = int.parse(e.value.substring(0, 2)) * 60 + int.parse(e.value.substring(3));
        expect((minuteOf(t[e.key]!) - m).abs(), lessThanOrEqualTo(6), reason: '${e.key} ${hhmm(minuteOf(t[e.key]!))} vs ${e.value}');
      }
    });

    test('offsets shift one row only', () {
      final a = prayerTimes(cfg, '2026-12-28'), b = prayerTimes(const PrayerConfig(place: place, offsets: {'dhuhr': 4}), '2026-12-28');
      expect(b['dhuhr']!.difference(a['dhuhr']!), const Duration(minutes: 4));
      expect(b['asr'], a['asr']);
    });

    test('after Isha the next prayer is tomorrow\'s Fajr; Sunrise is never next', () {
      final t = prayerTimes(cfg, '2026-12-28');
      final late = nextPrayer(cfg, t['isha']!.add(const Duration(minutes: 1)));
      expect((late.name, late.day), ('fajr', '2026-12-29'));
      expect(nextPrayer(cfg, t['fajr']!.add(const Duration(minutes: 1))).name, 'dhuhr');
    });

    test('every method and rule gives finite times, far north in June too', () {
      const oslo = Place('Oslo', 59.9139, 10.7522, 'Europe/Oslo');
      for (final m in methods) {
        for (final r in latitudeRules) {
          final t = prayerTimes(PrayerConfig(place: oslo, method: m, latitudeRule: r), '2026-06-21');
          expect(t, hasLength(6), reason: '$m $r');
          expect(t['maghrib']!.isAfter(t['asr']!), isTrue, reason: '$m $r');
        }
      }
    });

    test('qibla bearings from true north', () {
      expect(qiblaBearing(31.9539, 35.9106), closeTo(160.7, 1));
      expect(qiblaBearing(40.7128, -74.006), closeTo(58.5, 1));
      expect(qiblaBearing(-33.8688, 151.2093), closeTo(277.5, 1));
    });
  });

  test('levels follow the documented curve and ranks never go backwards', () {
    expect(Level.of(0).level, 1);
    expect(Level.of(149).level, 1);
    expect(Level.of(150).level, 2);
    final l = Level.of(9900 + 1340);
    expect((l.level, l.into, l.need), (12, 1340, 1800));
    expect(l.rank, 'C');
    var last = -1;
    for (var i = 1; i < 120; i++) {
      final at = ranks.indexWhere((r) => r.$2 == rankFor(i));
      expect(at, greaterThanOrEqualTo(last));
      last = at;
    }
    expect(last, ranks.length - 1);
  });

  test('every listed city has an Arabic name', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect([for (final c in cities) if (cityName(ar, c.name) == c.name) c.name], isEmpty);
  });

  test('every reward, node and item points at something real', () {
    for (final r in levelRewards.values.expand((e) => e)) {
      final [kind, id] = r.split(':');
      expect(kind == 'outfit' ? outfits.any((o) => o.id == id) : stickers.any((s) => s.pose == id), isTrue, reason: r);
    }
    for (final t in skillTrees.values) {
      for (final n in t) {
        expect(n.parents.every((p) => t.any((x) => x.id == p && x.row < n.row)), isTrue, reason: n.id);
      }
    }
    for (final i in items) {
      expect(skillTrees.values.expand((t) => t).where((n) => n.item == i.id), hasLength(1), reason: i.id);
    }
  });
}
