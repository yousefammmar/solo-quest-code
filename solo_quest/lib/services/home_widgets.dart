import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';
import '../core/platform.dart';
import '../data/db.dart';
import '../data/repo.dart';
import '../data/settings.dart';
import '../domain/prayer.dart';
import '../domain/progress.dart';
import '../domain/quests.dart';
import '../l10n/app_localizations.dart';
import '../l10n/names.dart';
import 'notifications.dart';

const appGroup = 'group.com.soloquestapp.soloquest';

/// Android provider class, iOS widget kind.
const widgetKinds = ['NextPrayerWidget', 'StreakWidget', 'TodayWidget', 'WaterWidget'];

/// What the native widgets show. They receive finished strings plus a few
/// days of prayer times, so they stay right while the app is closed.
Map<String, Object?> widgetSnapshot({
  required AppSettings s,
  required AppLocalizations l,
  required DateTime now,
  required String today,
  required List<QuestView> quests,
  required int water,
  required int streak,
}) {
  final cfg = s.prayer, prayers = <Map<String, Object?>>[];
  if (cfg != null) {
    final start = localDay(now, cfg.zone);
    for (var d = -1; d < 7; d++) {
      final t = prayerTimes(cfg, addDays(start, d));
      for (final p in obligatory) {
        if (t[p]!.isAfter(now)) prayers.add({'n': prayerName(l, p), 'c': hhmm(minuteOf(t[p]!)), 't': t[p]!.millisecondsSinceEpoch});
      }
    }
  }
  final done = quests.where((q) => q.done).length;
  String litres(int ml) => (ml / 1000).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  return {
    'day': today,
    'rtl': l.localeName == 'ar',
    'prayerLabel': l.nextPrayer,
    'prayerEmpty': l.setLocation,
    'prayers': jsonEncode(prayers),
    'streakText': l.streakDays(streak),
    'todayText': '${l.today} · ${l.countOf(done, quests.length)}',
    'newDayText': l.newDay,
    'emptyText': l.noQuestsYet,
    'items': jsonEncode([
      for (final q in quests.where((q) => !q.done).take(3)) '${q.minute == null ? '' : '${hhmm(q.minute!)} '}${q.title}',
    ]),
    'waterText': l.waterOf(litres(water), litres(s.waterGoal)),
    'waterZero': l.waterOf('0', litres(s.waterGoal)),
    'waterPct': s.waterGoal == 0 ? 0 : (water * 100 ~/ s.waterGoal).clamp(0, 100),
    'glass': s.glass,
    'addLabel': l.addGlass,
  };
}

/// Reads everything from the database, so the app and the background
/// isolates publish exactly the same picture.
Future<(Map<String, Object?>, String)> snapshotFromDb(AppDb db, Clock clock, tz.Location zone) async {
  final s = await AppSettings.load(db), now = clock(), today = localDay(now, zone);
  final water = await (db.select(db.waterLogs)..where((w) => w.day.equals(today))).get();
  final data = widgetSnapshot(
    s: s,
    l: lookupAppLocalizations(Locale(s.locale ?? deviceLanguage())),
    now: now,
    today: today,
    quests: expand(
      quests: await db.select(db.quests).get(),
      rows: await db.select(db.occurrences).get(),
      steps: const [],
      from: today,
      to: today,
    ).where((q) => q.quest.kind == 'daily').toList(),
    water: water.fold(0, (a, w) => a + w.ml),
    streak: Stats(
      today: today,
      rewards: await db.select(db.rewards).get(),
      workouts: await db.select(db.workoutLogs).get(),
      quests: const [],
      sessions: const [],
      water: const [],
      habits: const [],
      journal: 0,
      waterGoal: s.waterGoal,
    ).streak,
  );
  return (data, s.companion);
}

/// The + on the Android water widget. Runs without opening the app.
@pragma('vm:entry-point')
Future<void> onWidgetAction(Uri? uri) async {
  if (uri?.host != 'water') return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await initZone();
  final db = AppDb();
  try {
    await Repo(db, DateTime.now, () => tz.local).addWater((await AppSettings.load(db)).glass);
    await HomeWidgets().push(db, DateTime.now, tz.local);
  } finally {
    await db.close();
  }
}

class HomeWidgets {
  String? _last, _companion;

  Future<void> push(AppDb db, Clock clock, tz.Location zone) async {
    final (data, companion) = await snapshotFromDb(db, clock, zone);
    final key = jsonEncode(data);
    if (key == _last && companion == _companion) return;
    if (isIOS) await HomeWidget.setAppGroupId(appGroup);
    if (companion != _companion) {
      for (final (id, pose) in const [('poseStreak', 'happy'), ('poseToday', 'holding_checklist'), ('poseWater', 'holding_bottle')]) {
        final d = await rootBundle.load('assets/companions/$companion/$pose.png');
        await HomeWidget.saveFile(id, d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes), extension: 'png');
      }
    }
    for (final e in data.entries) {
      await HomeWidget.saveWidgetData(e.key, e.value);
    }
    for (final w in widgetKinds) {
      await HomeWidget.updateWidget(androidName: w, iOSName: w);
    }
    if (isAndroid) {
      // Move to the next prayer, and to a new day, without opening the app.
      final times = [
        for (final p in (jsonDecode(data['prayers']! as String) as List).take(20))
          DateTime.fromMillisecondsSinceEpoch((p as Map)['t'] as int).add(const Duration(seconds: 2)),
      ];
      final n = DateTime.now(), midnight = DateTime(n.year, n.month, n.day + 1, 0, 0, 5);
      if (times.isNotEmpty) await HomeWidget.scheduleWidgetUpdates(times, androidName: widgetKinds[0]);
      for (final w in widgetKinds.skip(1)) {
        await HomeWidget.scheduleWidgetUpdates([midnight], androidName: w);
      }
    }
    _last = key;
    _companion = companion;
  }
}
