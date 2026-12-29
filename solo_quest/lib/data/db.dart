import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'db.g.dart';

/// Days are local calendar keys, `yyyy-MM-dd`. Instants are UTC milliseconds.
@DataClassName('Quest')
class Quests extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();

  /// daily | weekly | boss
  TextColumn get kind => text().withDefault(const Constant('daily'))();

  /// First (or only) local day. Null means unscheduled.
  TextColumn get day => text().nullable()();
  IntColumn get minute => integer().nullable()();
  IntColumn get duration => integer().withDefault(const Constant(30))();
  TextColumn get deadline => text().nullable()();

  /// 0 low, 1 medium, 2 high
  IntColumn get priority => integer().withDefault(const Constant(1))();
  TextColumn get difficulty => text().withDefault(const Constant('normal'))();
  TextColumn get skill => text().withDefault(const Constant('discipline'))();

  /// Encoded [Recurrence]; empty means one-off.
  TextColumn get recurrence => text().withDefault(const Constant(''))();
  IntColumn get reminder => integer().nullable()();
  BoolColumn get exportCalendar =>
      boolean().withDefault(const Constant(false))();

  /// Completions needed per occurrence, e.g. "train three times this week".
  IntColumn get target => integer().withDefault(const Constant(1))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  TextColumn get zone => text().withDefault(const Constant('UTC'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Subtask')
class Subtasks extends Table {
  TextColumn get id => text()();
  TextColumn get questId =>
      text().references(Quests, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
}

/// Exists only when an occurrence differs from its series: progress, done,
/// skipped, moved or individually edited.
@DataClassName('Occurrence')
class Occurrences extends Table {
  /// `<questId>@<original day | once>`, stable however often it is moved.
  TextColumn get id => text()();
  TextColumn get questId =>
      text().references(Quests, #id, onDelete: KeyAction.cascade)();
  TextColumn get originalDay => text()();
  IntColumn get progress => integer().withDefault(const Constant(0))();
  IntColumn get doneAt => integer().nullable()();
  TextColumn get doneDay => text().nullable()();
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();
  TextColumn get movedDay => text().nullable()();
  IntColumn get movedMinute => integer().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get stepsDone => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only XP ledger. The balance of a source is always 0 or its award.
@DataClassName('Reward')
class Rewards extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get source => text()();
  IntColumn get turn => integer()();
  IntColumn get xp => integer()();
  TextColumn get skill => text()();
  TextColumn get day => text()();
  IntColumn get at => integer()();
  @override
  List<Set<Column>> get uniqueKeys => [
    {source, turn},
  ];
}

@DataClassName('WaterLog')
class WaterLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ml => integer()();
  TextColumn get day => text()();
  IntColumn get at => integer()();
}

@DataClassName('Workout')
class Workouts extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();

  /// strength | walk | stretch | rest
  TextColumn get kind => text()();

  /// Bit 0 = Monday. Zero means only on [day].
  IntColumn get weekdays => integer().withDefault(const Constant(0))();
  TextColumn get day => text().nullable()();
  IntColumn get minute => integer().nullable()();
  IntColumn get duration => integer().withDefault(const Constant(30))();
  IntColumn get reminder => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutLog')
class WorkoutLogs extends Table {
  TextColumn get id => text()();
  TextColumn get workoutId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get kind => text()();
  TextColumn get day => text()();
  IntColumn get minutes => integer()();
  IntColumn get at => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Habit')
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get unit => text()();
  IntColumn get target => integer()();
  IntColumn get step => integer().withDefault(const Constant(1))();
  IntColumn get weekdays => integer().withDefault(const Constant(127))();
  IntColumn get reminder => integer().nullable()();
  TextColumn get pose => text().withDefault(const Constant('happy'))();
  TextColumn get skill => text().withDefault(const Constant('discipline'))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HabitLog')
class HabitLogs extends Table {
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  TextColumn get day => text()();
  IntColumn get amount => integer()();
  @override
  Set<Column> get primaryKey => {habitId, day};
}

/// Focus, break and workout timers. Only deadlines are stored, never ticks.
@DataClassName('Session')
class Sessions extends Table {
  TextColumn get id => text()();

  /// focus | short | long | walk | workout | meal | reading
  TextColumn get kind => text()();
  TextColumn get occurrenceId => text().nullable()();
  TextColumn get title => text().withDefault(const Constant(''))();
  IntColumn get planned => integer()();
  IntColumn get startedAt => integer()();
  IntColumn get endsAt => integer().nullable()();
  IntColumn get remaining => integer().nullable()();

  /// running | paused | done | cancelled
  TextColumn get status => text()();
  TextColumn get day => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('JournalEntry')
class Journal extends Table {
  TextColumn get day => text()();
  TextColumn get mood => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get wentWell => text().withDefault(const Constant(''))();
  TextColumn get improve => text().withDefault(const Constant(''))();
  TextColumn get tomorrow => text().withDefault(const Constant(''))();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {day};
}

/// Private, never backed up, never scored.
@DataClassName('PrayerLog')
class PrayerLogs extends Table {
  TextColumn get day => text()();
  TextColumn get prayer => text()();
  IntColumn get at => integer()();
  @override
  Set<Column> get primaryKey => {day, prayer};
}

@DataClassName('InboxItem')
class Inbox extends Table {
  /// The deterministic notification key, so replays cannot duplicate a row.
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get route => text()();
  IntColumn get at => integer()();
  BoolColumn get read => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Unlock')
class Unlocks extends Table {
  TextColumn get id => text()();
  IntColumn get at => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('GCalendar')
class GCalendars extends Table {
  TextColumn get account => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant('#4A90E2'))();
  BoolColumn get selected => boolean().withDefault(const Constant(true))();
  TextColumn get syncToken => text().nullable()();

  /// The dedicated Solo Quest calendar. Only this one is ever written to.
  BoolColumn get owned => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {account, id};
}

@DataClassName('GEvent')
class GEvents extends Table {
  TextColumn get account => text()();
  TextColumn get calendarId => text()();
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get day => text()();

  /// Exclusive last day for all-day events, else the local end day.
  TextColumn get endDay => text()();
  IntColumn get start => integer().nullable()();
  IntColumn get end => integer().nullable()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  BoolColumn get recurring => boolean().withDefault(const Constant(false))();
  TextColumn get etag => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {account, calendarId, id};
}

/// Which remote event mirrors which occurrence.
@DataClassName('GLink')
class GLinks extends Table {
  TextColumn get account => text()();
  TextColumn get occurrenceId => text()();
  TextColumn get eventId => text()();
  TextColumn get etag => text().withDefault(const Constant(''))();
  TextColumn get hash => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {account, occurrenceId};
}

@DataClassName('OutboxItem')
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get account => text()();
  TextColumn get occurrenceId => text()();

  /// upsert | delete
  TextColumn get op => text()();
  TextColumn get payload => text().withDefault(const Constant('{}'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextAt => integer().withDefault(const Constant(0))();

  /// pending | conflict | failed
  TextColumn get state => text().withDefault(const Constant('pending'))();
  TextColumn get error => text().withDefault(const Constant(''))();
  @override
  List<Set<Column>> get uniqueKeys => [
    {account, occurrenceId},
  ];
}

@DriftDatabase(
  tables: [
    Quests,
    Subtasks,
    Occurrences,
    Rewards,
    WaterLogs,
    Workouts,
    WorkoutLogs,
    Habits,
    HabitLogs,
    Sessions,
    Journal,
    PrayerLogs,
    Inbox,
    Unlocks,
    Settings,
    GCalendars,
    GEvents,
    GLinks,
    Outbox,
  ],
)
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? e])
    : super(
        e ??
            driftDatabase(
              name: 'solo_quest',
              native: const DriftNativeOptions(shareAcrossIsolates: true),
              web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
            ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Add `if (from < 2) await m.addColumn(...)` steps here with each bump.
    onUpgrade: (m, from, to) async {},
    beforeOpen: (d) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<String?> setting(String key) async => (await (select(
    settings,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  /// Unchanged values are not rewritten, so listeners stay quiet.
  Future<void> setSetting(String key, String value) async {
    if (await setting(key) == value) return;
    await into(
      settings,
    ).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
  }

  Future<void> wipe() => transaction(() async {
    await customStatement('PRAGMA defer_foreign_keys = ON');
    for (final t in allTables) {
      await delete(t).go();
    }
  });
}
