import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import '../data/db.dart';

/// Where backups live. Firestore in the app, a map in tests.
abstract class BackupStore {
  Future<Map<String, String>> read();
  Future<void> write(Map<String, String> chunks);
  Future<void> delete();
}

/// `users/{uid}/backup/{chunk}`; firestore.rules lets only the owner in.
class FirestoreStore implements BackupStore {
  FirestoreStore(this.uid);
  final String uid;
  CollectionReference<Map<String, dynamic>> get _c => FirebaseFirestore.instance.collection('users').doc(uid).collection('backup');

  @override
  Future<Map<String, String>> read() async => {for (final d in (await _c.get(const GetOptions(source: Source.server))).docs) d.id: d.data()['json'] as String};

  @override
  Future<void> write(Map<String, String> chunks) async {
    final old = await read();
    for (final e in chunks.entries) {
      if (old[e.key] != e.value) await _c.doc(e.key).set({'json': e.value, 'at': FieldValue.serverTimestamp()});
    }
    for (final k in old.keys.where((k) => !chunks.containsKey(k))) {
      await _c.doc(k).delete();
    }
  }

  @override
  Future<void> delete() async {
    for (final d in (await _c.get(const GetOptions(source: Source.server))).docs) {
      await d.reference.delete();
    }
  }
}

/// A file made by "Export my data", read back in.
class FileCopy implements BackupStore {
  FileCopy(this.json);
  final String json;

  @override
  Future<Map<String, String>> read() async {
    final j = jsonDecode(json);
    if (j is! Map || j['app'] != 'solo_quest') throw const FormatException('not a Solo Quest file');
    return {
      for (final e in j.entries)
        if (e.value is List && e.value.isNotEmpty) '${e.key}.0': jsonEncode(e.value),
    };
  }

  @override
  Future<void> write(Map<String, String> chunks) => throw UnsupportedError('read only');
  @override
  Future<void> delete() => throw UnsupportedError('read only');
}

/// Backs up progress and plans. Journal, prayer log, notifications, location
/// and calendar data always stay on the phone.
class Backup {
  Backup(this.db, this.store);
  final AppDb db;
  final BackupStore store;
  static const _rowsPerChunk = 500;

  List<TableInfo> get _tables => [db.quests, db.subtasks, db.occurrences, db.rewards, db.waterLogs, db.workouts, db.workoutLogs, db.habits, db.habitLogs, db.sessions, db.unlocks];

  Future<void> upload() async {
    final out = <String, String>{};
    for (final t in _tables) {
      final rows = [for (final r in await db.select(t).get()) (r as DataClass).toJson()];
      for (var i = 0; i * _rowsPerChunk < rows.length; i++) {
        out['${t.actualTableName}.$i'] = jsonEncode(rows.skip(i * _rowsPerChunk).take(_rowsPerChunk).toList());
      }
    }
    await store.write(out);
  }

  Future<bool> exists() async => (await store.read()).isNotEmpty;

  /// Adds the backup to what is on this phone. Nothing local is dropped: for a
  /// quest edited on both sides the later edit wins, elsewhere local wins.
  Future<void> merge() async {
    final chunks = await store.read();
    List<Map<String, dynamic>> rows(TableInfo t) => [
      for (final e in chunks.entries)
        if (e.key.split('.').first == t.actualTableName) ...(jsonDecode(e.value) as List).cast<Map<String, dynamic>>(),
    ];
    await db.transaction(() async {
      for (final r in rows(db.quests)) {
        final q = Quest.fromJson(r);
        final mine = await (db.select(db.quests)..where((x) => x.id.equals(q.id))).getSingleOrNull();
        if (mine == null || q.updatedAt > mine.updatedAt) await db.into(db.quests).insertOnConflictUpdate(q.toCompanion(false));
      }
      Future<void> add<T extends Table, D>(TableInfo<T, D> t, Insertable<D> Function(Map<String, dynamic>) f) async {
        for (final r in rows(t)) {
          await db.into(t).insert(f(r), mode: InsertMode.insertOrIgnore);
        }
      }

      await add(db.subtasks, Subtask.fromJson);
      await add(db.habits, Habit.fromJson);
      await add(db.workouts, Workout.fromJson);
      await add(db.occurrences, Occurrence.fromJson);
      await add(db.workoutLogs, WorkoutLog.fromJson);
      await add(db.habitLogs, HabitLog.fromJson);
      await add(db.sessions, Session.fromJson);
      await add(db.unlocks, Unlock.fromJson);
      // Only a file holds these two; they are never sent to Google.
      await add(db.prayerLogs, PrayerLog.fromJson);
      for (final r in rows(db.journal)) {
        final e = JournalEntry.fromJson(r), mine = await (db.select(db.journal)..where((x) => x.day.equals(e.day))).getSingleOrNull();
        if (mine == null || e.updatedAt > mine.updatedAt) await db.into(db.journal).insertOnConflictUpdate(e.toCompanion(false));
      }
      // Auto ids differ between phones: (source, turn) and (at, ml) identify.
      await add(db.rewards, (r) => Reward.fromJson(r).toCompanion(true).copyWith(seq: const Value.absent()));
      final have = {for (final w in await db.select(db.waterLogs).get()) (w.at, w.ml)};
      for (final r in rows(db.waterLogs)) {
        final w = WaterLog.fromJson(r);
        if (have.add((w.at, w.ml))) {
          await db.into(db.waterLogs).insert(WaterLogsCompanion.insert(ml: w.ml, day: w.day, at: w.at));
        }
      }
    });
  }
}
