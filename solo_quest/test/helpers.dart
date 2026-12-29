import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:solo_quest/data/db.dart';
import 'package:solo_quest/data/repo.dart';
import 'package:solo_quest/data/settings.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

tz.Location get amman => tz.getLocation('Asia/Amman');

class World {
  World([String zone = 'Asia/Amman', DateTime? start]) : zone = tz.getLocation(zone), now = start ?? DateTime.utc(2026, 12, 28, 8, 5);
  tz.Location zone;
  DateTime now;
  final db = AppDb(NativeDatabase.memory());
  late final repo = Repo(db, () => now, () => zone);
  void pass(Duration d) => now = now.add(d);
  Future<AppSettings> settings() => AppSettings.load(db);
  Future<void> put(Map<String, Object?> v) async => (await settings()).put(v).save(db);
  Future<int> xp() async => (await db.select(db.rewards).get()).fold<int>(0, (a, r) => a + r.xp);
}

void initZones() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tzdata.initializeTimeZones();
}

const place = {'name': 'Amman, Jordan', 'lat': 31.9539, 'lng': 35.9106, 'zone': 'Asia/Amman', 'auto': false};
