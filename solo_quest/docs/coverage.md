# Page coverage

"Sweep" means `test/layout/` opens the page at eight sizes and settings, scrolls to the end and fails on any layout error.
Screenshots of the demo day are in `docs/screens/en` and `docs/screens/ar`.

## screens.pdf

| Page | Screen | Route | Code (in `lib/`) | Checked by |
|---|---|---|---|---|
| 1 | Splash | start | features/onboarding.dart | opens in Chrome, including the failure state with Try again |
| 2–3 | Welcome, how it works | /welcome | features/onboarding.dart | setup_test |
| 4 | Choose companion | /welcome, /companion | features/settings.dart | sweep |
| 5 | Create profile | /welcome, /profile | features/settings.dart | sweep |
| 6 | Back up sign-in | /welcome, /backup | features/onboarding.dart, settings.dart | sweep; real sign-in needs Google switched on (SETUP.md) |
| 7 | Reminder permission | /welcome, /notification-settings | features/onboarding.dart | sweep; real prompt needs a phone |
| 8 | Location and prayer setup | /welcome, /place | features/prayer.dart | sweep |
| 9 | New quest | sheet from + | features/quest_editor.dart | repo_test covers saving |
| 10 | Quest details | /quests/view/:id | features/quests.dart | sweep, screenshot |
| 11–13 | Day, week, month | /calendar | features/calendar.dart | sweep covers day |
| 14 | Google Calendar | /google | features/google_page.dart | sync_test with a fake Google; real account linked (reported by the owner), syncing not checked |
| 15 | Qibla | /prayer/qibla | features/prayer.dart | bearing in domain_test; compass needs a phone |
| 16 | Prayer reminders | /prayer/reminders | features/prayer.dart | sweep, notifications_test |
| 17 | Water | /water | features/health.dart | sweep, repo_test |
| 18 | Training | /training | features/health.dart | sweep, repo_test |
| 19 | Habits | /habits | features/health.dart | sweep, repo_test |
| 20 | Focus | /focus, /focus/full | features/focus.dart | sweep, repo_test (recovery) |
| 21 | My character | /hero/character | features/hero.dart | sweep, screenshot |
| 22 | Skill tree | /hero/skills | features/hero.dart | sweep, domain_test |
| 23 | Inventory | /hero/inventory | features/hero.dart | sweep |
| 24 | Achievements | /hero/achievements | features/hero.dart | sweep |
| 25–26 | Level up, rank up | /level-up, /rank-up | features/hero.dart | sweep, domain_test |
| 27 | Daily summary | /summary | features/reports.dart | sweep |
| 28 | Weekly statistics | /hero/weekly | features/reports.dart | sweep |
| 29–30 | Journal, end of day | /journal, /reflection | features/reports.dart | sweep |
| 31 | Notification inbox | /notifications | features/settings.dart | sweep, notifications_test |
| 32 | Settings | /settings | features/settings.dart | sweep |
| 33 | Theme | /theme | features/settings.dart | sweep; night theme at tablet size |
| 34 | Home screen widgets | /widgets + native | services/home_widgets.dart, android Widgets.kt, ios/QuestWidgets | in-app page in sweep; native part compiles, needs a phone to look at |
| 35 | System notifications | system | services/notifications.dart | needs a phone |
| 36–38 | Empty, loading, error | /quests, /sync-error | features/quests.dart, settings.dart | empty database sweep |
| 39 | Reminders are off | /reminders-off | features/settings.dart | sweep |
| Added | Emails | /emails | features/emails.dart, services/emails.dart, firebase/emails | emails_test, email_page_test, script and rules tests on the emulators; reminder from the app arrived, as reported by the owner; record not seen yet |

## themes.pdf

| Pages | Screen | Route | Code |
|---|---|---|---|
| 1, 6, 11, 16, 21 | Home in five themes | /home | features/home.dart |
| 2, 7, 12, 17, 22 | Quests | /quests | features/quests.dart |
| 3, 8, 13, 18, 23 | Prayer | /prayer | features/prayer.dart |
| 4, 9, 14, 19, 24 | Collection | /hero?tab=collection | features/hero.dart |
| 5, 10, 15, 20, 25 | Progress | /hero | features/hero.dart |
| 26 | 19 character states | everywhere | companion/resolver.dart (companion_test) |
