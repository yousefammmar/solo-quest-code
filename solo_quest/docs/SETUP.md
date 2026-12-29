# Connect Google, backup and emails (optional)

The app is complete without this. Until it is done, the Google, Backup and Emails pages say so and everything stays on the phone. Never add a client secret, a service account key or a mailbox password to this folder.

App ID on both platforms: `com.soloquestapp.soloquest`. Firebase project: `solo-quest-5b2820`.

Everything here stays on Firebase's free plan. No card is needed.

## Already done

- [x] Firebase project "Solo Quest" with an Android and an iPhone app, and this Mac's debug SHA-1
- [x] Google sign-in
- [x] Firestore database in `europe-west1`, with `firestore.rules` tested on the emulator and deployed
- [x] `config/google.json` with the public values (ignored by git), and the iPhone sign-in link in `ios/Flutter/Google.xcconfig`

To fill in those values again: `python3 tool/google_config.py solo-quest-5b2820`

## 1. Build with Google

Without this option the Google, Backup and Emails pages say they are not connected.

```bash
flutter run --release --dart-define-from-file=config/google.json
```

To run from Xcode instead, do this once first, and again after each `flutter clean`:

```bash
flutter build ios --config-only --dart-define-from-file=config/google.json
```

## 2. Emails

Firebase's free plan cannot send them, so a small script does. It runs in the Google account the emails **come from** and sends each email to the verified address of the account that wrote it. `OWNER`, at the top of [firebase/emails/Code.gs](../firebase/emails/Code.gs), gets the test message and has no daily cap; everyone else gets up to 10 a day.

This version is live since 29 December 2026 and ran without errors, with nothing due at the time. No email to a second person has been seen yet.

- [x] The sending account may use the Firebase project. In [Google Cloud, IAM](https://console.cloud.google.com/iam-admin/iam?project=solo-quest-5b2820), it has three roles: **Cloud Datastore User**, **Firebase Authentication Viewer** and **Service Usage Consumer**. The project owner needs none of them.
- [x] The project "Solo Quest emails" is saved at [script.google.com](https://script.google.com/home), in the sending account.
- [x] Open it, choose `start` next to **Run**, press **Run** and allow access. Google warns that the app is not verified, because you wrote it yourself: choose **Advanced**, then **Go to Solo Quest emails**.
- [x] An email called "Solo Quest emails are on" arrives at the `OWNER` address. Check the spam folder too.
- [x] In the app, open Settings, Emails, sign in with that address and choose what you want.

To make the script again: create a project at [script.google.com/create](https://script.google.com/create), paste in `Code.gs`, tick **Show "appsscript.json" manifest file in editor** under **Project Settings**, and paste in [firebase/emails/appsscript.json](../firebase/emails/appsscript.json).

To stop, run `stop` in the same place. To send from another account, give it the three roles, make the script again there, run `start`, then run `stop` in the old account. Never leave two running: emails could arrive twice.

How it works: the phone plans the emails and stores them under `users/{uid}/mail`. The script looks every five minutes, sends what is due to the address of the account that wrote it, and deletes it. It ignores any address in the data, and drops email from accounts without a verified address.

- Reminders cover quests, habits and training for the next 7 days, and follow the switches in Notifications. Water, prayer and journal are never emailed.
- A record goes out after 08:00 the next morning, or on Monday for a week, only if something was done.
- Open the app now and then: a phone that stays offline cannot update what is waiting.
- Google's limits for a free account, shared by everyone using the app, are 100 emails and 90 minutes of script time a day. See [Google's quotas](https://developers.google.com/apps-script/guides/services/quotas).

If **Run** ends with a 403 error about permission to use the project, wait a few minutes after giving the roles and run `start` again. If it names an API that is not enabled, open **Project Settings**, **Change project**, enter `723040120645`, and run `start` again.

## 3. Google Calendar

- [x] In the Google Cloud console of the same project, enable **Google Calendar API**.
- [x] Link Google Calendar on the phone (reported working by the owner, 29 December 2026). The first try showed a Google "400" error and a later try worked; the cause was not found.
- [ ] Only if the app is sent to Google for verification: declare `calendar.calendarlist.readonly`, `calendar.events.readonly` and `calendar.app.created` under Data Access. Linking works without this, with a "Google hasn't verified this app" warning.

The app only writes to a separate "Solo Quest" calendar that it creates itself.

## Tests

Rules and the email script, against local Firebase emulators (needs Java):

```bash
cd firebase && npm install && npm test
```

The release key's SHA-1 must be added too, or Google sign-in fails in the public app: `24:43:85:19:2E:65:64:FC:CC:1C:1C:96:51:2C:2A:7D:1C:58:3B:B5`. Added on 29 December 2026.
