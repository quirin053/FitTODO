import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../core/units.dart';

part 'db.g.dart';

enum Status { open, done, missed, dropped }

/// What happens to an open instance when the next one is due.
enum Backlog {
  replace('Ersetzen', 'Neue Instanz kommt, die alte gilt als verpasst'),
  keep('Behalten', 'Keine neue, solange eine offen ist'),
  stack('Stapeln', 'Verpasste müssen nachgeholt werden');

  const Backlog(this.label, this.hint);
  final String label, hint;
}

enum TimeMode { stopwatch, timer }

enum Aggregation {
  sum('Summe'),
  max('Höchstwert');

  const Aggregation(this.label);
  final String label;
}

/// Columns of every table that is shared between devices.
/// [meta] holds one clock stamp per column, see `Store`.
mixin Synced on Table {
  TextColumn get id => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  TextColumn get meta => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'tasks_parent', columns: {#parentId})
@TableIndex(name: 'tasks_template', columns: {#templateId})
class Tasks extends Table with Synced {
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get parentId => text().nullable()();
  RealColumn get sort => real().withDefault(const Constant(0))();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get status =>
      textEnum<Status>().withDefault(const Constant('open'))();
  IntColumn get closedAt => integer().nullable()();

  /// Entries tracked elsewhere count from here on (UTC milliseconds).
  IntColumn get since => integer().withDefault(const Constant(0))();

  // Local dates as text, see core/dates.dart. Relative inside templates.
  TextColumn get start => text().nullable()();
  TextColumn get plannedStart => text().nullable()();
  TextColumn get plannedEnd => text().nullable()();
  TextColumn get due => text().nullable()();

  BoolColumn get autoComplete => boolean().withDefault(const Constant(false))();
  BoolColumn get countExternal =>
      boolean().withDefault(const Constant(false))();

  // Templates only.
  BoolColumn get isTemplate => boolean().withDefault(const Constant(false))();
  TextColumn get rrule => text().nullable()();
  TextColumn get repeatFrom => text().nullable()();
  BoolColumn get afterDone => boolean().withDefault(const Constant(false))();
  TextColumn get backlog =>
      textEnum<Backlog>().withDefault(const Constant('replace'))();
  TextColumn get pausedUntil => text().nullable()();

  // Instances only.
  TextColumn get templateId => text().nullable()();
  TextColumn get occurrence => text().nullable()();
}

class TaskLists extends Table with Synced {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('list'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF0F766E))();
  TextColumn get parentId => text().nullable()();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

/// Membership of a task in a list, id is "task:list".
@TableIndex(name: 'list_entries_task', columns: {#taskId})
class ListEntries extends Table with Synced {
  TextColumn get taskId => text().withDefault(const Constant(''))();
  TextColumn get listId => text().withDefault(const Constant(''))();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

class Activities extends Table with Synced {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('run'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF0F766E))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

class Metrics extends Table with Synced {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get dimension =>
      textEnum<Dimension>().withDefault(const Constant('count'))();

  /// Display unit, a key of [Dimension.units] or a free label for counts.
  TextColumn get unit => text().withDefault(const Constant(''))();
  TextColumn get aggregation =>
      textEnum<Aggregation>().withDefault(const Constant('sum'))();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

/// How an activity tracks a metric, id is "activity:metric".
class ActivityMetrics extends Table with Synced {
  TextColumn get activityId => text().withDefault(const Constant(''))();
  TextColumn get metricId => text().withDefault(const Constant(''))();
  TextColumn get mode =>
      textEnum<TimeMode>().withDefault(const Constant('stopwatch'))();

  /// Display unit if it differs from the metric, such as m for swimming.
  TextColumn get unit => text().nullable()();

  /// Quick buttons in the display unit, separated by spaces.
  TextColumn get steps => text().withDefault(const Constant('1 10'))();
  BoolColumn get overflow => boolean().withDefault(const Constant(true))();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

/// Target value of an activity inside a task.
@TableIndex(name: 'targets_task', columns: {#taskId})
class Targets extends Table with Synced {
  TextColumn get taskId => text().withDefault(const Constant(''))();
  TextColumn get activityId => text().withDefault(const Constant(''))();
  TextColumn get metricId => text().withDefault(const Constant(''))();
  RealColumn get value => real().withDefault(const Constant(0))();
}

@DataClassName('Entry')
@TableIndex(name: 'entries_activity', columns: {#activityId, #startedAt})
@TableIndex(name: 'entries_task', columns: {#taskId})
class Entries extends Table with Synced {
  TextColumn get activityId => text().nullable()();
  TextColumn get taskId => text().nullable()();
  IntColumn get startedAt => integer().withDefault(const Constant(0))();
  IntColumn get endedAt => integer().withDefault(const Constant(0))();

  /// Local day the entry belongs to.
  TextColumn get day => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// Id is "entry:metric:set".
@TableIndex(name: 'entry_values_entry', columns: {#entryId})
class EntryValues extends Table with Synced {
  TextColumn get entryId => text().withDefault(const Constant(''))();
  TextColumn get metricId => text().withDefault(const Constant(''))();
  IntColumn get setIndex => integer().withDefault(const Constant(0))();
  RealColumn get value => real().withDefault(const Constant(0))();
}

/// Tracking in progress. Becomes an entry with the same id.
class Sessions extends Table with Synced {
  TextColumn get activityId => text().nullable()();
  TextColumn get taskId => text().nullable()();
  IntColumn get createdAt => integer().withDefault(const Constant(0))();

  /// Start of the running stretch, null while paused.
  IntColumn get runningSince => integer().nullable()();

  /// Milliseconds collected before [runningSince].
  IntColumn get collected => integer().withDefault(const Constant(0))();
  TextColumn get mode =>
      textEnum<TimeMode>().withDefault(const Constant('stopwatch'))();

  /// Timer length in seconds.
  RealColumn get target => real().nullable()();
  BoolColumn get overflow => boolean().withDefault(const Constant(true))();

  /// JSON object: metric id to value in the base unit.
  TextColumn get draft => text().withDefault(const Constant('{}'))();
}

/// Shared settings, id is the key.
class Settings extends Table with Synced {
  TextColumn get value => text().withDefault(const Constant(''))();
}

/// State of this device only.
class Locals extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Changes not yet written to the sync folder.
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get line => text()();
}

/// Files of other devices that were already read.
class Imported extends Table {
  TextColumn get device => text()();
  TextColumn get file => text()();

  @override
  Set<Column> get primaryKey => {device, file};
}

@DriftDatabase(
  tables: [
    Tasks, TaskLists, ListEntries, Activities, Metrics, ActivityMetrics, //
    Targets, Entries, EntryValues, Sessions, Settings, //
    Locals, Outbox, Imported,
  ],
)
class Db extends _$Db {
  Db([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'fittodo',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => batch(
      (b) => b.insertAll(metrics, _seeds, mode: InsertMode.insertOrIgnore),
    ),
  );

  late final synced = {
    for (final t in allTables)
      if (t.columnsByName.containsKey('meta')) t.actualTableName: t,
  };
}

MetricsCompanion _seed(
  String id,
  String name,
  Dimension dimension,
  String unit,
  double sort, [
  Aggregation aggregation = Aggregation.sum,
]) => MetricsCompanion.insert(
  id: id,
  name: Value(name),
  dimension: Value(dimension),
  unit: Value(unit),
  sort: Value(sort),
  aggregation: Value(aggregation),
);

/// Identical on every device, so they carry no clock and are never exported
/// until somebody edits them.
final _seeds = [
  _seed('time', 'Zeit', Dimension.time, 'min', 0),
  _seed('distance', 'Distanz', Dimension.distance, 'km', 1),
  _seed('reps', 'Wiederholungen', Dimension.count, 'Wdh.', 2),
  _seed('weight', 'Gewicht', Dimension.mass, 'kg', 3, Aggregation.max),
  _seed('count', 'Anzahl', Dimension.count, '×', 4),
];
