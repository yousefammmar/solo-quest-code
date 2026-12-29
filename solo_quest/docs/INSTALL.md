# Install on your phone

## Before you build

- Run one `flutter` command at a time in this folder. Two at once overwrite each other's files, and the build stops with an error about `integration_test`.
- iPhone only: iCloud syncs the Desktop and adds file labels that stop signing ("resource fork, Finder information, or similar detritus not allowed"). Move the project to a folder iCloud does not sync, such as `~/Developer`. Or keep it here and put the build output elsewhere (`flutter clean` removes this link):

```bash
rm -rf build && mkdir -p ~/Library/Caches/SoloQuest/build && ln -s ~/Library/Caches/SoloQuest/build build
```

Run everything from the `solo_quest` folder. If `flutter` is not found, use `~/develop/flutter/bin/flutter`.

## Android

1. On the phone, open **Settings → About phone** and tap **Build number** seven times.
2. In **Developer options**, turn on **USB debugging**.
3. Connect the phone by cable and accept the prompt.

```bash
flutter devices
```

```bash
flutter install --release
```

If `flutter devices` says the phone is not authorized, unlock it and accept **Allow USB debugging**.

Or copy `dist/solo-quest.apk` to the phone and open it.

## Android, for other people

```bash
sh tool/release.sh
```

This builds `dist/solo-quest.apk` and signs it with the key in `~/SoloQuest-signing-key`. **Copy that folder somewhere safe, such as a USB stick, and never share it.** Without it nobody can update the app without losing their data.

- Raise both numbers in `version:` in `pubspec.yaml` before each release.
- Phones with the first version can update to it. The new key is registered as the successor of the old one; Android 7 and 8 keep using the old one. Checked in the file, not yet tried on a phone.
- The text for the download page is in `public/`.

## iPhone

1. Open `ios/Runner.xcworkspace` in Xcode.
2. For **both** targets, Runner and QuestWidgets, open **Signing & Capabilities** and choose your team.
3. If Xcode says the ID is taken, change `com.soloquestapp.soloquest` for both targets. The widget ID must stay the app ID plus `.widgets`. Change the app group too: in both entitlements files, `ios/QuestWidgets/QuestWidgets.swift` and `lib/services/home_widgets.dart`.
4. On the phone, turn on **Settings → Privacy & Security → Developer Mode**.
5. Connect the phone, then:

```bash
flutter run --release
```

6. The first time, allow the developer profile in **Settings → General → VPN & Device Management**.

### iPhone home-screen version

```bash
sh tool/release_web.sh
```

This builds `dist/web`. To publish an update, replace the `app` folder on the `gh-pages` branch of the GitHub repository with it and push. Phones pick it up by themselves: they download it on one opening and show it on the next.

### iPhone, for other people

```bash
sh tool/release_ios.sh
```

This builds `dist/solo-quest.ipa` without a signature. Each person signs it with their own Apple account, using a tool such as Sideloadly, and renews it every 7 days. The steps are in `public/README.md`. A normal download needs the paid Apple Developer Program.

### Xcode says "Exited with status code 127" or "Could not compute dependency graph"

Xcode has lost Flutter's settings, usually because `flutter clean` ran while it was open.

1. Quit Xcode (⌘Q).
2. Run these from the `solo_quest` folder:

```bash
flutter pub get
```

```bash
cd ios && pod install
```

3. Open `ios/Runner.xcworkspace`, not `Runner.xcodeproj`, and run again.

With a free Apple account the app stops opening after seven days. Run the command again; your data stays.
