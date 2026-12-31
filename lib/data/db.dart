import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart';

import '../core/period.dart';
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

/// The dates of a task, also what a reminder can refer to.
enum Anchor {
  start('Beginn'),
  plannedStart('Geplant ab'),
  plannedEnd('Geplant bis'),
  due('Fällig');

  const Anchor(this.label);
  final String label;

  String? of(Task t) => switch (this) {
    start => t.start,
    plannedStart => t.plannedStart,
    plannedEnd => t.plannedEnd,
    due => t.due,
  };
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

/// Can be shared with other people. [space] is the id of the folder or profile
/// that is shared as a whole, null for what is private. It has a "-" in front
/// for what was shared until the space was left. `Spaces` keeps it right.
mixin InSpace on Table {
  TextColumn get space => text().nullable()();
}

/// Who gets what a shared task brings.
enum Pays {
  doer('Wer erledigt hat'),
  assigned('Alle Zugewiesenen'),
  everyone('Alle');

  const Pays(this.label);
  final String label;
}

/// Holds everything that was not put into another profile.
const mainProfile = 'main';

/// Separate areas such as private and work.
class Profiles extends Table with Synced, InSpace {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('people'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF4F46E5))();
  RealColumn get sort => real().withDefault(const Constant(0))();

  /// The template that fills in new tasks wherever no list has its own, see
  /// `Tree.standardIn`.
  TextColumn get defaultsId => text().nullable()();

  /// For its tasks if it is shared, see [Tasks.pays].
  TextColumn get pays => textEnum<Pays>().withDefault(const Constant('doer'))();
}

/// Belongs to one profile, see `Tree.profileOf`.
mixin InProfile on Table {
  TextColumn get profile => text().withDefault(const Constant(mainProfile))();
}

/// Can be shared by several profiles, their ids are separated by spaces.
mixin InProfiles on Table {
  TextColumn get profiles => text().withDefault(const Constant(mainProfile))();
}

enum FolderKind { lists, activities, rewards, skills }

/// Groups elements of one kind. Those of a deleted folder stand on their own
/// again, so nothing has to be changed in them.
@DataClassName('ItemFolder')
class Folders extends Table with Synced, InProfiles, InSpace {
  TextColumn get kind =>
      textEnum<FolderKind>().withDefault(const Constant('lists'))();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('folder'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF64748B))();
  BoolColumn get collapsed => boolean().withDefault(const Constant(false))();
  RealColumn get sort => real().withDefault(const Constant(0))();

  /// For its tasks if it is shared, see [Tasks.pays].
  TextColumn get pays => textEnum<Pays>().withDefault(const Constant('doer'))();
}

mixin InFolder on Table {
  TextColumn get folderId => text().nullable()();
}

@TableIndex(name: 'tasks_parent', columns: {#parentId})
@TableIndex(name: 'tasks_template', columns: {#templateId})
@TableIndex(name: 'tasks_space', columns: {#space})
class Tasks extends Table with Synced, InProfile, InSpace {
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

  /// Put into "Heute" by hand. Stays there, whatever the dates say, until it
  /// is closed or taken out.
  BoolColumn get inToday => boolean().withDefault(const Constant(false))();

  BoolColumn get autoComplete => boolean().withDefault(const Constant(false))();
  BoolColumn get countExternal =>
      boolean().withDefault(const Constant(false))();

  /// Expected seconds.
  IntColumn get estimate => integer().nullable()();

  /// Experience for closing the task, shared equally by its skills.
  IntColumn get xp => integer().withDefault(const Constant(0))();

  /// What [xp] leaves out behind the comma, see [TaskXp].
  RealColumn get xpPart => real().withDefault(const Constant(0))();

  /// Who gets that if it is shared, null for what its space says.
  TextColumn get pays => textEnum<Pays>().nullable()();

  /// A subtask that lists and overviews show like any other task.
  BoolColumn get listed => boolean().withDefault(const Constant(false))();

  // Templates only.
  BoolColumn get isTemplate => boolean().withDefault(const Constant(false))();
  TextColumn get rrule => text().nullable()();
  TextColumn get repeatFrom => text().nullable()();
  BoolColumn get afterDone => boolean().withDefault(const Constant(false))();
  TextColumn get backlog =>
      textEnum<Backlog>().withDefault(const Constant('replace'))();
  TextColumn get pausedUntil => text().nullable()();

  /// Goes on during [Breaks], such as medicine.
  BoolColumn get restless => boolean().withDefault(const Constant(false))();

  /// Name of the template if its tasks are called differently, see
  /// [TemplateName.name].
  TextColumn get label => text().withDefault(const Constant(''))();

  // Instances only.
  TextColumn get templateId => text().nullable()();
  TextColumn get occurrence => text().nullable()();
}

/// Further parents of a task besides [Tasks.parentId], id is "task:parent".
@TableIndex(name: 'task_parents_parent', columns: {#parentId})
class TaskParents extends Table with Synced {
  TextColumn get taskId => text().withDefault(const Constant(''))();
  TextColumn get parentId => text().withDefault(const Constant(''))();
}

extension TaskXp on Task {
  double get fullXp => xp + xpPart;
}

/// Sets [TaskXp.fullXp].
TasksCompanion withXp(double xp) => TasksCompanion(
  xp: Value(xp.floor()),
  // Hides binary rounding.
  xpPart: Value(((xp - xp.floor()) * 1e6).round() / 1e6),
);

extension TemplateName on Task {
  /// What a template is called. Its title may be empty, then every task gets
  /// its own.
  String get name => label.isEmpty ? title : label;
}

/// The folder of a sublist is that of its topmost parent.
class TaskLists extends Table with Synced, InProfile, InFolder, InSpace {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('list'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF0F766E))();
  TextColumn get parentId => text().nullable()();
  RealColumn get sort => real().withDefault(const Constant(0))();

  /// The template that fills in new tasks of this list by itself.
  TextColumn get defaultsId => text().nullable()();
}

/// Membership of a task in a list, id is "task:list".
@TableIndex(name: 'list_entries_task', columns: {#taskId})
class ListEntries extends Table with Synced {
  TextColumn get taskId => text().withDefault(const Constant(''))();
  TextColumn get listId => text().withDefault(const Constant(''))();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

class Activities extends Table with Synced, InProfiles, InFolder {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('run'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF0F766E))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Whether the tracking window offers sets, null lets the metrics decide.
  BoolColumn get useSets => boolean().nullable()();

  /// Seconds to rest after each set, null for no break.
  IntColumn get rest => integer().nullable()();

  /// Names of the [Derived] values it shows, separated by spaces. Null for the
  /// usual ones.
  TextColumn get derived => text().nullable()();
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

  /// Everything but amounts is answered, see `Answers`.
  TextColumn get kind =>
      textEnum<MetricKind>().withDefault(const Constant('amount'))();

  /// Names of the answers, one per line. Entries hold their position.
  TextColumn get answers => text().withDefault(const Constant(''))();

  /// Entries count for the day on which they end, such as the night for the
  /// day after it.
  BoolColumn get endDay => boolean().withDefault(const Constant(false))();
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

  /// How much more is suggested once [raiseSets] sets were full, see
  /// `suggest`. Null for no suggestion.
  RealColumn get raise => real().nullable()();
  IntColumn get raiseSets => integer().withDefault(const Constant(3))();

  /// What makes a set full, such as 12 repetitions.
  RealColumn get raiseAt => real().withDefault(const Constant(0))();
}

/// Several activities one after another, or one in intervals.
class Routines extends Table with Synced, InProfiles {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('fire'))();
  IntColumn get color => integer().withDefault(const Constant(0xFFEA580C))();
  RealColumn get sort => real().withDefault(const Constant(0))();
  IntColumn get rounds => integer().withDefault(const Constant(1))();

  /// Seconds before the first step, and between two rounds. Without the latter
  /// the last step rests as usual.
  IntColumn get lead => integer().withDefault(const Constant(10))();
  IntColumn get roundRest => integer().nullable()();
}

/// Without an activity only time is tracked.
@TableIndex(name: 'routine_steps_routine', columns: {#routineId})
class RoutineSteps extends Table with Synced {
  TextColumn get routineId => text().withDefault(const Constant(''))();
  TextColumn get activityId => text().nullable()();
  RealColumn get sort => real().withDefault(const Constant(0))();

  /// How often it is repeated before the next step.
  IntColumn get sets => integer().withDefault(const Constant(1))();

  /// Seconds of work, null until somebody goes on by hand.
  IntColumn get seconds => integer().nullable()();

  /// Seconds afterwards.
  IntColumn get rest => integer().withDefault(const Constant(0))();
}

/// Target value of an activity inside a task.
@TableIndex(name: 'targets_task', columns: {#taskId})
class Targets extends Table with Synced {
  TextColumn get taskId => text().withDefault(const Constant(''))();
  TextColumn get activityId => text().withDefault(const Constant(''))();
  TextColumn get metricId => text().withDefault(const Constant(''))();
  RealColumn get value => real().withDefault(const Constant(0))();
}

/// What a goal counts.
enum GoalCount {
  value('Menge'),
  entries('Einträge'),
  days('Tage');

  const GoalCount(this.label);
  final String label;
}

/// What should be reached in every [period], without any task: at least
/// [value], 0 for any, and at most [most]. What it brings each time are its
/// [Yields] and [xp], shared like that of a task.
///
/// Belongs to one activity, or without [activityId] to all [activities] and
/// those in the folder. Then it has a [profile] of its own. With a tag only
/// entries that carry it count, of any activity if there is none.
@TableIndex(name: 'goals_activity', columns: {#activityId})
class Goals extends Table with Synced, InProfile {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get activityId => text().withDefault(const Constant(''))();

  /// Ids, separated by spaces.
  TextColumn get activities => text().withDefault(const Constant(''))();
  TextColumn get folderId => text().nullable()();
  TextColumn get tagId => text().nullable()();
  TextColumn get counts =>
      textEnum<GoalCount>().withDefault(const Constant('value'))();

  /// Empty unless [counts] is an amount.
  TextColumn get metricId => text().withDefault(const Constant(''))();
  RealColumn get value => real().withDefault(const Constant(0))();
  RealColumn get most => real().nullable()();
  TextColumn get period =>
      textEnum<Period>().withDefault(const Constant('week'))();
  RealColumn get xp => real().withDefault(const Constant(0))();

  /// Periods before the one with this day were settled under other terms.
  TextColumn get rewardFrom => text().nullable()();
}

/// Days off such as a holiday, from [firstDay] to [lastDay], both included.
/// Repetitions rest, and nobody loses a streak.
class Breaks extends Table with Synced, InProfiles {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get firstDay => text().withDefault(const Constant(''))();
  TextColumn get lastDay => text().withDefault(const Constant(''))();
}

/// Either a date of its own in [at], or [minutes] before a date of the task.
@TableIndex(name: 'reminders_task', columns: {#taskId})
class Reminders extends Table with Synced {
  TextColumn get taskId => text().withDefault(const Constant(''))();
  TextColumn get at => text().nullable()();
  TextColumn get anchor => textEnum<Anchor>().nullable()();
  IntColumn get minutes => integer().withDefault(const Constant(0))();

  /// Rings again at this time (UTC milliseconds).
  IntColumn get snoozed => integer().nullable()();

  /// Rings again after so many minutes until the task is closed.
  IntColumn get every => integer().nullable()();
}

/// Asks for a value of an activity at fixed times, the answer becomes an entry.
@TableIndex(name: 'prompts_activity', columns: {#activityId})
class Prompts extends Table with Synced {
  TextColumn get activityId => text().withDefault(const Constant(''))();
  TextColumn get metricId => text().withDefault(const Constant(''))();

  /// Such as "08:00 21:00".
  TextColumn get times => text().withDefault(const Constant('21:00'))();

  /// 1 for Monday to 7, separated by spaces. Empty for every day.
  TextColumn get weekdays => text().withDefault(const Constant(''))();
}

/// A saved filter, see `Filter`.
@DataClassName('SavedView')
class Views extends Table with Synced, InProfile, InSpace {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('filter'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF0F766E))();
  TextColumn get filter => text().withDefault(const Constant('{}'))();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

enum Source {
  schedule('Zeitplan'),
  hand('Von Hand'),
  place('Ort'),
  tag('NFC-Tag'),
  code('QR- oder Barcode');

  const Source(this.label);
  final String label;
}

/// When and where a template was triggered, id is "instance:device".
@DataClassName('TriggerLog')
@TableIndex(name: 'triggers_template', columns: {#templateId})
class Triggers extends Table with Synced {
  TextColumn get templateId => text().withDefault(const Constant(''))();
  TextColumn get taskId => text().withDefault(const Constant(''))();
  IntColumn get at => integer().withDefault(const Constant(0))();
  TextColumn get source =>
      textEnum<Source>().withDefault(const Constant('schedule'))();
  TextColumn get device => text().withDefault(const Constant(''))();
}

/// Used by [PlaceTriggers].
class Places extends Table with Synced {
  TextColumn get name => text().withDefault(const Constant(''))();
  RealColumn get latitude => real().withDefault(const Constant(0))();
  RealColumn get longitude => real().withDefault(const Constant(0))();

  /// Metres.
  RealColumn get radius => real().withDefault(const Constant(150))();
}

enum Crossing {
  enter('Betreten'),
  exit('Verlassen'),
  dwell('Verweilen');

  const Crossing(this.label);
  final String label;
}

/// Starts a template on arriving at a place, leaving it, or after staying
/// there for some [minutes]. With the id of a task it reminds instead, and with
/// [passOn] the tasks made from the template do.
class PlaceTriggers extends Table with Synced {
  TextColumn get templateId => text().withDefault(const Constant(''))();
  TextColumn get placeId => text().withDefault(const Constant(''))();
  TextColumn get event =>
      textEnum<Crossing>().withDefault(const Constant('enter'))();
  IntColumn get minutes => integer().withDefault(const Constant(10))();
  BoolColumn get passOn => boolean().withDefault(const Constant(false))();
}

enum AccountKind { currency, skill }

/// A free label for tasks, activities and entries, such as a school subject.
class Tags extends Table with Synced, InSpace {
  TextColumn get name => text().withDefault(const Constant(''))();
  IntColumn get color => integer().withDefault(const Constant(0xFF64748B))();
}

/// Id is "owner:tag". Tags of an activity are offered while tracking, those of
/// a session stay with the entry that it becomes.
@TableIndex(name: 'taggings_owner', columns: {#owner})
class Taggings extends Table with Synced {
  TextColumn get owner => text().withDefault(const Constant(''))();
  TextColumn get tagId => text().withDefault(const Constant(''))();
}

/// Something that can be earned: a currency or the experience of a skill.
class Accounts extends Table with Synced, InProfiles, InFolder, InSpace {
  TextColumn get kind =>
      textEnum<AccountKind>().withDefault(const Constant('currency'))();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('star'))();
  IntColumn get color => integer().withDefault(const Constant(0xFFD97706))();
  RealColumn get sort => real().withDefault(const Constant(0))();

  /// How far purchases may bring a currency below zero.
  RealColumn get credit => real().withDefault(const Constant(0))();

  /// Shared only: all people have one balance together.
  BoolColumn get pooled => boolean().withDefault(const Constant(false))();

  /// Only names what tasks in a shared folder bring. Everybody chooses an own
  /// account that gets it, by default the one with the same name.
  BoolColumn get standIn => boolean().withDefault(const Constant(false))();
}

/// What scanning a code does, the id is its content. [target] looks like the
/// address on an NFC tag without its scheme, such as "start/template".
class Codes extends Table with Synced {
  TextColumn get target => text().withDefault(const Constant(''))();
}

/// What a task, an activity or a tag brings, id is "owner:account:metric".
/// Skills of a task have no amount, they share its [Tasks.xp]. What a tag
/// brings comes on top of the activity.
@TableIndex(name: 'yields_owner', columns: {#owner})
class Yields extends Table with Synced {
  TextColumn get owner => text().withDefault(const Constant(''))();
  TextColumn get account => text().withDefault(const Constant(''))();
  RealColumn get amount => real().withDefault(const Constant(0))();

  // Activities and tags only: the amount is per unit of the metric.
  TextColumn get metricId => text().nullable()();
  TextColumn get unit => text().withDefault(const Constant(''))();
  RealColumn get exponent => real().withDefault(const Constant(1))();
}

/// Every gain and expense, id is "source:account". Balances and levels are
/// sums, so corrections on any device always add up.
@TableIndex(name: 'bookings_account', columns: {#account})
@TableIndex(name: 'bookings_source', columns: {#source})
class Bookings extends Table with Synced {
  TextColumn get account => text().withDefault(const Constant(''))();
  RealColumn get amount => real().withDefault(const Constant(0))();
  IntColumn get at => integer().withDefault(const Constant(0))();

  /// Task, entry or purchase.
  TextColumn get source => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// Can be bought in the shop.
class Rewards extends Table with Synced, InProfiles, InFolder, InSpace {
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('gift'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF7C3AED))();
  RealColumn get sort => real().withDefault(const Constant(0))();

  /// For prices from before version 16, see [Prices.factor].
  RealColumn get factor => real().withDefault(const Constant(1))();
  RealColumn get surcharge => real().withDefault(const Constant(0))();
  RealColumn get coolDays => real().nullable()();

  /// How often it can be bought at all, null for no limit.
  IntColumn get stock => integer().nullable()();

  /// Using it starts a timer of this length. The time counts for the activity,
  /// if there is one.
  IntColumn get seconds => integer().nullable()();
  TextColumn get activityId => text().nullable()();
}

/// Id is "reward:account".
class Prices extends Table with Synced {
  TextColumn get rewardId => text().withDefault(const Constant(''))();
  TextColumn get account => text().withDefault(const Constant(''))();
  RealColumn get amount => real().withDefault(const Constant(0))();

  /// Each purchase multiplies the price and adds a fixed amount. Without a
  /// factor the reward has all three values, from before version 16.
  RealColumn get factor => real().nullable()();
  RealColumn get surcharge => real().withDefault(const Constant(0))();

  /// Days in which the price forgets one purchase, null for never.
  RealColumn get coolDays => real().nullable()();
}

/// Whose levels a [LevelGains] counts.
enum LevelKind { total, skills }

/// What reaching a level brings: an amount of a currency, or so many of a
/// reward. It counts the level of [skillId], and without one that of the whole
/// profile or of every skill in its profiles.
@DataClassName('LevelGain')
class LevelGains extends Table with Synced, InProfiles {
  TextColumn get kind =>
      textEnum<LevelKind>().withDefault(const Constant('total'))();
  TextColumn get skillId => text().nullable()();

  // Only one of these.
  TextColumn get account => text().nullable()();
  TextColumn get rewardId => text().nullable()();

  /// What the first level brings, and how that grows with each further one,
  /// see `LevelSteps`.
  RealColumn get amount => real().withDefault(const Constant(1))();
  RealColumn get factor => real().withDefault(const Constant(1))();
  RealColumn get surcharge => real().withDefault(const Constant(0))();

  /// From [firstLevel] on every so many levels, up to [lastLevel].
  IntColumn get firstLevel => integer().withDefault(const Constant(2))();
  IntColumn get every => integer().withDefault(const Constant(1))();
  IntColumn get lastLevel => integer().nullable()();

  /// Levels reached before (UTC milliseconds) were settled under other terms.
  IntColumn get since => integer().withDefault(const Constant(0))();
  RealColumn get sort => real().withDefault(const Constant(0))();
}

/// In the inventory until used. What a [LevelGains] gave has an id of its own
/// kind, see [Gift].
class Purchases extends Table with Synced {
  TextColumn get rewardId => text().withDefault(const Constant(''))();
  IntColumn get at => integer().withDefault(const Constant(0))();
  IntColumn get usedAt => integer().nullable()();
}

extension Gift on Purchase {
  /// Nothing was paid for it, so it neither raises the price nor can be given
  /// back.
  bool get isGift => id.contains('@');
}

@DataClassName('Entry')
@TableIndex(name: 'entries_activity', columns: {#activityId, #startedAt})
@TableIndex(name: 'entries_task', columns: {#taskId})
@TableIndex(name: 'entries_source', columns: {#source})
@TableIndex(name: 'entries_day', columns: {#day})
@TableIndex(name: 'entries_merged', columns: {#mergedInto})
class Entries extends Table with Synced {
  TextColumn get activityId => text().nullable()();
  TextColumn get taskId => text().nullable()();
  IntColumn get startedAt => integer().withDefault(const Constant(0))();
  IntColumn get endedAt => integer().withDefault(const Constant(0))();

  /// Local day the entry belongs to.
  TextColumn get day => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Where it was imported from, such as "garmin:123". Empty if it was
  /// entered here.
  TextColumn get source => text().withDefault(const Constant(''))();

  /// The entry of the same time that took over the values of this one.
  TextColumn get mergedInto => text().nullable()();
}

/// Which metric a value of a connector counts for. Id is
/// "garmin:running.distance".
class Links extends Table with Synced {
  TextColumn get activityId => text().withDefault(const Constant(''))();
  TextColumn get metricId => text().withDefault(const Constant(''))();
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

  /// Finished sets, a JSON list of objects like [draft].
  TextColumn get sets => text().withDefault(const Constant('[]'))();

  /// End of the break after a set (UTC milliseconds).
  IntColumn get restUntil => integer().nullable()();

  // Routines only. The clock then counts from the start of [phase].
  TextColumn get routineId => text().nullable()();

  /// All phases as they were at the start, see `Phase`.
  TextColumn get plan => text().withDefault(const Constant('[]'))();
  IntColumn get phase => integer().withDefault(const Constant(0))();

  /// JSON object: position in [plan] to what was done there, see `Done`.
  TextColumn get log => text().withDefault(const Constant('{}'))();

  /// The reward whose time runs here.
  TextColumn get rewardId => text().nullable()();
}

/// Somebody who takes part in a space. The id follows from space and name, so
/// all devices on which the same name was entered belong to one person.
@DataClassName('Person')
class People extends Table with Synced, InSpace {
  TextColumn get name => text().withDefault(const Constant(''))();
  IntColumn get color => integer().withDefault(const Constant(0xFF64748B))();

  /// When the person left the space (UTC milliseconds). What they did stays.
  IntColumn get leftAt => integer().nullable()();
}

/// What a person has to do with a shared task, id is "task:person".
@TableIndex(name: 'involvements_person', columns: {#personId})
class Involvements extends Table with Synced {
  TextColumn get taskId => text().withDefault(const Constant(''))();
  TextColumn get personId => text().withDefault(const Constant(''))();
  BoolColumn get assigned => boolean().withDefault(const Constant(false))();

  /// When the person closed it (UTC milliseconds). Several can have.
  IntColumn get doneAt => integer().nullable()();

  /// Tracked time, only of those who want to show it.
  IntColumn get seconds => integer().nullable()();
}

/// What the people of a space have gained and spent on its accounts, id is
/// "person/booking". Those of others never get into [Bookings], they would
/// raise the own levels.
@TableIndex(name: 'shared_bookings_account', columns: {#account})
class SharedBookings extends Table with Synced {
  TextColumn get personId => text().withDefault(const Constant(''))();
  TextColumn get account => text().withDefault(const Constant(''))();
  RealColumn get amount => real().withDefault(const Constant(0))();
  IntColumn get at => integer().withDefault(const Constant(0))();

  /// Empty if it was for something private.
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// Purchases of shared rewards, id is "person/purchase".
@TableIndex(name: 'shared_purchases_reward', columns: {#rewardId})
class SharedPurchases extends Table with Synced {
  TextColumn get personId => text().withDefault(const Constant(''))();
  TextColumn get rewardId => text().withDefault(const Constant(''))();
  IntColumn get at => integer().withDefault(const Constant(0))();
  IntColumn get usedAt => integer().nullable()();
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

/// Rows not yet written to the folder of their space. They are read when that
/// happens, unless [line] already says what to write.
class SpaceOutbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get space => text()();
  TextColumn get kind => text()();
  TextColumn get item => text()();
  TextColumn get line => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {space, kind, item},
  ];
}

/// Files of other devices that were already read.
class Imported extends Table {
  TextColumn get device => text()();
  TextColumn get file => text()();

  @override
  Set<Column> get primaryKey => {device, file};
}

/// Values that columns of tasks and their parts had before, as far as this
/// device has seen them. The present ones are in the tables themselves.
class Versions extends Table {
  TextColumn get kind => text()();
  TextColumn get item => text()();
  TextColumn get field => text()();

  /// Clock stamp of the value.
  TextColumn get stamp => text()();

  /// As JSON.
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {item, kind, field, stamp};

  @override
  bool get withoutRowId => true;
}

/// What happened in the background on this device.
class Logs extends Table {
  IntColumn get seq => integer().autoIncrement()();
  IntColumn get at => integer()();
  TextColumn get message => text()();
}

@DriftDatabase(
  tables: [
    Tasks, TaskLists, ListEntries, Activities, Metrics, ActivityMetrics, //
    Targets, Entries, EntryValues, Sessions, Settings, Reminders, //
    Views, Triggers, Accounts, Yields, Bookings, Rewards, Prices, Purchases, //
    Goals,
    LevelGains,
    Breaks,
    TaskParents,
    Codes,
    Prompts,
    Routines,
    RoutineSteps,
    Places,
    PlaceTriggers,
    Profiles,
    Links,
    Tags,
    Taggings,
    Folders,
    Locals,
    People,
    Involvements,
    SharedBookings,
    SharedPurchases,
    Outbox,
    SpaceOutbox,
    Imported,
    Versions,
    Logs,
  ],
)
class Db extends _$Db {
  Db([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              // Development never touches real data, on Windows both versions
              // share a folder.
              name: kReleaseMode ? 'fittodo' : 'fittodo_dev',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
                setup: _setup,
              ),
              // Both come from the packages, see docs/ARCHITECTURE.md.
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 21;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, _, _) => _grow(m),
    beforeOpen: (_) => batch((b) {
      for (final MapEntry(key: table, value: rows) in seeds.entries) {
        b.insertAll(table, rows, mode: InsertMode.insertOrIgnore);
      }
    }),
  );

  /// Tables only ever grow, so an update adds whatever is missing.
  Future<void> _grow(Migrator m) async {
    Future<Set<String>> names(String sql) async => {
      for (final r in await customSelect(sql).get()) r.read<String>('name'),
    };
    for (final t in allTables) {
      final columns = await names('PRAGMA table_info(${t.actualTableName})');
      if (columns.isEmpty) {
        await m.createTable(t);
      } else {
        for (final c in t.$columns) {
          if (!columns.contains(c.name)) await m.addColumn(t, c);
        }
      }
    }
    final indexes = await names(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    for (final i in allSchemaEntities.whereType<Index>()) {
      if (!indexes.contains(i.entityName)) await m.createIndex(i);
    }
  }

  /// Identical on every device, so they carry no clock and are never exported
  /// until somebody edits them.
  late final Map<TableInfo, List<Insertable>> seeds = {
    metrics: _metrics,
    profiles: [
      ProfilesCompanion.insert(
        id: mainProfile,
        name: const Value('Standard'),
        icon: const Value('home'),
        color: const Value(0xFF0F766E),
      ),
    ],
  };

  late final synced = {
    for (final t in allTables)
      if (t.columnsByName.containsKey('meta')) t.actualTableName: t,
  };
}

/// The app and its background work may use the file at the same time.
void _setup(CommonDatabase db) => db
  ..execute('PRAGMA journal_mode = WAL')
  ..execute('PRAGMA busy_timeout = 5000');

MetricsCompanion _seed(
  String id,
  String name,
  Dimension dimension,
  String unit,
  double sort, [
  Aggregation aggregation = Aggregation.sum,
  MetricKind kind = MetricKind.amount,
  String answers = '',
  bool endDay = false,
]) => MetricsCompanion.insert(
  id: id,
  name: Value(name),
  dimension: Value(dimension),
  unit: Value(unit),
  sort: Value(sort),
  aggregation: Value(aggregation),
  kind: Value(kind),
  answers: Value(answers),
  endDay: Value(endDay),
);

/// Every device has these.
final seedMetrics = {for (final m in _metrics) m.id.value};

final _metrics = [
  _seed('time', 'Zeit', Dimension.time, 'min', 0),
  _seed('distance', 'Distanz', Dimension.distance, 'km', 1),
  _seed('reps', 'Wiederholungen', Dimension.count, 'Wdh.', 2),
  _seed('weight', 'Gewicht', Dimension.mass, 'kg', 3, Aggregation.max),
  _seed('count', 'Anzahl', Dimension.count, '×', 4),
  _seed('steps', 'Schritte', Dimension.count, 'Schritte', 5),
  _seed('energy', 'Kalorien', Dimension.energy, 'kcal', 6),
  _seed('climb', 'Höhenmeter', Dimension.distance, 'm', 7),
  _seed('pulse', 'Puls', Dimension.count, 'bpm', 8, Aggregation.max),
  _seed(
    'mood',
    'Stimmung',
    Dimension.count,
    '',
    9,
    Aggregation.avg,
    MetricKind.scale,
    '😣\n🙁\n😐\n🙂\n😀',
  ),
  _seed(
    'sleep',
    'Schlaf',
    Dimension.time,
    'h',
    10,
    Aggregation.sum,
    MetricKind.amount,
    '',
    true,
  ),
];
