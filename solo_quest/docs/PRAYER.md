# Prayer times

Times are calculated on the phone by [adhan_dart](https://pub.dev/packages/adhan_dart) from the coordinates, the date and the place's own time zone.

The **Jordan** method is a preset of parameters, Fajr 18°, Isha 18° and Maghrib +5 minutes. I found no official Awqaf timetable to check it against, so the app does not claim official agreement. Compare a few days with your mosque and use *Adjust times by hand* if they differ.

`test/domain_test.dart` compares one date with figures from informational websites, allowing six minutes. Amman, 9 November 2026: Fajr 05:36, Sunrise 06:59, Dhuhr 12:20, Asr 15:19, Maghrib 17:40, Isha 19:04.
