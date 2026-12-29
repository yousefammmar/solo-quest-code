import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show TableInfo;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/data/db.dart';
import 'package:solo_quest/data/repo.dart';
import 'package:solo_quest/data/settings.dart';
import 'package:solo_quest/domain/quests.dart';
import 'package:solo_quest/domain/recurrence.dart';
import 'package:solo_quest/l10n/app_localizations.dart';
import 'package:solo_quest/services/home_widgets.dart';
import 'package:solo_quest/services/notifications.dart';
import 'package:solo_quest/services/planner.dart';

import 'helpers.dart';

/// Fresh install, repeating quest with a reminder, force close, reopen,
/// complete, undo. The database is a real file; the phone's alert queue
/// survives the close, as it does on a device.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initZones);

  test('a repeating quest survives a force close and stays consistent', () async {
    final dir = Directory.systemTemp.createTempSync('solo_quest_test'), file = File('${dir.path}/app.sqlite');
    addTearDown(() => dir.deleteSync(recursive: true));
    final phone = SilentPort();
    var now = DateTime.utc(2026, 12, 28, 8);
    DateTime clock() => now;

    var db = AppDb(NativeDatabase(file));
    expect((await AppSettings.load(db)).onboarded, isFalse);
    for (final t in <TableInfo>[db.quests, db.rewards, db.habits, db.waterLogs]) {
      expect(await db.select(t).get(), isEmpty, reason: 'a new install starts empty');
    }
    await const AppSettings({'onboarded': true, 'name': 'Guest'}).save(db);
    await Repo(db, clock, () => amman).saveQuest(QuestDraft(id: 'read', title: 'Read', day: '2026-12-28', minute: 1200, reminder: 15, recurrence: const Recurrence(Freq.daily)));
    await Scheduler(db, phone, clock, () => amman).reconcile();
    final tonight = stableId('quest:read@2026-12-28'), tomorrow = stableId('quest:read@2026-12-29');
    expect(phone.queue.keys, containsAll([tonight, tomorrow]));
    await db.close();

    now = now.add(const Duration(hours: 2));
    db = AppDb(NativeDatabase(file));
    addTearDown(() => db.close());
    final repo = Repo(db, clock, () => amman), scheduler = Scheduler(db, phone, clock, () => amman);
    expect((await AppSettings.load(db)).onboarded, isTrue);

    Future<QuestView> today() async => (await repo.view('read@2026-12-28'))!;
    Future<int> xp() async => (await db.select(db.rewards).get()).fold<int>(0, (a, r) => a + r.xp);
    Future<Map<String, Object?>> widgets() async => (await snapshotFromDb(db, clock, amman)).$1;
    expect(jsonDecode((await widgets())['items']! as String), ['20:00 Read']);

    await repo.complete(await today());
    await scheduler.reconcile();
    expect(await xp(), 25);
    expect(phone.queue.keys, isNot(contains(tonight)));
    expect(phone.queue.keys, contains(tomorrow));
    expect((await repo.view('read@2026-12-29'))!.done, isFalse);
    expect(jsonDecode((await widgets())['items']! as String), isEmpty);

    await repo.undo(await today());
    await scheduler.reconcile();
    expect(await xp(), 0);
    expect((await today()).done, isFalse);
    expect(phone.queue.keys, contains(tonight));
    expect((await widgets())['todayText'], contains(lookupAppLocalizations(const Locale('en')).countOf(0, 1)));
  });
}
