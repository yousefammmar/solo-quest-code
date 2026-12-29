# Solo Quest

A daily planner with quests, prayer times, habits, focus and a companion. Flutter, for Android and iPhone. English and Arabic. Works offline without an account.

## Run

```bash
flutter pub get
```

```bash
flutter run
```

Opt-in demo with example data, kept in memory and marked DEMO DATA:

```bash
flutter run --dart-define=DEMO=true
```

In a browser, for trying out only. It cannot send reminders:

```bash
flutter run -d chrome
```

## Test

```bash
flutter analyze
```

```bash
flutter test
```

```bash
flutter test integration_test -d DEVICE
```

```bash
flutter test --run-skipped -t shots test/shots
```

The integration test adds a quest to whatever Solo Quest data is on that device. Use a separate simulator.

Email script and database rules: see [Connect Google](docs/SETUP.md).

## Where things are

| Folder | Contents |
|---|---|
| `lib/domain` | Rules without any interface: recurrence, prayer times, levels and unlocks |
| `lib/data` | Database (Drift), settings, and `repo.dart`, the only place that writes |
| `lib/services` | Notifications, calendar sync, backup, home screen widgets, location |
| `lib/app` | Start, routes, and `coordinator.dart`, which runs side effects |
| `lib/features` | Pages |
| `lib/companion`, `lib/scenery`, `lib/motion` | Characters, backgrounds, 40 FPS pacing |
| `ios/QuestWidgets`, `android/.../Widgets.kt` | Native home screen widgets |
| `firebase` | Database rules and the script that sends emails |
| `tool` | Asset importer and generators |

After changing `lib/data/db.dart`: `dart run build_runner build`. After changing `lib/l10n/*.arb`: `flutter gen-l10n`.

## Documents

- [Progress and test results](docs/PROGRESS.md)
- [Install on your phone](docs/INSTALL.md)
- [Checks that need a real phone](docs/PHONE_CHECKLIST.md)
- [Connect Google, backup and emails](docs/SETUP.md)
- [Page coverage](docs/coverage.md)
- [Performance](docs/performance.md)
- [Prayer times](docs/PRAYER.md)
- [Artwork and rights](docs/ASSETS.md)
