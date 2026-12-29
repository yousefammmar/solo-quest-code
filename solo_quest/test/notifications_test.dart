import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/data/repo.dart';
import 'package:solo_quest/domain/prayer.dart';
import 'package:solo_quest/domain/quests.dart';
import 'package:solo_quest/domain/recurrence.dart';
import 'package:solo_quest/l10n/app_localizations.dart';
import 'package:solo_quest/services/notifications.dart';
import 'package:solo_quest/services/planner.dart';
import 'package:timezone/timezone.dart' as tz;

import 'helpers.dart';

final en = lookupAppLocalizations(const Locale('en'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initZones);
  late World w;
  setUp(() async {
    w = World();
    await w.put({'place': place});
  });
  tearDown(() => w.db.close());

  test('ids are stable and distinct', () {
    expect(stableId('prayer:2026-12-28:fajr'), stableId('prayer:2026-12-28:fajr'));
    final keys = [for (var d = 0; d < 400; d++) for (final p in obligatory) for (final e in ['', ':early']) 'prayer:$d:$p$e'];
    expect(keys.map(stableId).toSet(), hasLength(keys.length));
    expect(keys.map(stableId).every((i) => i >= 0 && i <= 0x7fffffff), isTrue);
  });

  test('iOS capacity is respected and prayers are never squeezed out', () async {
    for (var i = 0; i < 80; i++) {
      await w.repo.saveQuest(QuestDraft(id: 'q$i', title: 'Q$i', day: '2026-12-28', minute: 720 + i, reminder: 5, recurrence: const Recurrence(Freq.daily)));
    }
    final s = await w.settings();
    final quests = expand(quests: await w.db.select(w.db.quests).get(), rows: const [], steps: const [], from: '2026-12-28', to: '2027-01-07');
    final p = planNotifications(PlanInput(now: w.now, zone: w.zone, settings: s, l: en, quests: quests, horizonDays: 10, capacity: 62, prayerSlots: 36));
    expect(p.items.length, lessThanOrEqualTo(62));
    expect(p.items.where((x) => x.kind.startsWith('prayer')).length, 36);
    expect(p.items.where((x) => x.kind == 'renew'), hasLength(1));
    expect(p.items.every((x) => x.at.isAfter(w.now)), isTrue);
    expect(p.items.map((x) => x.id).toSet(), hasLength(p.items.length));
  });

  test('prayer alerts follow the place across a clock change', () async {
    await w.put({
      'place': {'name': 'New York, USA', 'lat': 40.7128, 'lng': -74.006, 'zone': 'America/New_York', 'auto': false},
    });
    final s = await w.settings(), zone = tz.getLocation('America/New_York');
    final p = planNotifications(PlanInput(now: DateTime.utc(2026, 3, 6, 12), zone: zone, settings: s, l: en, horizonDays: 5));
    final fajr = [for (final x in p.items) if (x.kind == 'prayer' && x.key.endsWith('fajr')) x.at];
    expect(fajr.first.timeZoneOffset, const Duration(hours: -5));
    expect(fajr.last.timeZoneOffset, const Duration(hours: -4));
    for (final t in fajr) {
      expect(t.millisecondsSinceEpoch, prayerTimes(s.prayer!, '2026-03-${t.day.toString().padLeft(2, '0')}')['fajr']!.millisecondsSinceEpoch);
    }
  });

  test('off, silent and early choices are per prayer', () async {
    await w.put({'alert.fajr': 'off', 'alert.isha': 'silent', 'advance.dhuhr': 10});
    final p = planNotifications(PlanInput(now: w.now, zone: w.zone, settings: await w.settings(), l: en, horizonDays: 2)).items;
    expect(p.where((x) => x.key.contains('fajr')), isEmpty);
    expect(p.where((x) => x.key.contains('isha')).every((x) => x.silent), isTrue);
    final d = p.firstWhere((x) => x.key.endsWith('dhuhr')), e = p.firstWhere((x) => x.key.endsWith('dhuhr:early'));
    expect(d.at.difference(e.at), const Duration(minutes: 10));
  });

  test('quiet hours mute water but never prayer', () async {
    await w.put({'remindWater': true, 'waterFrom': 480, 'waterTo': 1380, 'waterEvery': 60, 'quiet': true, 'quietFrom': 1080, 'quietTo': 420});
    final p = planNotifications(PlanInput(now: w.now, zone: w.zone, settings: await w.settings(), l: en, horizonDays: 1)).items;
    expect(p.where((x) => x.kind == 'water' && x.at.hour >= 18), isEmpty);
    expect(p.where((x) => x.kind == 'water'), isNotEmpty);
    expect(p.where((x) => x.kind == 'prayer' && x.at.hour >= 18), isNotEmpty);
  });

  test('reconciling twice schedules nothing twice', () async {
    final port = SilentPort(), s = Scheduler(w.db, port, () => w.now, () => w.zone);
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28', minute: 900, reminder: 15));
    await s.reconcile();
    final n = port.calls, ids = port.queue.keys.toSet();
    expect(ids, contains(stableId('quest:q@once')));
    await s.reconcile();
    await Future.wait([s.reconcile(), s.reconcile(), s.reconcile()]);
    expect(port.calls, n);
    expect(port.queue.keys.toSet(), ids);
  });

  test('done, moved, deleted and re-timed quests fix the queue', () async {
    final port = SilentPort(), s = Scheduler(w.db, port, () => w.now, () => w.zone), id = stableId('quest:q@once');
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28', minute: 900, reminder: 15));
    await s.reconcile();
    expect((port.queue[id]!.at.hour, port.queue[id]!.at.minute), (14, 45));
    await w.repo.reschedule((await w.repo.view('q@once'))!, '2026-12-28', 960);
    await s.reconcile();
    expect((port.queue[id]!.at.hour, port.queue[id]!.at.minute), (15, 45));
    await w.repo.complete((await w.repo.view('q@once'))!);
    await s.reconcile();
    expect(port.queue.containsKey(id), isFalse);
    await w.repo.undo((await w.repo.view('q@once'))!);
    await s.reconcile();
    expect(port.queue.containsKey(id), isTrue);
    await w.repo.deleteQuest('q');
    await s.reconcile();
    expect(port.queue.containsKey(id), isFalse);
  });

  test('travelling moves quest alerts to the new local time, prayers stay at the place', () async {
    final port = SilentPort(), s = Scheduler(w.db, port, () => w.now, () => w.zone);
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28', minute: 1200, reminder: 0));
    await s.reconcile();
    final q = port.queue[stableId('quest:q@once')]!.ms, isha = port.queue[stableId('prayer:2026-12-28:isha')]!.ms;
    w.zone = tz.getLocation('Europe/London');
    await s.reconcile();
    expect(port.queue[stableId('quest:q@once')]!.ms - q, const Duration(hours: 3).inMilliseconds);
    expect(port.queue[stableId('prayer:2026-12-28:isha')]!.ms, isha);
  });

  test('without permission nothing is queued, and it returns when allowed', () async {
    final port = SilentPort()..allowed = Permission.denied, s = Scheduler(w.db, port, () => w.now, () => w.zone);
    await s.reconcile();
    expect(port.queue, isEmpty);
    port.allowed = Permission.granted;
    await s.reconcile();
    expect(port.queue, isNotEmpty);
  });

  test('delivered alerts reach the inbox once', () async {
    final port = SilentPort(), s = Scheduler(w.db, port, () => w.now, () => w.zone);
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28', minute: 700, reminder: 0));
    await s.reconcile();
    w.pass(const Duration(hours: 2));
    await s.reconcile();
    await s.reconcile();
    final rows = await w.db.select(w.db.inbox).get();
    expect(rows.where((r) => r.kind == 'quest'), hasLength(1));
  });

  test('notification buttons: done twice pays once, snooze and water work', () async {
    await w.repo.saveQuest(QuestDraft(id: 'q', title: 'A', day: '2026-12-28', minute: 900));
    for (var i = 0; i < 2; i++) {
      await applyAction(w.db, () => w.now, 'done', {'o': 'q@once'});
    }
    expect(await w.xp(), 25);
    await applyAction(w.db, () => w.now, 'water', {});
    expect(await w.db.select(w.db.waterLogs).get(), hasLength(1));
    await applyAction(w.db, () => w.now, 'done', {'o': 'gone@once'});
  });

  test('water stops for today once the goal is met', () async {
    await w.put({'remindWater': true});
    final s = await w.settings();
    List<Planned> plan(int ml) => planNotifications(PlanInput(now: w.now, zone: w.zone, settings: s, l: en, waterToday: ml, horizonDays: 2)).items.where((x) => x.kind == 'water').toList();
    expect(plan(0).any((x) => x.at.day == 28), isTrue);
    expect(plan(s.waterGoal).any((x) => x.at.day == 28), isFalse);
    expect(plan(s.waterGoal), isNotEmpty);
  });
}
