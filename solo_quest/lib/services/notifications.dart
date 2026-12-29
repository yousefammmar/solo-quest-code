import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart' show ComparableExpr, InsertMode, StringExpressionOperators, Value;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';
import '../core/platform.dart';
import '../data/db.dart';
import '../data/repo.dart';
import '../data/settings.dart';
import '../domain/quests.dart';
import '../l10n/app_localizations.dart';
import 'home_widgets.dart';
import 'planner.dart';

enum Permission { granted, denied, unknown }

/// The operating system side. Tests use an in-memory fake.
abstract class NotificationPort {
  Future<Set<int>> pending();
  Future<void> schedule(Planned p, {required bool exact, required AppSettings settings});
  Future<void> cancel(int id);
  Future<Permission> permission();
  Future<bool> exactAllowed();
  Future<bool> request();
  Future<void> requestExact();
  Future<void> test(String kind, String title, String body, {required AppSettings settings});
}

/// For demo builds and tests: accepts everything, delivers nothing.
class SilentPort implements NotificationPort {
  final queue = <int, Planned>{};
  Permission allowed = Permission.granted;
  bool exact = true;
  int calls = 0;
  @override
  Future<Set<int>> pending() async => queue.keys.toSet();
  @override
  Future<void> schedule(Planned p, {required bool exact, required AppSettings settings}) async {
    calls++;
    queue[p.id] = p;
  }

  @override
  Future<void> cancel(int id) async => queue.remove(id);
  @override
  Future<Permission> permission() async => allowed;
  @override
  Future<bool> exactAllowed() async => exact;
  @override
  Future<bool> request() async => allowed == Permission.granted;
  @override
  Future<void> requestExact() async {}
  @override
  Future<void> test(String kind, String title, String body, {required AppSettings settings}) async {}
}

Future<void> initZone() async {
  tzdata.initializeTimeZones();
  await refreshZone();
}

/// Returns true when the device moved to another zone.
Future<bool> refreshZone() async {
  final before = _zoneName;
  try {
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
    _zoneName = info.identifier;
  } catch (_) {
    // Unknown id: keep the previous zone, or UTC on first run.
  }
  return before != null && before != _zoneName;
}

String? _zoneName;

class LocalNotifications implements NotificationPort {
  final plugin = FlutterLocalNotificationsPlugin();

  static const _questCategory = 'quest', _waterCategory = 'water';

  Future<void> init({void Function(NotificationResponse)? onTap, AppLocalizations? l}) async {
    final t = l ?? lookupAppLocalizations(const Locale('en'));
    await plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_stat_quest'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            DarwinNotificationCategory(
              _questCategory,
              actions: [
                DarwinNotificationAction.plain('done', t.markDone),
                DarwinNotificationAction.plain('snooze', t.snooze),
              ],
            ),
            DarwinNotificationCategory(
              _waterCategory,
              actions: [DarwinNotificationAction.plain('water', t.addGlass)],
            ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: onTap,
      onDidReceiveBackgroundNotificationResponse: onBackgroundAction,
    );
  }

  Future<NotificationResponse?> launchResponse() async {
    final d = await plugin.getNotificationAppLaunchDetails();
    return (d?.didNotificationLaunchApp ?? false) ? d!.notificationResponse : null;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> request() async =>
      await _android?.requestNotificationsPermission() ??
      await _ios?.requestPermissions(alert: true, badge: true, sound: true) ??
      false;

  @override
  Future<void> requestExact() async => _android?.requestExactAlarmsPermission();

  @override
  Future<Permission> permission() async {
    if (_android != null) {
      return (await _android!.areNotificationsEnabled() ?? false) ? Permission.granted : Permission.denied;
    }
    final p = await _ios?.checkPermissions();
    if (p == null) return Permission.unknown;
    return p.isEnabled ? Permission.granted : Permission.denied;
  }

  @override
  Future<bool> exactAllowed() async => _android == null || (await _android!.canScheduleExactNotifications() ?? false);

  @override
  Future<Set<int>> pending() async => {for (final p in await plugin.pendingNotificationRequests()) p.id};

  @override
  Future<void> cancel(int id) => plugin.cancel(id: id);

  @override
  Future<void> schedule(Planned p, {required bool exact, required AppSettings settings}) async {
    await plugin.zonedSchedule(
      id: p.id,
      scheduledDate: p.at,
      title: p.title,
      body: p.body,
      payload: jsonEncode({'r': p.route, 'k': p.key, 'o': p.occurrence}),
      notificationDetails: await details(p.kind, silent: p.silent, settings: settings),
      androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> test(String kind, String title, String body, {required AppSettings settings}) async =>
      plugin.show(
        id: stableId('test:$kind'),
        title: title,
        body: body,
        payload: jsonEncode({'r': '/notifications', 'k': 'test:$kind'}),
        notificationDetails: await details(kind, silent: false, settings: settings),
      );

  /// Android locks a channel's sound at creation, so every variant is a channel.
  Future<NotificationDetails> details(String kind, {required bool silent, required AppSettings settings}) async {
    final l = lookupAppLocalizations(Locale(settings.locale ?? 'en'));
    final prayer = kind == 'prayer';
    final chime = prayer && settings.adhanSound != 'system';
    final pose = switch (kind) {
      'water' => 'holding_bottle',
      'quest' || 'exercise' || 'focus' => 'holding_clock',
      'reflection' || 'habit' => 'holding_checklist',
      _ => null, // prayer stays free of the companion
    };
    final picture = pose == null ? null : await _picture(settings.companion, pose);
    final name = switch (kind) {
      'prayer' || 'prayer_early' || 'renew' => l.channelPrayer,
      'water' => l.channelWater,
      'exercise' => l.channelTraining,
      'habit' => l.channelHabits,
      'focus' => l.channelFocus,
      'reflection' => l.channelReflection,
      _ => l.channelQuests,
    };
    return NotificationDetails(
      android: AndroidNotificationDetails(
        '$kind${chime ? '_chime' : ''}${silent ? '_silent' : ''}',
        silent ? '$name · ${l.silent}' : name,
        importance: silent ? Importance.low : (kind.startsWith('prayer') || kind == 'focus' ? Importance.high : Importance.defaultImportance),
        priority: silent ? Priority.low : Priority.high,
        playSound: !silent,
        enableVibration: !silent,
        sound: chime && !silent ? const RawResourceAndroidNotificationSound('soft_chime') : null,
        category: prayer ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.reminder,
        visibility: settings.privatePreviews ? NotificationVisibility.private : NotificationVisibility.public,
        color: const Color(0xFF8C74E8),
        largeIcon: picture == null ? null : FilePathAndroidBitmap(picture),
        actions: [
          if (kind == 'quest') ...[
            AndroidNotificationAction('done', l.markDone, cancelNotification: true),
            AndroidNotificationAction('snooze', l.snooze, cancelNotification: true),
          ],
          if (kind == 'water') AndroidNotificationAction('water', l.addGlass, cancelNotification: true),
        ],
      ),
      iOS: DarwinNotificationDetails(
        presentSound: !silent,
        sound: chime && !silent ? 'soft_chime.wav' : null,
        threadIdentifier: kind,
        categoryIdentifier: kind == 'quest' ? _questCategory : (kind == 'water' ? _waterCategory : null),
        interruptionLevel: silent ? InterruptionLevel.passive : InterruptionLevel.active,
        // iOS moves attachments away, so each alert gets its own copy.
        attachments: picture == null || !isIOS ? null : [DarwinNotificationAttachment(await _copy(picture))],
      ),
    );
  }

  static Future<String?> _picture(String companion, String pose) async {
    try {
      final f = File('${(await getApplicationSupportDirectory()).path}/notif/${companion}_$pose.png');
      if (!f.existsSync()) {
        final d = await rootBundle.load('assets/companions/$companion/$pose.png');
        await f.create(recursive: true);
        await f.writeAsBytes(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
      }
      return f.path;
    } catch (_) {
      return null; // a missing picture must never cost a reminder
    }
  }

  static int _n = 0;
  static Future<String> _copy(String path) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/notif')..createSync(recursive: true);
    return (await File(path).copy('${dir.path}/${DateTime.now().microsecondsSinceEpoch}_${_n++}.png')).path;
  }
}

/// Keeps the OS queue equal to the plan. One instance per isolate.
class Scheduler {
  Scheduler(this.db, this.port, this.clock, this.zone);
  final AppDb db;
  final NotificationPort port;
  final Clock clock;
  final tz.Location Function() zone;

  Future<void>? _running;
  bool _again = false;

  /// Coalesces bursts: at most one run plus one follow-up are ever queued.
  Future<void> reconcile() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = () async {
      try {
        do {
          _again = false;
          await _run();
        } while (_again);
      } finally {
        _running = null;
      }
    }();
  }

  Future<PlanInput> input() async {
    final s = await AppSettings.load(db), z = zone(), now = clock(), today = localDay(now, z);
    final horizon = isIOS ? 10 : 14;
    final water = await (db.select(db.waterLogs)..where((w) => w.day.equals(today))).get();
    final snoozed = await (db.select(db.settings)..where((x) => x.key.like('snooze:%'))).get();
    return PlanInput(
      now: now,
      zone: z,
      settings: s,
      l: lookupAppLocalizations(Locale(s.locale ?? deviceLanguage())),
      quests: expand(
        quests: await db.select(db.quests).get(),
        rows: await db.select(db.occurrences).get(),
        steps: const [],
        from: today,
        to: addDays(today, horizon),
      ),
      habits: await db.select(db.habits).get(),
      habitLogs: await (db.select(db.habitLogs)..where((h) => h.day.isBiggerOrEqualValue(today))).get(),
      workouts: await db.select(db.workouts).get(),
      workoutLogs: await (db.select(db.workoutLogs)..where((h) => h.day.isBiggerOrEqualValue(today))).get(),
      waterToday: water.fold(0, (a, w) => a + w.ml),
      session: await (db.select(db.sessions)
            ..where((x) => x.status.equals('running'))
            ..limit(1))
          .getSingleOrNull(),
      snoozed: {for (final x in snoozed) x.key.substring(7): int.parse(x.value)},
      horizonDays: horizon,
      // iOS keeps only the 64 soonest requests per app.
      capacity: isIOS ? 62 : 300,
      prayerSlots: isIOS ? 36 : 150,
    );
  }

  Future<void> _run() async {
    final i = await input();
    final old = await _saved();
    await _deliverToInbox(old, i.now);
    final allowed = await port.permission() == Permission.granted;
    final plan = allowed ? planNotifications(i) : Plan([], null);
    final want = {for (final p in plan.items) p.id: p};
    final have = await port.pending();
    final exact = await port.exactAllowed();
    for (final id in have.difference(want.keys.toSet())) {
      await port.cancel(id);
    }
    for (final p in want.values) {
      if (have.contains(p.id) && old['${p.id}']?['f'] == '${p.fingerprint}|$exact') continue;
      await port.schedule(p, exact: exact, settings: i.settings);
    }
    await db.setSetting(
      'scheduled',
      jsonEncode({for (final p in want.values) '${p.id}': p.toJson()..['f'] = '${p.fingerprint}|$exact'}),
    );
    await db.setSetting('scheduledThrough', '${plan.through?.millisecondsSinceEpoch ?? ''}');
    await db.setSetting('exact', '$exact');
  }

  Future<Map<String, dynamic>> _saved() async {
    final s = await db.setting('scheduled');
    return s == null ? {} : jsonDecode(s) as Map<String, dynamic>;
  }

  Future<void> _deliverToInbox(Map<String, dynamic> old, DateTime now) async {
    for (final e in old.values.cast<Map<String, dynamic>>()) {
      if ((e['at'] as int) > now.millisecondsSinceEpoch || e['kind'] == 'renew') continue;
      await db
          .into(db.inbox)
          .insert(
            InboxCompanion.insert(
              id: '${e['k']}#${e['at']}',
              kind: e['kind'] as String,
              title: e['t'] as String,
              body: e['b'] as String,
              route: e['r'] as String,
              at: e['at'] as int,
              read: const Value(false),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }
}

String deviceLanguage() => PlatformDispatcher.instance.locale.languageCode == 'ar' ? 'ar' : 'en';

/// Applies a notification button. Runs in the app or in a background isolate.
Future<void> applyAction(AppDb db, Clock clock, String? action, Map payload) async {
  final repo = Repo(db, clock, () => tz.local);
  switch (action) {
    case 'water':
      await repo.addWater((await AppSettings.load(db)).glass);
    case 'done':
      final v = await repo.view(payload['o'] as String? ?? '');
      if (v != null) await repo.complete(v);
    case 'snooze':
      if (payload['o'] == null) return;
      await db.setSetting('snooze:${payload['o']}', '${clock().add(const Duration(minutes: 10)).millisecondsSinceEpoch}');
  }
}

@pragma('vm:entry-point')
Future<void> onBackgroundAction(NotificationResponse r) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await initZone();
  final db = AppDb();
  try {
    await applyAction(db, DateTime.now, r.actionId, jsonDecode(r.payload ?? '{}') as Map);
    final port = LocalNotifications();
    await port.init();
    // A button press is also a chance to extend the rolling queue.
    await Scheduler(db, port, DateTime.now, () => tz.local).reconcile();
    await HomeWidgets().push(db, DateTime.now, tz.local);
  } finally {
    await db.close();
  }
}
