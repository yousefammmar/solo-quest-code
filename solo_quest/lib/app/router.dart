import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar.dart';
import '../features/dev.dart';
import '../features/emails.dart';
import '../features/focus.dart';
import '../features/google_page.dart';
import '../features/health.dart';
import '../features/hero.dart';
import '../features/home.dart';
import '../features/onboarding.dart';
import '../features/prayer.dart';
import '../features/quests.dart';
import '../features/reports.dart';
import '../features/settings.dart';
import 'shell.dart';

const devTools = bool.fromEnvironment('dart.vm.product') == false;

GoRouter buildRouter({required bool onboarded, String? initial}) {
  final root = GlobalKey<NavigatorState>(debugLabel: 'root');
  GoRoute top(String path, Widget Function(GoRouterState) page, {List<RouteBase> routes = const []}) =>
      GoRoute(path: path, parentNavigatorKey: root, builder: (_, s) => page(s), routes: routes);
  GoRoute inner(String path, Widget page) => GoRoute(path: path, builder: (_, _) => page);
  StatefulShellBranch branch(String path, Widget Function(GoRouterState) page, [List<RouteBase> routes = const []]) => StatefulShellBranch(
    routes: [GoRoute(path: path, pageBuilder: (_, s) => NoTransitionPage(key: ValueKey(path), child: page(s)), routes: routes)],
  );

  return GoRouter(
    navigatorKey: root,
    initialLocation: initial ?? (onboarded ? '/home' : '/welcome'),
    // A stale link lands on Home instead of an error page.
    onException: (_, _, r) => r.go('/home'),
    routes: [
      top('/welcome', (_) => const OnboardingPage()),
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: root,
        builder: (_, _, nav) => Shell(nav),
        branches: [
          branch('/home', (_) => const HomePage()),
          branch('/quests', (_) => const QuestsPage(), [top('view/:id', (s) => QuestDetailPage(s.pathParameters['id']!))]),
          branch('/calendar', (s) => CalendarPage(day: s.uri.queryParameters['day'], view: s.uri.queryParameters['view'])),
          branch('/prayer', (_) => const PrayerPage(), [inner('qibla', const QiblaPage()), inner('reminders', const PrayerRemindersPage())]),
          branch('/hero', (s) => HeroPage(key: ValueKey(s.uri.queryParameters['tab']), collection: s.uri.queryParameters['tab'] == 'collection'), [
            inner('character', const CharacterPage()),
            inner('skills', const SkillTreePage()),
            inner('inventory', const InventoryPage()),
            inner('achievements', const AchievementsPage()),
            inner('weekly', const WeeklyPage()),
          ]),
        ],
      ),
      top('/water', (_) => const WaterPage()),
      top('/training', (_) => const TrainingPage()),
      top('/habits', (_) => const HabitsPage()),
      top('/focus', (s) => FocusPage(quest: s.uri.queryParameters['quest']), routes: [top('full', (_) => const FocusPage(full: true))]),
      top('/journal', (s) => JournalPage(key: ValueKey(s.uri.queryParameters['day']), day: s.uri.queryParameters['day'])),
      top('/reflection', (_) => const ReflectionPage()),
      top('/summary', (_) => const SummaryPage()),
      top('/notifications', (_) => const InboxPage()),
      top('/settings', (_) => const SettingsPage()),
      top('/profile', (_) => const ProfilePage()),
      top('/companion', (_) => const CompanionPage()),
      top('/theme', (_) => const ThemePage()),
      top('/notification-settings', (_) => const NotificationSettingsPage()),
      top('/reminders-off', (_) => const RemindersOffPage()),
      top('/place', (_) => const PlacePage()),
      top('/google', (_) => const GooglePage()),
      top('/sync-error', (_) => const SyncErrorPage()),
      top('/widgets', (_) => const WidgetsPage()),
      top('/backup', (_) => const BackupPage()),
      top('/emails', (_) => const EmailsPage()),
      top('/delete', (_) => const DeletePage()),
      top('/level-up', (_) => const LevelUpPage()),
      top('/rank-up', (s) => RankUpPage(from: s.uri.queryParameters['from'] ?? 'E', to: s.uri.queryParameters['to'] ?? 'D')),
      if (devTools) ...[top('/dev/gallery', (_) => const GalleryPage()), top('/dev/performance', (_) => const PerformancePage())],
    ],
  );
}
