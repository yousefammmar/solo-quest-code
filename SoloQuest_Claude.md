# Build Solo Quest in Flutter

Act as the lead Flutter engineer and motion designer. Work directly in this folder. Build, run, test and refine a personal daily planner for my Android phone and iPhone. I develop on macOS. Deliver the working source, native integrations, tests, install instructions and whatever device builds the machine supports. Start implementing immediately after a short plan. Continue through all phases without stopping at a mockup or asking me to choose routine details. Never overwrite unrelated work, publish, push, spend money or change an existing cloud project without explicit approval.

## 1. Read the supplied package first

Treat this file's parent as the kit root. Inspect the workspace and Flutter, Dart, Android SDK, Xcode and device availability. Preserve any existing Flutter project. If none exists, create a sibling directory within the kit using flutter create --platforms=android,ios --org com.soloquestapp solo_quest. Keep the kit outside the shipped app. Use a consistent configurable application ID before configuring Google services.

Read design/screens.pdf (39 pages) and design/themes.pdf (26 pages) visually in small batches. Render pages locally if needed. Use atlas.json and all nine PNGs in sheets/. The PDFs are visual specifications, never backgrounds for clickable screens. Build real Flutter widgets with live data. Save a page-by-page checklist in docs/coverage.md with route, implementation, test and status. Keep a concise progress file for resuming after context limits.

Design precedence
- themes.pdf pages 1–5 define Home, Quests, Prayer, Hero Collection and Hero Statistics. Pages 6–10, 11–15, 16–20 and 21–25 repeat these layouts for the other themes. Page 26 is the pose trigger reference.
- screens.pdf supplies the remaining flows and system states. Page 21 is the detailed hero view reached from Statistics. Pages 34–35 are native experiences. Pages 36–39 are real UI states. Avoid duplicate routes for repeated designs.
- Replace generic companion placeholders on screen 4 with the eight actual companions. Use the personal avatar as the initial preview. Allow switching at any time without resetting progress. Keep the companion and scenery independently selectable. Treat names, dates, times, streaks, totals, example locations and permission states in both PDFs as examples only. Never seed production data. Provide an opt-in demo build for screenshot tests.

## 2. Prepare the supplied art before building the dashboard

The eight keys are personal (My character), luffy (Gear 5 Luffy), goku, vegeta, zoro, jinwoo (Sung Jinwoo), ace (Portgas D. Ace) and garou. Each has 19 named static poses. The two personal sheets contain 10 and 9 poses. Each anime sheet contains 19 plus a name tile. Ignore the name tile. Do not substitute generic avatars or scrape artwork.

Write and run a reproducible local asset importer under tool/. Read the JSON as companion → pose → {sheet, rect}. Resolve sheet relative to kit root. Rect is [left, top, width, height] in source pixels, top-left origin, measured around visible artwork. These are starting bounds. Some adjacent stickers extend across the regular grid. Inspect actual crops.
- Preserve the original sheets. Retain alpha in personal_a and personal_b. For the seven opaque sheets isolate the near-white exterior connected to the canvas edge using flood fill on the full sheet before slicing. Keep enclosed whites like Luffy's hair, eyes, paper and clothing. Retain loose stars, notes, speed lines, confetti and water drops. Remove neighbouring fragments using connected components and per-pose overrides. Clean white halos and keep smooth edges. Do not globally erase white.
- Export 152 separate transparent PNGs to assets/companions/<key>/<pose>.png. Preserve aspect ratio and natural proportions. Use consistent optical size, baseline and padding. Generate a contact sheet against alternating navy and pastel backgrounds, inspect all poses and fix clipping, incorrect assignments and edge artifacts. Register each directory in pubspec.yaml. Write a typed Dart resolver and automated tests loading all 8 × 19 files, checking nonempty alpha bounds and clear margins. Do not bundle source PDFs or sheets.
- Keep the artwork modular. Use the supplied art for a personal build. Document its provenance and flag rights review before public distribution. Do not invent licensing claims.

Pose triggers in atlas order

| Key | When |
|---|---|
| sleeping | During the user's sleep window, including across midnight |
| waking_up | First morning open once per local day |
| happy | Quest completed |
| excited | New unlock |
| studying | Active focus session |
| reading | Reading habit |
| drinking_water | Water logged |
| running | Walk or run started |
| exercising | Other workout active |
| eating | Meal break |
| relaxing | Rest or ordinary idle |
| celebrating | Level or streak milestone |
| thinking | Planning or empty day |
| encouraging | Pending priority |
| on_task_card | Sitting on the next task |
| peeking | Behind a finished quest |
| holding_clock | Reminder approaching |
| holding_bottle | Hydration reminder |
| holding_checklist | Morning plan or evening review |

Use one deterministic resolver with an injectable clock. Suppress companions on Prayer. Then prioritize brief user-triggered reactions, active sessions, reminders, sleep/wake, planning and idle. After a reaction restore the underlying state. Debounce repeated triggers. Use task-specific poses locally on cards. Provide a developer-only gallery for checking every combination.

## 3. Visual quality and motion

Match the PDFs at 390 × 844 first. Use SafeArea, responsive constraints and scrolling at smaller sizes. Recreate the ink outlines, rounded bold headings, compact readable body text, soft offset shadows, pill progress bars, yellow quick-add button, floating rounded navigation and hand-drawn landscapes. Sample colors from the reference. Use local licensed fonts with Arabic support. Support English and Arabic with ARB localization, RTL, large text, screen readers, high contrast and 48 dp tap targets. Match the composition without shrinking text to force everything above the fold.

Implement ThemeExtension tokens and five real themes across every route. Cloud Nap is the default with blue sky, clouds and lavender. Violet Night has ink skies, stars and violet crystals. Training Garden uses bamboo, pond, gate and sage. Summit Morning uses peaks, sun and orange. Pastel Party has pink sky, mint hills and confetti. Draw scenery with layered CustomPainters or local vectors. Include optional time-of-day lighting, system/light/dark, reduced motion and battery saver.

Use Flutter controllers and springs for gentle floating, companion entrances, tap reactions, speech bubbles, drifting clouds, water fill and progress changes. Crossfade static poses with a small bounce. Keep the face and body undistorted. These are flat images with no separate joints. Do not claim articulated movement. On quest completion use a check pop, brief XP trail to the bar, updated figures, optional haptic and undo. Keep ordinary transitions around 180–350 ms. Make milestone sequences skippable. Pause offscreen tickers, isolate repaints and disable looping effects under reduced motion. No effects should block input or delay saving.

### 3.1 Balanced motion — default target 40 FPS

Implement this as the default experience from first launch. The 40 FPS target applies to animated companion scenes, scenery and decorative effects. Keep scrolling, touch feedback, gestures, system navigation and interactive controls at native cadence. Never gate the whole Flutter frame pipeline, input processing, notification scheduling or persistence. Use wall-clock deadlines for prayer, focus and reminder timing, independent of animation ticks.

**Frame pacing**

- Target one new scene sample per 25 ms while visible motion is active. Share one vsync-driven ticker per visible scene. Use monotonic elapsed time and sample absolute positions with easing. Advance a 25 ms deadline accumulator, retaining fractional remainder. On a late frame render the current state once, skip stale samples and never burst to catch up. Do not sleep the UI isolate or use periodic timers to drive rendering.
- Prefer even display pacing. At 120 Hz sample every third refresh, at 80 Hz every second. On 60 or 90 Hz, 40 unique samples cannot be displayed at equal intervals. For the default smooth mode interpolate lightweight transforms between 40 Hz samples at display cadence when budget allows. If interpolation is unavailable or too costly, use a stable 30 FPS fallback on those displays. Avoid uneven frame holds. Reevaluate when refresh rate changes. Do not force a hardware mode or promise exact 40 FPS on every phone.
- In Settings expose Balanced (40 FPS target), Battery saver and Reduce motion. Persist the choice, honor OS accessibility settings and give reduced motion precedence. Battery saver limits effects to 30 FPS or a lower even divisor. Reduced motion uses immediate state changes or brief opacity fades, with no parallax, loops or flying particles.
- Animate only visible layers. Suspend tickers on covered routes, backgrounding or sleep and reset the time baseline on resume. Use repaint boundaries and painter listenables, avoid rebuilding the dashboard on each tick, cache static scenery, decode near display size and warm up only the active companion's next likely poses. Avoid a full collection precache, blur stacks, repeated image decoding and per-frame allocations.

**Interaction choreography**

- Splash uses a brief cloud reveal with a gentle landing. Never hold a ready app for a logo. Companion selection uses a 240 ms crossfade and a small settling motion. A tap gives one short reaction, with a cooldown to avoid overlapping loops. For static artwork keep motion to whole-sticker placement, pose changes and independent scenery. Use genuine layered artwork or authored frames only when available for articulated actions.
- Give buttons immediate pressed feedback, then a 125 ms release. On completion show the check within 150 ms, then send up to eight sparks to the XP bar over 350 ms. Ease the bar to its true total. Coalesce rapid completions and cancel pending visuals on undo. Save rewards independently of animation completion. Pair success with one optional light haptic.
- Draw skill unlock paths over 300 ms. Use a short lid lift, glow and reward reveal for earned chests. Keep the level-up sequence under 1.5 seconds with Skip. Use two slow scenery layers and sparse ambient accents. Prayer remains free of companion effects, game sounds and confetti.
- Under sustained frame pressure, remove weather particles and glow first, then secondary parallax and interpolation, then switch to a lower evenly paced scene rate. Restore gradually after several stable seconds. Keep user actions and reminder delivery responsive throughout.

**Performance acceptance**

1. Write deterministic pacing tests for 60, 80, 90 and 120 Hz, dropped ticks, resume, mode changes and reduced motion. Verify 400 scene updates over ten simulated seconds at 120 Hz excluding the initial paint, allowing one update for boundary rounding. Verify no drift in timers or duplicate reward events.
2. On available physical phones run a profile build after warm-up. Record 30 seconds each of active Home motion, fast quest scrolling with completions, theme switching and a focus scene. Test one sustained five-minute session for increasing memory or thermal slowdown. Use Flutter frame timings and a separate timestamp counter for unique scene updates. Distinguish sampled scene rate, interpolated renders and actual display presentation. Do not infer visible FPS from ticker calls.
3. Report device, actual refresh rate, selected mode, measured scene rate, p95 inter-update gap, p95 UI and raster times and missed refresh deadlines in docs/performance.md. On compatible displays aim for 39–41 active scene updates per second and p95 gaps near 25 ms. Budget UI and raster work individually against the actual display refresh interval, even when the scene updates less often. Report the fallback used where relevant. Profile bottlenecks, tune and repeat. Mark untested devices explicitly and include commands for reproducing tests. Never report a target as a measurement.

## 4. Build the product in working vertical slices

Use stable Flutter, null-safe Dart, Riverpod, go_router with stateful navigation branches, and Drift/SQLite with migrations. Check compatible package APIs against installed versions before coding. Prefer small feature modules with presentation, repositories and services, dependency injection and test doubles. Avoid a monolithic main.dart. Write through to local storage first. Store instants in UTC alongside IANA zone and wall-clock recurrence rules where appropriate. Use date-only local keys for daily logs. Handle midnight, travel, DST and process death.

### Onboarding and Home

Implement screens.pdf 1–8. Splash, welcome, walkthrough, companion, profile, optional Google sign-in, contextual notifications and prayer setup. Allow guest mode, manual city entry and later permission recovery. Ask for permissions only when needed. Save setup progress and skip onboarding after completion. Request no background location for ordinary use.

Five destinations in order are Home, Quests, Calendar, Prayer and Hero. Preserve each stack. Home follows themes.pdf p1. Include date-aware greeting, level, XP, streak, notification badge, illustrated companion scene with short contextual speech, next prayer countdown, daily totals, ordered top three priorities, next calendar events, hydration and training progress, quick-add. Make every visible action work and make Habits, Focus, Journal, Settings and Reports discoverable. Persist the last state.

### Prayer and reliable reminders come first

Follow themes.pdf p3 and screens.pdf 8, 15–16, 31, 35, 39. Use real coordinates, local date and the correct IANA time zone. Include Amman, Jordan as an offline manual option. Implement validated offline prayer calculations using a maintained library, selectable method, Asr rule, high-latitude handling, per-prayer minute offsets and optional Hijri adjustment. Confirm any Jordan preset against a reliable published timetable for several dates. If unverifiable, label the actual calculation method and provide editable offsets. Never hardcode the mockup's times or claim official agreement without evidence.

Display Fajr, sunrise for information only, Dhuhr, Asr, Maghrib and Isha, bilingual names, Hijri and Gregorian dates, city, next prayer and countdown including tomorrow's Fajr after Isha. Sunrise must never become the next obligatory prayer. Use calm changing skies and mosque silhouettes. Support private optional logs with no XP, streak penalty, competition or celebration. Calculate Qibla bearing from actual coordinates. Use sensor heading with accuracy and calibration feedback, true north correction when available and a numerical bearing fallback. Never freeze a fake compass.

Build one notification scheduler for prayers, quests, exercise, hydration, habits, focus and reflection. Use timezone-aware local notifications, deterministic per-occurrence IDs, separate channels/categories, per-prayer off/silent/sound and advance alerts, preview and test reminders. Quiet hours for habits must respect explicit prayer preferences. Use a user-supplied or licensed Adhan where supported, otherwise clearly offer a standard alert and optional in-app playback. Respect OS permissions, DND, audio duration and scheduling limits. Never promise background playback or exact timing where unsupported.

Maintain a bounded rolling schedule, reserve slots for prayer, expose the scheduled-through date and refill on launch, resume and supported background opportunities. Reconcile pending requests after edits, completions, changes of date, time zone, location, calculation settings, reboot and permission changes. Configure Android manifest receivers, exact alarm eligibility checks and fallback, and iOS capabilities as applicable. Explain degraded timing and offer Settings recovery. Avoid duplicate alerts. Route taps and actions to the correct item from foreground, background and cold start.

### Quests, calendar and accounts

Implement themes.pdf p2 and screens.pdf 9–14, 36–39. Create, edit, reorder, search, filter, archive, delete with confirmation, complete, undo and reschedule. Include daily, weekly, boss and done views, title, description, date/time, duration, priority, subtasks, recurrence, reminders, skill and per-task calendar toggle. Support editing one occurrence versus future series. Each occurrence has a stable ID. Completing one should not complete tomorrow. Support overdue and unscheduled items, drag rescheduling and a non-drag alternative.

Implement real day, week and month calendar navigation with overlap handling, all-day events, local prayer markers and distinguishable sources. Implement Google Calendar OAuth via supported mobile SDKs. Keep identity login separate from calendar consent. Request read access on demand, then appropriate write access only for optional export. Let users select calendars. Read external events, create/update/delete only app-owned events in a dedicated calendar and never modify unrelated events. Keep prayer markers local by default. Persist remote IDs, version metadata and sync cursors per account. Handle pagination, cancelled events, recurring exceptions, invalid cursors, token expiry, revocation and offline retries. Use an idempotent outbox with backoff and conflict UI. Prevent self-import duplicates. Provide manual refresh, automatic sync on resume, last successful sync, disconnect and cache isolation.

For optional account backup use Firebase Auth and Firestore with owner-only rules and emulator tests, or retain an existing compatible backend. Keep guest mode fully functional without cloud configuration. Offer explicit merge on login, restore and account deletion. Keep journal and prayer logs local by default and state backup scope honestly. No fabricated sync success. Never embed client secrets, service keys or private signing material. Provide configuration templates, platform IDs, OAuth redirect and signing setup, console steps and clear unavailable states if credentials are missing. Do not deploy rules or create external infrastructure without approval.

### Health, focus and personal growth

Implement screens.pdf 17–30 and themes.pdf 4–5. Hydration uses integer ml, configurable goal and glass size, 150/250/500 ml shortcuts, history, undo and waking-hour reminders. Training includes scheduled workouts, walks, duration, rest days, history and reminders. Habits support custom units, targets, schedules and logs. Focus includes 25/5/15 presets and custom intervals, room selection, linked quest, pause, resume, cancel and session history. Persist deadlines and paused remaining time so backgrounding or restarting never resets the timer or awards duplicate XP.

Quest difficulty defaults are Easy 10, Normal 25, Hard 50, Epic 100 and Legendary 250 XP. Award 20 Focus XP per completed focus session. Build a transactional reward ledger with unique source and occurrence IDs. Undo reverses the net award. Prevent repeat taps or sync replay from duplicating rewards. Show Strength, Intelligence, Focus, Discipline, Creativity, Vitality and Social. Define a single tested progression table for levels, ranks E through SSS and Legendary, skill nodes, titles, badges, unlock criteria and cosmetic rewards. Keep thresholds configurable. No XP loss for rest or missed days. Use real earned progress in charts, daily summary, weekly statistics and achievements.

Implement inventory, sticker collection, backgrounds, cosmetic accessories, skill tree, level-up and rank-up flows. Use actual art and functional rewards. Keep all 19 functional poses available regardless of collectible status. Derive sticker thumbnails from available poses and use feasible overlays for cosmetics. Never display nonexistent assets as owned. Include journal mood, saved notes, reflection, and an action to turn tomorrow's priority into a quest.

### Settings and device integration

Implement screens.pdf 31–39. Notification inbox, read/clear, profile, companion, theme, language, permissions, data export, explicit deletion safeguards, offline/loading/error/empty states. Build native Android and iOS home widgets matching page 34 using platform-supported mechanisms, shared snapshots and deep links. Include next prayer, daily progress, streak and water. Inspect page 34 and follow its exact designs where these differ. Use real OS notification layouts for page 35, with private previews and supported quick actions. Document signing, app groups, device limitations and refresh behavior. Do not simulate phone features with static in-app pictures.

## 5. Verify before reporting success

Run formatting, dependency resolution, necessary code generation, flutter analyze, flutter test and integration tests. Fix failures and repeat. Build a debug APK and, on macOS, an unsigned iOS build or simulator build. Run on available test devices. Do not claim a build, installation or real-device check without evidence. Provide exact Android and iPhone launch/signing instructions for this project. Do not uninstall an existing app or wipe user data.

Required checks
- Asset coverage, all 19 resolver states, eight companion switches and five themes. Compare Flutter screenshots to the corresponding PDF pages. Test at 360×800, 390×844 and a larger phone, Arabic RTL and large text. Fix overflow, clipped hair and invisible text.
- Fresh guest install offline → create a recurring quest → set reminder → force close and reopen → complete → undo → verify persistence, next occurrence, XP, notification cancellation and widget updates.
- Test Amman date rollover, sunrise exclusion, tomorrow's Fajr, time adjustments, denied permissions, DST travel, alarm fallback, scheduler capacity and no duplicate requests. Provide a physical phone checklist for locked-screen and reboot delivery.
- Test focus recovery, water undo, rest days, weekly boundaries, calendar offline queue, conflicts, expired credentials, duplicate prevention, sign-out and cross-account isolation. Verify unavailable integrations remain visibly disconnected.
- Check every route, button, back action and deep link. Run with real services only when credentials are supplied. Use deterministic fakes solely for tests and clearly marked demo builds.

Deliver source, asset importer, generated assets, setup README, docs/coverage.md, test results, screenshot comparisons, configuration checklist and build locations. Report completed features, actual commands and outcomes, remaining limitations and the shortest installation path. If any external credential or platform is missing, keep implementing everything else and identify precisely what remains unverified. Do not finish after a plan or scaffold.
