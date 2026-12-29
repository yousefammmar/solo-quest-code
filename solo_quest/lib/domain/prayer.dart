import 'dart:math';

import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';

const obligatory = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
const prayerRows = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];
const arabicPrayer = {
  'fajr': 'الفجر',
  'sunrise': 'الشروق',
  'dhuhr': 'الظهر',
  'asr': 'العصر',
  'maghrib': 'المغرب',
  'isha': 'العشاء',
};

/// Offered methods. `jordan` is a parameter preset, not an official timetable.
const methods = ['jordan', 'muslimWorldLeague', 'ummAlQura', 'egyptian', 'karachi', 'northAmerica', 'turkiye', 'moonsightingCommittee', 'kuwait', 'qatar', 'dubai', 'singapore'];
const latitudeRules = ['middleOfTheNight', 'seventhOfTheNight', 'twilightAngle'];

class Place {
  const Place(this.name, this.lat, this.lng, this.zone, {this.auto = false});
  final String name, zone;
  final double lat, lng;
  final bool auto;

  Map<String, Object?> toJson() => {'name': name, 'lat': lat, 'lng': lng, 'zone': zone, 'auto': auto};
  static Place fromJson(Map m) => Place(
    m['name'] as String,
    (m['lat'] as num).toDouble(),
    (m['lng'] as num).toDouble(),
    m['zone'] as String,
    auto: m['auto'] as bool? ?? false,
  );
}

/// Offline choices. Coordinates are city centres.
const cities = [
  Place('Amman, Jordan', 31.9539, 35.9106, 'Asia/Amman'),
  Place('Irbid, Jordan', 32.5556, 35.85, 'Asia/Amman'),
  Place('Zarqa, Jordan', 32.0728, 36.088, 'Asia/Amman'),
  Place('Aqaba, Jordan', 29.5321, 35.0063, 'Asia/Amman'),
  Place('Jerusalem', 31.7683, 35.2137, 'Asia/Jerusalem'),
  Place('Makkah, Saudi Arabia', 21.4225, 39.8262, 'Asia/Riyadh'),
  Place('Madinah, Saudi Arabia', 24.4672, 39.6111, 'Asia/Riyadh'),
  Place('Riyadh, Saudi Arabia', 24.7136, 46.6753, 'Asia/Riyadh'),
  Place('Dubai, UAE', 25.2048, 55.2708, 'Asia/Dubai'),
  Place('Doha, Qatar', 25.2854, 51.531, 'Asia/Qatar'),
  Place('Kuwait City, Kuwait', 29.3759, 47.9774, 'Asia/Kuwait'),
  Place('Baghdad, Iraq', 33.3152, 44.3661, 'Asia/Baghdad'),
  Place('Damascus, Syria', 33.5138, 36.2765, 'Asia/Damascus'),
  Place('Beirut, Lebanon', 33.8938, 35.5018, 'Asia/Beirut'),
  Place('Cairo, Egypt', 30.0444, 31.2357, 'Africa/Cairo'),
  Place('Istanbul, Türkiye', 41.0082, 28.9784, 'Europe/Istanbul'),
  Place('Casablanca, Morocco', 33.5731, -7.5898, 'Africa/Casablanca'),
  Place('London, UK', 51.5074, -0.1278, 'Europe/London'),
  Place('Paris, France', 48.8566, 2.3522, 'Europe/Paris'),
  Place('Berlin, Germany', 52.52, 13.405, 'Europe/Berlin'),
  Place('Oslo, Norway', 59.9139, 10.7522, 'Europe/Oslo'),
  Place('New York, USA', 40.7128, -74.006, 'America/New_York'),
  Place('Toronto, Canada', 43.6532, -79.3832, 'America/Toronto'),
  Place('Chicago, USA', 41.8781, -87.6298, 'America/Chicago'),
  Place('Los Angeles, USA', 34.0522, -118.2437, 'America/Los_Angeles'),
  Place('Karachi, Pakistan', 24.8607, 67.0011, 'Asia/Karachi'),
  Place('Jakarta, Indonesia', -6.2088, 106.8456, 'Asia/Jakarta'),
  Place('Kuala Lumpur, Malaysia', 3.139, 101.6869, 'Asia/Kuala_Lumpur'),
  Place('Singapore', 1.3521, 103.8198, 'Asia/Singapore'),
  Place('Sydney, Australia', -33.8688, 151.2093, 'Australia/Sydney'),
];

class PrayerConfig {
  const PrayerConfig({
    required this.place,
    this.method = 'jordan',
    this.hanafi = false,
    this.latitudeRule = 'middleOfTheNight',
    this.offsets = const {},
  });
  final Place place;
  final String method, latitudeRule;
  final bool hanafi;

  /// Minutes added by hand, per row name.
  final Map<String, int> offsets;

  tz.Location get zone => tz.getLocation(place.zone);
}

adhan.CalculationParameters _params(PrayerConfig c) {
  final p = switch (c.method) {
    'muslimWorldLeague' => adhan.CalculationMethodParameters.muslimWorldLeague(),
    'ummAlQura' => adhan.CalculationMethodParameters.ummAlQura(),
    'egyptian' => adhan.CalculationMethodParameters.egyptian(),
    'karachi' => adhan.CalculationMethodParameters.karachi(),
    'northAmerica' => adhan.CalculationMethodParameters.northAmerica(),
    'turkiye' => adhan.CalculationMethodParameters.turkiye(),
    'moonsightingCommittee' => adhan.CalculationMethodParameters.moonsightingCommittee(),
    'kuwait' => adhan.CalculationMethodParameters.kuwait(),
    'qatar' => adhan.CalculationMethodParameters.qatar(),
    'dubai' => adhan.CalculationMethodParameters.dubai(),
    'singapore' => adhan.CalculationMethodParameters.singapore(),
    _ => adhan.CalculationMethodParameters.jordan(),
  };
  p.madhab = c.hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
  p.highLatitudeRule = adhan.HighLatitudeRule.values.byName(c.latitudeRule);
  p.polarCircleResolution = adhan.PolarCircleResolution.aqrabYaum;
  return p;
}

/// Times for one local day at [PrayerConfig.place], keyed by [prayerRows].
Map<String, tz.TZDateTime> prayerTimes(PrayerConfig c, String day) {
  final d = dayDate(day);
  final t = adhan.PrayerTimes(
    date: DateTime(d.year, d.month, d.day),
    coordinates: adhan.Coordinates(c.place.lat, c.place.lng),
    calculationParameters: _params(c),
  );
  final raw = {'fajr': t.fajr, 'sunrise': t.sunrise, 'dhuhr': t.dhuhr, 'asr': t.asr, 'maghrib': t.maghrib, 'isha': t.isha};
  return {
    for (final e in raw.entries)
      e.key: tz.TZDateTime.from(e.value, c.zone).add(Duration(minutes: c.offsets[e.key] ?? 0)),
  };
}

class NextPrayer {
  const NextPrayer(this.name, this.time, this.day);
  final String name, day;
  final tz.TZDateTime time;
}

/// The next obligatory prayer. Sunrise is skipped; after Isha it is tomorrow's Fajr.
NextPrayer nextPrayer(PrayerConfig c, DateTime now) {
  final today = localDay(now, c.zone);
  // Isha can fall after midnight in summer at high latitudes, so look back a day.
  for (var i = -1; i <= 2; i++) {
    final day = addDays(today, i);
    final t = prayerTimes(c, day);
    for (final p in obligatory) {
      if (t[p]!.isAfter(now)) return NextPrayer(p, t[p]!, day);
    }
  }
  throw StateError('no prayer within two days');
}

/// Initial great-circle bearing to the Kaaba, degrees from true north.
double qiblaBearing(double lat, double lng) {
  const kLat = 21.4225241 * pi / 180, kLng = 39.8261818 * pi / 180;
  final a = lat * pi / 180, dl = kLng - lng * pi / 180;
  final b = atan2(sin(dl), cos(a) * tan(kLat) - sin(a) * cos(dl));
  return (b * 180 / pi + 360) % 360;
}

HijriCalendar hijri(String day, int adjust) {
  final d = dayDate(addDays(day, adjust));
  return HijriCalendar.fromDate(DateTime(d.year, d.month, d.day));
}

const hijriMonths = ['Muharram', 'Safar', 'Rabi I', 'Rabi II', 'Jumada I', 'Jumada II', 'Rajab', 'Shaban', 'Ramadan', 'Shawwal', 'Dhul Qidah', 'Dhul Hijjah'];
const hijriMonthsAr = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];

String hijriMonthYear(String day, int adjust, bool ar) {
  final h = hijri(day, adjust);
  return '${(ar ? hijriMonthsAr : hijriMonths)[h.hMonth - 1]} ${h.hYear}';
}

String hijriText(String day, int adjust, bool ar) => '${hijri(day, adjust).hDay} ${hijriMonthYear(day, adjust, ar)}';
