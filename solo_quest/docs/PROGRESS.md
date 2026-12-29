# Progress and test results

Last updated 29 December 2026.

## Status

| Part | State |
|---|---|
| All pages from both design PDFs, English and Arabic | Built |
| 15 companions, 19 poses each (8 from the kit, 7 added later) | Built |
| Quests, habits, focus, training, water, journal, calendar, rewards | Built |
| Prayer times, Qibla, reminders | Built; reminders not tried on a phone |
| Home screen widgets, Android and iPhone | Built; not looked at on a home screen yet |
| Firebase project, database and access rules | Live |
| Google sign-in and backup | Sign-in works on the Samsung, as shown by the reminder email; backup and restore not tried with a real account yet |
| Emails: record of achievements and reminders | The sending script is live and runs every 5 minutes. Its first email arrived from the chosen sending account. A reminder from the app on the Samsung arrived too, as reported by the owner. The record of achievements has not been seen yet: it goes out after 08:00 the next morning |
| Public download | Version 1.0.1 published on 29 December 2026 at [github.com/yousefammmar/solo-quest](https://github.com/yousefammmar/solo-quest) (Android, and an iPhone file that each person signs with their own Apple account) |
| iPhone home-screen version | Online since 29 December 2026 at [yousefammmar.github.io/solo-quest/app](https://yousefammmar.github.io/solo-quest/app/). Installed from there on an iPhone simulator |
| Google Calendar sync | Built; linked on the Samsung, as reported by the owner (29 December 2026). Events and quests syncing not checked yet |

## Tests run on 29 December 2026

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 87 passed, 4 skipped |
| Email script and database rules on the Firebase emulators | 12 passed, including emails for several people and daily limits |
| Email script on Google | Start email arrived in the inbox, the scheduled run completed, and the database can be read |
| Chrome, demo and normal version | Main pages worked, before the new companions and emails were added |
| Design comparison, `docs/comparison` | All pages viewed side by side |
| iPhone simulator build | Succeeded before the emails page was added. The current version runs from Xcode, as reported by the owner |
| iPhone simulator, `integration_test` | **Not run.** Stopped so it would not add test data to the Solo Quest already on the simulator |
| Public Android build 1.0.1 | Succeeded, 94 MB, signed with the release key. **Not installed on a phone yet**, neither fresh nor over version 1.0.0 |
| Real phone | Runs on a Samsung Galaxy A71 (Android 13); updated to the version with emails, data kept. The [phone checklist](PHONE_CHECKLIST.md) is still open |
| Public iPhone file 1.0.1 | Built, 62 MB, unsigned; all 15 companions inside, and a test signing on the Mac worked. **Not installed on an iPhone yet** |
| iPhone home-screen version, iOS 26.5 simulator | Added from Safari, opened full screen, opened with no server, set up, quest added and finished, copy saved to Files and brought back, dark mode, Arabic. **Not tried on a real iPhone** |
| Motion on a real phone | **Not measured** |

## Known differences from the designs

- The designs show bust stickers that were not in the kit. The app uses the supplied poses.
- Names, times and totals differ because the app calculates them.

## Limits

- Prayer times follow a preset for Jordan that I could not check against an official timetable. See [Prayer times](PRAYER.md).
- Emails reflect the last time the phone was online, and can be some minutes late.
- Android and iPhone can delay reminders to save battery. The app says so when exact alarms are off.
- The iPhone home-screen version has no reminders, widgets, compass or Google features, keeps its data only on that phone, and changes the strip behind the clock on the next opening after switching light or dark.
- Most companions belong to other rights holders. The owner chose to publish them anyway. See [Artwork and rights](ASSETS.md).

## Left to do

1. Install on the phone: [Install](INSTALL.md).
2. Go through the [phone checklist](PHONE_CHECKLIST.md).
3. Check that the record of achievements arrives by email the morning after something was done.
4. Measure motion: [Performance](performance.md).

## Where the builds are

| File | Place |
|---|---|
| Android | `dist/solo-quest.apk`, built with `sh tool/release.sh`; public download at [github.com/yousefammmar/solo-quest](https://github.com/yousefammmar/solo-quest) |
| iPhone, for other people | `dist/solo-quest.ipa`, built with `sh tool/release_ios.sh` |
| iPhone home-screen version | `dist/web`, built with `sh tool/release_web.sh` |
| iPhone, yours | Built from Xcode or `flutter run --release`, with your own Apple team |
