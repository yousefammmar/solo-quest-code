import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/dates.dart';
import '../domain/progress.dart';
import '../domain/quests.dart';
import '../domain/recurrence.dart';
import 'db.dart';

final _rnd = Random.secure();
String newId() => List.generate(16, (_) => _rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

/// How far an edit to a repeating quest reaches.
enum EditScope { one, future }

class QuestDraft {
  QuestDraft({
    this.id,
    this.title = '',
    this.description = '',
    this.kind = 'daily',
    this.day,
    this.minute,
    this.duration = 30,
    this.deadline,
    this.priority = 1,
    this.difficulty = 'normal',
    this.skill = 'discipline',
    this.recurrence,
    this.reminder,
    this.export = false,
    this.target = 1,
    List<(String?, String)>? steps,
  }) : steps = steps ?? [];

  factory QuestDraft.from(QuestView v) => QuestDraft(
    id: v.quest.id,
    title: v.title,
    description: v.description,
    kind: v.quest.kind,
    day: v.day,
    minute: v.minute,
    duration: v.quest.duration,
    deadline: v.quest.deadline,
    priority: v.quest.priority,
    difficulty: v.quest.difficulty,
    skill: v.quest.skill,
    recurrence: Recurrence.parse(v.quest.recurrence),
    reminder: v.quest.reminder,
    export: v.quest.exportCalendar,
    target: v.quest.target,
    steps: [for (final s in v.steps) (s.id, s.title)],
  );

  String? id, day, deadline;
  String title, description, kind, difficulty, skill;
  int? minute, reminder;
  int duration, priority, target;
  Recurrence? recurrence;
  bool export;
  List<(String?, String)> steps;
}

/// All writes. Rewards are saved in the same transaction as their cause, so
/// animations can be cancelled or never run without affecting progress.
class Repo {
  Repo(this.db, this.clock, this.zone);
  final AppDb db;
  final Clock clock;
  final tz.Location Function() zone;

  int get _now => clock().toUtc().millisecondsSinceEpoch;
  String get today => localDay(clock(), zone());

  // --- ledger ---------------------------------------------------------------

  Future<int> _balance(String source) async {
    final rows = await (db.select(db.rewards)..where((r) => r.source.equals(source))).get();
    return rows.fold<int>(0, (a, r) => a + r.xp);
  }

  /// Returns false when [source] already holds its award.
  Future<bool> award(String source, int xp, String skill, {String? day}) => db.transaction(() async {
    if (await _balance(source) != 0) return false;
    await _append(source, xp, skill, day ?? today);
    return true;
  });

  Future<void> revoke(String source) => db.transaction(() async {
    final rows = await (db.select(db.rewards)..where((r) => r.source.equals(source))).get();
    final net = rows.fold<int>(0, (a, r) => a + r.xp);
    if (net == 0) return;
    // Same day and skill as the award, so weekly charts stay truthful.
    final last = rows.lastWhere((r) => r.xp > 0);
    await _append(source, -net, last.skill, last.day);
  });

  Future<void> _append(String source, int xp, String skill, String day) async {
    final n = await (db.select(db.rewards)..where((r) => r.source.equals(source))).get();
    await db
        .into(db.rewards)
        .insert(
          RewardsCompanion.insert(source: source, turn: n.length, xp: xp, skill: skill, day: day, at: _now),
        );
  }

  // --- quests ---------------------------------------------------------------

  Future<String> saveQuest(QuestDraft d, {QuestView? editing, EditScope scope = EditScope.future}) =>
      db.transaction(() async {
        final title = d.title.trim();
        if (title.isEmpty) throw ArgumentError('A quest needs a name');
        // A repeat rule needs an anchor day.
        final day = d.recurrence != null || d.kind == 'weekly' ? d.day ?? today : d.day;

        if (editing != null && editing.repeats && scope == EditScope.one) {
          await _touch(
            editing,
            (c) => c.copyWith(
              title: Value(title),
              description: Value(d.description),
              movedDay: Value(d.day),
              movedMinute: Value(d.minute ?? -1),
            ),
          );
          return editing.quest.id;
        }

        var id = d.id ?? newId();
        if (editing != null && editing.repeats && editing.originalDay != editing.quest.day) {
          // Past occurrences keep the old series; a new one takes over from here.
          final old = Recurrence.parse(editing.quest.recurrence)!;
          await (db.update(db.quests)..where((q) => q.id.equals(editing.quest.id))).write(
            QuestsCompanion(
              recurrence: Value(old.endingOn(addDays(editing.originalDay, -1)).encode()),
              updatedAt: Value(_now),
            ),
          );
          await (db.delete(db.occurrences)..where(
                (o) =>
                    o.questId.equals(editing.quest.id) &
                    o.originalDay.isBiggerOrEqualValue(editing.originalDay) &
                    o.doneAt.isNull(),
              ))
              .go();
          id = newId();
          d.steps = [for (final s in d.steps) (null, s.$2)];
        }
        final prior = await (db.select(db.quests)..where((q) => q.id.equals(id))).getSingleOrNull();
        await db
            .into(db.quests)
            .insertOnConflictUpdate(
              QuestsCompanion.insert(
                id: id,
                title: title,
                description: Value(d.description),
                kind: Value(d.kind),
                day: Value(day),
                minute: Value(d.minute),
                duration: Value(d.duration),
                deadline: Value(d.deadline),
                priority: Value(d.priority),
                difficulty: Value(d.difficulty),
                skill: Value(d.skill),
                recurrence: Value(d.recurrence?.encode() ?? ''),
                reminder: Value(d.reminder),
                exportCalendar: Value(d.export),
                target: Value(d.target),
                sort: Value(prior?.sort ?? 0),
                zone: Value(zone().name),
                createdAt: prior?.createdAt ?? _now,
                updatedAt: _now,
              ),
            );
        // The form is now the truth for a one-off that had been moved.
        if (prior != null && !(editing?.repeats ?? false)) {
          await (db.update(db.occurrences)..where((o) => o.id.equals(occurrenceId(id, once)))).write(
            const OccurrencesCompanion(
              movedDay: Value(null),
              movedMinute: Value(null),
              title: Value(null),
              description: Value(null),
            ),
          );
        }
        final keep = <String>[];
        for (final (i, s) in d.steps.indexed) {
          if (s.$2.trim().isEmpty) continue;
          final sid = s.$1 ?? newId();
          keep.add(sid);
          await db
              .into(db.subtasks)
              .insertOnConflictUpdate(
                SubtasksCompanion.insert(id: sid, questId: id, title: s.$2.trim(), sort: Value(i)),
              );
        }
        await (db.delete(db.subtasks)..where((s) => s.questId.equals(id) & s.id.isNotIn(keep))).go();
        return id;
      });

  Future<Occurrence> _row(QuestView v) async =>
      await (db.select(db.occurrences)..where((o) => o.id.equals(v.id))).getSingleOrNull() ??
      Occurrence(
        id: v.id,
        questId: v.quest.id,
        originalDay: v.originalDay,
        progress: 0,
        skipped: false,
        stepsDone: '',
      );

  // toCompanion(false): a plain row drops its nulls and could never un-finish.
  Future<void> _touch(QuestView v, Occurrence Function(Occurrence) f) =>
      db.transaction(() async => db.into(db.occurrences).insertOnConflictUpdate(f(await _row(v)).toCompanion(false)));

  /// Adds one completion. Returns true when the occurrence just became done.
  Future<bool> complete(QuestView v) => db.transaction(() async {
    final row = await _row(v);
    if (row.doneAt != null) return false;
    final n = row.progress + 1;
    final done = n >= v.quest.target;
    await db
        .into(db.occurrences)
        .insertOnConflictUpdate(
          row.copyWith(
            progress: n,
            doneAt: Value(done ? _now : null),
            doneDay: Value(done ? today : null),
          ).toCompanion(false),
        );
    if (done) await award('quest:${v.id}', v.xp, v.quest.skill);
    return done;
  });

  /// Takes back the last completion and its XP.
  Future<void> undo(QuestView v) => db.transaction(() async {
    final row = await _row(v);
    if (row.progress == 0) return;
    await db
        .into(db.occurrences)
        .insertOnConflictUpdate(
          row.copyWith(
            progress: row.progress - 1,
            doneAt: const Value(null),
            doneDay: const Value(null),
          ).toCompanion(false),
        );
    if (row.doneAt != null) await revoke('quest:${v.id}');
  });

  Future<void> toggleStep(QuestView v, String stepId) => _touch(v, (r) {
    final set = r.stepsDone.split(',').where((s) => s.isNotEmpty).toSet();
    if (!set.remove(stepId)) set.add(stepId);
    return r.copyWith(stepsDone: set.join(','));
  });

  Future<void> reschedule(QuestView v, String day, int? minute) => _touch(
    v,
    (r) => r.copyWith(movedDay: Value(day), movedMinute: Value(minute ?? -1)),
  );

  Future<void> skip(QuestView v) => _touch(v, (r) => r.copyWith(skipped: true));

  Future<void> archive(String id, bool on) => (db.update(
    db.quests,
  )..where((q) => q.id.equals(id))).write(QuestsCompanion(archived: Value(on), updatedAt: Value(_now)));

  /// Earned XP stays in the ledger: deleting a plan does not unlearn the work.
  Future<void> deleteQuest(String id) => (db.delete(db.quests)..where((q) => q.id.equals(id))).go();

  Future<void> setReminder(String id, int? minutes) => (db.update(
    db.quests,
  )..where((q) => q.id.equals(id))).write(QuestsCompanion(reminder: Value(minutes), updatedAt: Value(_now)));

  Future<void> reorder(List<String> questIds) => db.transaction(() async {
    for (final (i, id) in questIds.indexed) {
      await (db.update(db.quests)..where((q) => q.id.equals(id))).write(QuestsCompanion(sort: Value(i + 1)));
    }
  });

  /// Finds one occurrence by its stable id, wherever it was moved to.
  Future<QuestView?> view(String occurrence) async {
    final cut = occurrence.lastIndexOf('@');
    if (cut < 0) return null;
    final id = occurrence.substring(0, cut);
    final q = await (db.select(db.quests)..where((q) => q.id.equals(id))).getSingleOrNull();
    if (q == null) return null;
    final steps = await (db.select(db.subtasks)
          ..where((s) => s.questId.equals(id))
          ..orderBy([(s) => OrderingTerm(expression: s.sort)]))
        .get();
    final row = await (db.select(db.occurrences)..where((o) => o.id.equals(occurrence))).getSingleOrNull();
    return QuestView(q, occurrence.substring(cut + 1), row, steps);
  }

  // --- water ----------------------------------------------------------------

  Future<void> addWater(int ml) async {
    if (ml <= 0 || ml > 5000) throw ArgumentError('ml out of range');
    await db.into(db.waterLogs).insert(WaterLogsCompanion.insert(ml: ml, day: today, at: _now));
  }

  Future<int?> undoWater() => db.transaction(() async {
    final last =
        await (db.select(db.waterLogs)
              ..where((w) => w.day.equals(today))
              ..orderBy([(w) => OrderingTerm.desc(w.id)])
              ..limit(1))
            .getSingleOrNull();
    if (last == null) return null;
    await (db.delete(db.waterLogs)..where((w) => w.id.equals(last.id))).go();
    return last.ml;
  });

  Future<void> deleteWater(int id) => (db.delete(db.waterLogs)..where((w) => w.id.equals(id))).go();

  // --- training -------------------------------------------------------------

  Future<void> saveWorkout(WorkoutsCompanion w) => db.into(db.workouts).insertOnConflictUpdate(w);
  Future<void> deleteWorkout(String id) => (db.delete(db.workouts)..where((w) => w.id.equals(id))).go();

  /// [id] is deterministic for scheduled workouts, so repeat taps are harmless.
  Future<void> logWorkout({required String id, String? workoutId, required String title, required String kind, required int minutes, String? day}) =>
      db.transaction(() async {
        await db
            .into(db.workoutLogs)
            .insertOnConflictUpdate(
              WorkoutLogsCompanion.insert(
                id: id,
                workoutId: Value(workoutId),
                title: title,
                kind: kind,
                day: day ?? today,
                minutes: minutes,
                at: _now,
              ),
            );
        if (kind != 'rest') await award('workout:$id', workoutXp, kind == 'walk' ? 'vitality' : 'strength', day: day);
      });

  Future<void> undoWorkout(String id) => db.transaction(() async {
    await (db.delete(db.workoutLogs)..where((w) => w.id.equals(id))).go();
    await revoke('workout:$id');
  });

  // --- habits ---------------------------------------------------------------

  Future<void> saveHabit(HabitsCompanion h) => db.into(db.habits).insertOnConflictUpdate(h);
  Future<void> deleteHabit(String id) => (db.delete(db.habits)..where((h) => h.id.equals(id))).go();

  Future<void> logHabit(Habit h, int amount, {String? day}) => db.transaction(() async {
    final d = day ?? today, a = max(0, amount);
    await db.into(db.habitLogs).insertOnConflictUpdate(HabitLogsCompanion.insert(habitId: h.id, day: d, amount: a));
    final source = 'habit:${h.id}@$d';
    a >= h.target ? await award(source, habitXp, h.skill, day: d) : await revoke(source);
  });

  // --- sessions -------------------------------------------------------------

  Future<Session?> activeSession() =>
      (db.select(db.sessions)
            ..where((s) => s.status.isIn(['running', 'paused']))
            ..limit(1))
          .getSingleOrNull();

  Future<String> startSession(String kind, int minutes, {String? occurrence, String title = ''}) =>
      db.transaction(() async {
        final old = await activeSession();
        if (old != null) await cancelSession(old.id);
        final id = newId(), ms = minutes * 60000;
        await db
            .into(db.sessions)
            .insert(
              SessionsCompanion.insert(
                id: id,
                kind: kind,
                occurrenceId: Value(occurrence),
                title: Value(title),
                planned: ms,
                startedAt: _now,
                endsAt: Value(_now + ms),
                status: 'running',
                day: today,
              ),
            );
        return id;
      });

  Future<void> _session(String id, SessionsCompanion c) =>
      (db.update(db.sessions)..where((s) => s.id.equals(id))).write(c);

  Future<void> pauseSession(Session s) async {
    if (s.status != 'running') return;
    await _session(
      s.id,
      SessionsCompanion(
        status: const Value('paused'),
        remaining: Value(max(0, s.endsAt! - _now)),
        endsAt: const Value(null),
      ),
    );
  }

  Future<void> resumeSession(Session s) async {
    if (s.status != 'paused') return;
    await _session(
      s.id,
      SessionsCompanion(
        status: const Value('running'),
        endsAt: Value(_now + s.remaining!),
        remaining: const Value(null),
      ),
    );
  }

  Future<void> cancelSession(String id) => _session(id, const SessionsCompanion(status: Value('cancelled')));

  /// Settles a session whose deadline passed, however long ago. Safe to repeat.
  Future<Session?> settleSession({bool finishNow = false}) => db.transaction(() async {
    final s = await activeSession();
    if (s == null) return null;
    final over = s.status == 'running' && s.endsAt! <= _now;
    if (!over && !finishNow) return null;
    final end = over ? s.endsAt! : _now;
    final day = localDay(DateTime.fromMillisecondsSinceEpoch(end, isUtc: true), zone());
    await _session(s.id, SessionsCompanion(status: const Value('done'), day: Value(day), endsAt: Value(end)));
    if (s.kind == 'focus' && over) await award('focus:${s.id}', focusXp, 'focus', day: day);
    if (s.kind == 'workout' || s.kind == 'walk') {
      final left = over ? 0 : (s.remaining ?? s.endsAt! - _now);
      final minutes = (s.planned - left) ~/ 60000;
      if (minutes > 0) {
        final o = s.occurrenceId, wid = o != null && o.contains('@') ? o.split('@').first : null;
        final w = wid == null ? null : await (db.select(db.workouts)..where((w) => w.id.equals(wid))).getSingleOrNull();
        await logWorkout(
          id: o ?? s.id,
          workoutId: wid,
          title: s.title,
          kind: w?.kind ?? (s.kind == 'walk' ? 'walk' : (o?.startsWith('stretch:') ?? false) ? 'stretch' : 'strength'),
          minutes: minutes,
          day: day,
        );
      }
    }
    return s;
  });

  // --- journal, prayer, inbox ----------------------------------------------

  Future<void> saveJournal(String day, JournalCompanion c) => db
      .into(db.journal)
      .insert(
        c.copyWith(day: Value(day), updatedAt: Value(_now)),
        onConflict: DoUpdate((_) => c.copyWith(updatedAt: Value(_now))),
      );

  Future<void> togglePrayer(String day, String prayer, bool on) => on
      ? db.into(db.prayerLogs).insertOnConflictUpdate(PrayerLogsCompanion.insert(day: day, prayer: prayer, at: _now))
      : (db.delete(db.prayerLogs)..where((p) => p.day.equals(day) & p.prayer.equals(prayer))).go();

  Future<void> readInbox([String? id]) =>
      (db.update(db.inbox)..where((i) => id == null ? const Constant(true) : i.id.equals(id))).write(
        const InboxCompanion(read: Value(true)),
      );

  /// [key] is a notification key; inbox ids add the delivery time to it.
  Future<void> readInboxKey(String key) =>
      (db.update(db.inbox)..where((i) => i.id.like('$key#%'))).write(const InboxCompanion(read: Value(true)));
  Future<void> clearInbox() => db.delete(db.inbox).go();

  Future<void> unlock(String id) =>
      db.into(db.unlocks).insert(UnlocksCompanion.insert(id: id, at: _now), mode: InsertMode.insertOrIgnore);

  // --- export ---------------------------------------------------------------

  /// Everything the person entered. Calendar caches and tokens are left out.
  Future<String> exportJson() async {
    final out = <String, Object?>{'app': 'solo_quest', 'schema': db.schemaVersion, 'exportedAt': clock().toUtc().toIso8601String()};
    for (final t in db.allTables) {
      if (t.actualTableName.startsWith('g_') || t.actualTableName == 'outbox') continue;
      final rows = await db.select(t).get();
      out[t.actualTableName] = [for (final r in rows) (r as DataClass).toJson()];
    }
    return const JsonEncoder.withIndent('  ').convert(out);
  }
}
