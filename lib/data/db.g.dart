// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profileMeta = const VerificationMeta(
    'profile',
  );
  @override
  late final GeneratedColumn<String> profile = GeneratedColumn<String>(
    'profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Status, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('open'),
      ).withConverter<Status>($TasksTable.$converterstatus);
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<int> closedAt = GeneratedColumn<int>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<int> since = GeneratedColumn<int>(
    'since',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<String> start = GeneratedColumn<String>(
    'start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedStartMeta = const VerificationMeta(
    'plannedStart',
  );
  @override
  late final GeneratedColumn<String> plannedStart = GeneratedColumn<String>(
    'planned_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedEndMeta = const VerificationMeta(
    'plannedEnd',
  );
  @override
  late final GeneratedColumn<String> plannedEnd = GeneratedColumn<String>(
    'planned_end',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
    'due',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inTodayMeta = const VerificationMeta(
    'inToday',
  );
  @override
  late final GeneratedColumn<bool> inToday = GeneratedColumn<bool>(
    'in_today',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_today" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoCompleteMeta = const VerificationMeta(
    'autoComplete',
  );
  @override
  late final GeneratedColumn<bool> autoComplete = GeneratedColumn<bool>(
    'auto_complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_complete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _countExternalMeta = const VerificationMeta(
    'countExternal',
  );
  @override
  late final GeneratedColumn<bool> countExternal = GeneratedColumn<bool>(
    'count_external',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("count_external" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _estimateMeta = const VerificationMeta(
    'estimate',
  );
  @override
  late final GeneratedColumn<int> estimate = GeneratedColumn<int>(
    'estimate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>(
    'xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _xpPartMeta = const VerificationMeta('xpPart');
  @override
  late final GeneratedColumn<double> xpPart = GeneratedColumn<double>(
    'xp_part',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _listedMeta = const VerificationMeta('listed');
  @override
  late final GeneratedColumn<bool> listed = GeneratedColumn<bool>(
    'listed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("listed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isTemplateMeta = const VerificationMeta(
    'isTemplate',
  );
  @override
  late final GeneratedColumn<bool> isTemplate = GeneratedColumn<bool>(
    'is_template',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_template" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _rruleMeta = const VerificationMeta('rrule');
  @override
  late final GeneratedColumn<String> rrule = GeneratedColumn<String>(
    'rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatFromMeta = const VerificationMeta(
    'repeatFrom',
  );
  @override
  late final GeneratedColumn<String> repeatFrom = GeneratedColumn<String>(
    'repeat_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterDoneMeta = const VerificationMeta(
    'afterDone',
  );
  @override
  late final GeneratedColumn<bool> afterDone = GeneratedColumn<bool>(
    'after_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("after_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Backlog, String> backlog =
      GeneratedColumn<String>(
        'backlog',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('replace'),
      ).withConverter<Backlog>($TasksTable.$converterbacklog);
  static const VerificationMeta _pausedUntilMeta = const VerificationMeta(
    'pausedUntil',
  );
  @override
  late final GeneratedColumn<String> pausedUntil = GeneratedColumn<String>(
    'paused_until',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restlessMeta = const VerificationMeta(
    'restless',
  );
  @override
  late final GeneratedColumn<bool> restless = GeneratedColumn<bool>(
    'restless',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("restless" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurrenceMeta = const VerificationMeta(
    'occurrence',
  );
  @override
  late final GeneratedColumn<String> occurrence = GeneratedColumn<String>(
    'occurrence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profile,
    title,
    notes,
    parentId,
    sort,
    priority,
    status,
    closedAt,
    since,
    start,
    plannedStart,
    plannedEnd,
    due,
    inToday,
    autoComplete,
    countExternal,
    estimate,
    xp,
    xpPart,
    listed,
    isTemplate,
    rrule,
    repeatFrom,
    afterDone,
    backlog,
    pausedUntil,
    restless,
    label,
    templateId,
    occurrence,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    }
    if (data.containsKey('planned_start')) {
      context.handle(
        _plannedStartMeta,
        plannedStart.isAcceptableOrUnknown(
          data['planned_start']!,
          _plannedStartMeta,
        ),
      );
    }
    if (data.containsKey('planned_end')) {
      context.handle(
        _plannedEndMeta,
        plannedEnd.isAcceptableOrUnknown(data['planned_end']!, _plannedEndMeta),
      );
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    }
    if (data.containsKey('in_today')) {
      context.handle(
        _inTodayMeta,
        inToday.isAcceptableOrUnknown(data['in_today']!, _inTodayMeta),
      );
    }
    if (data.containsKey('auto_complete')) {
      context.handle(
        _autoCompleteMeta,
        autoComplete.isAcceptableOrUnknown(
          data['auto_complete']!,
          _autoCompleteMeta,
        ),
      );
    }
    if (data.containsKey('count_external')) {
      context.handle(
        _countExternalMeta,
        countExternal.isAcceptableOrUnknown(
          data['count_external']!,
          _countExternalMeta,
        ),
      );
    }
    if (data.containsKey('estimate')) {
      context.handle(
        _estimateMeta,
        estimate.isAcceptableOrUnknown(data['estimate']!, _estimateMeta),
      );
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    }
    if (data.containsKey('xp_part')) {
      context.handle(
        _xpPartMeta,
        xpPart.isAcceptableOrUnknown(data['xp_part']!, _xpPartMeta),
      );
    }
    if (data.containsKey('listed')) {
      context.handle(
        _listedMeta,
        listed.isAcceptableOrUnknown(data['listed']!, _listedMeta),
      );
    }
    if (data.containsKey('is_template')) {
      context.handle(
        _isTemplateMeta,
        isTemplate.isAcceptableOrUnknown(data['is_template']!, _isTemplateMeta),
      );
    }
    if (data.containsKey('rrule')) {
      context.handle(
        _rruleMeta,
        rrule.isAcceptableOrUnknown(data['rrule']!, _rruleMeta),
      );
    }
    if (data.containsKey('repeat_from')) {
      context.handle(
        _repeatFromMeta,
        repeatFrom.isAcceptableOrUnknown(data['repeat_from']!, _repeatFromMeta),
      );
    }
    if (data.containsKey('after_done')) {
      context.handle(
        _afterDoneMeta,
        afterDone.isAcceptableOrUnknown(data['after_done']!, _afterDoneMeta),
      );
    }
    if (data.containsKey('paused_until')) {
      context.handle(
        _pausedUntilMeta,
        pausedUntil.isAcceptableOrUnknown(
          data['paused_until']!,
          _pausedUntilMeta,
        ),
      );
    }
    if (data.containsKey('restless')) {
      context.handle(
        _restlessMeta,
        restless.isAcceptableOrUnknown(data['restless']!, _restlessMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('occurrence')) {
      context.handle(
        _occurrenceMeta,
        occurrence.isAcceptableOrUnknown(data['occurrence']!, _occurrenceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      status: $TasksTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed_at'],
      ),
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}since'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start'],
      ),
      plannedStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_start'],
      ),
      plannedEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_end'],
      ),
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due'],
      ),
      inToday: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_today'],
      )!,
      autoComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_complete'],
      )!,
      countExternal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}count_external'],
      )!,
      estimate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimate'],
      ),
      xp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp'],
      )!,
      xpPart: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}xp_part'],
      )!,
      listed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}listed'],
      )!,
      isTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_template'],
      )!,
      rrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rrule'],
      ),
      repeatFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_from'],
      ),
      afterDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}after_done'],
      )!,
      backlog: $TasksTable.$converterbacklog.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}backlog'],
        )!,
      ),
      pausedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paused_until'],
      ),
      restless: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}restless'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      ),
      occurrence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Status, String, String> $converterstatus =
      const EnumNameConverter<Status>(Status.values);
  static JsonTypeConverter2<Backlog, String, String> $converterbacklog =
      const EnumNameConverter<Backlog>(Backlog.values);
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final bool deleted;
  final String meta;
  final String profile;
  final String title;
  final String notes;
  final String? parentId;
  final double sort;
  final int priority;
  final Status status;
  final int? closedAt;

  /// Entries tracked elsewhere count from here on (UTC milliseconds).
  final int since;
  final String? start;
  final String? plannedStart;
  final String? plannedEnd;
  final String? due;

  /// Put into "Heute" by hand. Stays there, whatever the dates say, until it
  /// is closed or taken out.
  final bool inToday;
  final bool autoComplete;
  final bool countExternal;

  /// Expected seconds.
  final int? estimate;

  /// Experience for closing the task, shared equally by its skills.
  final int xp;

  /// What [xp] leaves out behind the comma, see [TaskXp].
  final double xpPart;

  /// A subtask that lists and overviews show like any other task.
  final bool listed;
  final bool isTemplate;
  final String? rrule;
  final String? repeatFrom;
  final bool afterDone;
  final Backlog backlog;
  final String? pausedUntil;

  /// Goes on during [Breaks], such as medicine.
  final bool restless;

  /// Name of the template if its tasks are called differently, see
  /// [TemplateName.name].
  final String label;
  final String? templateId;
  final String? occurrence;
  const Task({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profile,
    required this.title,
    required this.notes,
    this.parentId,
    required this.sort,
    required this.priority,
    required this.status,
    this.closedAt,
    required this.since,
    this.start,
    this.plannedStart,
    this.plannedEnd,
    this.due,
    required this.inToday,
    required this.autoComplete,
    required this.countExternal,
    this.estimate,
    required this.xp,
    required this.xpPart,
    required this.listed,
    required this.isTemplate,
    this.rrule,
    this.repeatFrom,
    required this.afterDone,
    required this.backlog,
    this.pausedUntil,
    required this.restless,
    required this.label,
    this.templateId,
    this.occurrence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profile'] = Variable<String>(profile);
    map['title'] = Variable<String>(title);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['sort'] = Variable<double>(sort);
    map['priority'] = Variable<int>(priority);
    {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<int>(closedAt);
    }
    map['since'] = Variable<int>(since);
    if (!nullToAbsent || start != null) {
      map['start'] = Variable<String>(start);
    }
    if (!nullToAbsent || plannedStart != null) {
      map['planned_start'] = Variable<String>(plannedStart);
    }
    if (!nullToAbsent || plannedEnd != null) {
      map['planned_end'] = Variable<String>(plannedEnd);
    }
    if (!nullToAbsent || due != null) {
      map['due'] = Variable<String>(due);
    }
    map['in_today'] = Variable<bool>(inToday);
    map['auto_complete'] = Variable<bool>(autoComplete);
    map['count_external'] = Variable<bool>(countExternal);
    if (!nullToAbsent || estimate != null) {
      map['estimate'] = Variable<int>(estimate);
    }
    map['xp'] = Variable<int>(xp);
    map['xp_part'] = Variable<double>(xpPart);
    map['listed'] = Variable<bool>(listed);
    map['is_template'] = Variable<bool>(isTemplate);
    if (!nullToAbsent || rrule != null) {
      map['rrule'] = Variable<String>(rrule);
    }
    if (!nullToAbsent || repeatFrom != null) {
      map['repeat_from'] = Variable<String>(repeatFrom);
    }
    map['after_done'] = Variable<bool>(afterDone);
    {
      map['backlog'] = Variable<String>(
        $TasksTable.$converterbacklog.toSql(backlog),
      );
    }
    if (!nullToAbsent || pausedUntil != null) {
      map['paused_until'] = Variable<String>(pausedUntil);
    }
    map['restless'] = Variable<bool>(restless);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<String>(templateId);
    }
    if (!nullToAbsent || occurrence != null) {
      map['occurrence'] = Variable<String>(occurrence);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profile: Value(profile),
      title: Value(title),
      notes: Value(notes),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      sort: Value(sort),
      priority: Value(priority),
      status: Value(status),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      since: Value(since),
      start: start == null && nullToAbsent
          ? const Value.absent()
          : Value(start),
      plannedStart: plannedStart == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedStart),
      plannedEnd: plannedEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedEnd),
      due: due == null && nullToAbsent ? const Value.absent() : Value(due),
      inToday: Value(inToday),
      autoComplete: Value(autoComplete),
      countExternal: Value(countExternal),
      estimate: estimate == null && nullToAbsent
          ? const Value.absent()
          : Value(estimate),
      xp: Value(xp),
      xpPart: Value(xpPart),
      listed: Value(listed),
      isTemplate: Value(isTemplate),
      rrule: rrule == null && nullToAbsent
          ? const Value.absent()
          : Value(rrule),
      repeatFrom: repeatFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatFrom),
      afterDone: Value(afterDone),
      backlog: Value(backlog),
      pausedUntil: pausedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedUntil),
      restless: Value(restless),
      label: Value(label),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      occurrence: occurrence == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrence),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profile: serializer.fromJson<String>(json['profile']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String>(json['notes']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      sort: serializer.fromJson<double>(json['sort']),
      priority: serializer.fromJson<int>(json['priority']),
      status: $TasksTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      closedAt: serializer.fromJson<int?>(json['closedAt']),
      since: serializer.fromJson<int>(json['since']),
      start: serializer.fromJson<String?>(json['start']),
      plannedStart: serializer.fromJson<String?>(json['plannedStart']),
      plannedEnd: serializer.fromJson<String?>(json['plannedEnd']),
      due: serializer.fromJson<String?>(json['due']),
      inToday: serializer.fromJson<bool>(json['inToday']),
      autoComplete: serializer.fromJson<bool>(json['autoComplete']),
      countExternal: serializer.fromJson<bool>(json['countExternal']),
      estimate: serializer.fromJson<int?>(json['estimate']),
      xp: serializer.fromJson<int>(json['xp']),
      xpPart: serializer.fromJson<double>(json['xpPart']),
      listed: serializer.fromJson<bool>(json['listed']),
      isTemplate: serializer.fromJson<bool>(json['isTemplate']),
      rrule: serializer.fromJson<String?>(json['rrule']),
      repeatFrom: serializer.fromJson<String?>(json['repeatFrom']),
      afterDone: serializer.fromJson<bool>(json['afterDone']),
      backlog: $TasksTable.$converterbacklog.fromJson(
        serializer.fromJson<String>(json['backlog']),
      ),
      pausedUntil: serializer.fromJson<String?>(json['pausedUntil']),
      restless: serializer.fromJson<bool>(json['restless']),
      label: serializer.fromJson<String>(json['label']),
      templateId: serializer.fromJson<String?>(json['templateId']),
      occurrence: serializer.fromJson<String?>(json['occurrence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profile': serializer.toJson<String>(profile),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String>(notes),
      'parentId': serializer.toJson<String?>(parentId),
      'sort': serializer.toJson<double>(sort),
      'priority': serializer.toJson<int>(priority),
      'status': serializer.toJson<String>(
        $TasksTable.$converterstatus.toJson(status),
      ),
      'closedAt': serializer.toJson<int?>(closedAt),
      'since': serializer.toJson<int>(since),
      'start': serializer.toJson<String?>(start),
      'plannedStart': serializer.toJson<String?>(plannedStart),
      'plannedEnd': serializer.toJson<String?>(plannedEnd),
      'due': serializer.toJson<String?>(due),
      'inToday': serializer.toJson<bool>(inToday),
      'autoComplete': serializer.toJson<bool>(autoComplete),
      'countExternal': serializer.toJson<bool>(countExternal),
      'estimate': serializer.toJson<int?>(estimate),
      'xp': serializer.toJson<int>(xp),
      'xpPart': serializer.toJson<double>(xpPart),
      'listed': serializer.toJson<bool>(listed),
      'isTemplate': serializer.toJson<bool>(isTemplate),
      'rrule': serializer.toJson<String?>(rrule),
      'repeatFrom': serializer.toJson<String?>(repeatFrom),
      'afterDone': serializer.toJson<bool>(afterDone),
      'backlog': serializer.toJson<String>(
        $TasksTable.$converterbacklog.toJson(backlog),
      ),
      'pausedUntil': serializer.toJson<String?>(pausedUntil),
      'restless': serializer.toJson<bool>(restless),
      'label': serializer.toJson<String>(label),
      'templateId': serializer.toJson<String?>(templateId),
      'occurrence': serializer.toJson<String?>(occurrence),
    };
  }

  Task copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profile,
    String? title,
    String? notes,
    Value<String?> parentId = const Value.absent(),
    double? sort,
    int? priority,
    Status? status,
    Value<int?> closedAt = const Value.absent(),
    int? since,
    Value<String?> start = const Value.absent(),
    Value<String?> plannedStart = const Value.absent(),
    Value<String?> plannedEnd = const Value.absent(),
    Value<String?> due = const Value.absent(),
    bool? inToday,
    bool? autoComplete,
    bool? countExternal,
    Value<int?> estimate = const Value.absent(),
    int? xp,
    double? xpPart,
    bool? listed,
    bool? isTemplate,
    Value<String?> rrule = const Value.absent(),
    Value<String?> repeatFrom = const Value.absent(),
    bool? afterDone,
    Backlog? backlog,
    Value<String?> pausedUntil = const Value.absent(),
    bool? restless,
    String? label,
    Value<String?> templateId = const Value.absent(),
    Value<String?> occurrence = const Value.absent(),
  }) => Task(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profile: profile ?? this.profile,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    parentId: parentId.present ? parentId.value : this.parentId,
    sort: sort ?? this.sort,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    since: since ?? this.since,
    start: start.present ? start.value : this.start,
    plannedStart: plannedStart.present ? plannedStart.value : this.plannedStart,
    plannedEnd: plannedEnd.present ? plannedEnd.value : this.plannedEnd,
    due: due.present ? due.value : this.due,
    inToday: inToday ?? this.inToday,
    autoComplete: autoComplete ?? this.autoComplete,
    countExternal: countExternal ?? this.countExternal,
    estimate: estimate.present ? estimate.value : this.estimate,
    xp: xp ?? this.xp,
    xpPart: xpPart ?? this.xpPart,
    listed: listed ?? this.listed,
    isTemplate: isTemplate ?? this.isTemplate,
    rrule: rrule.present ? rrule.value : this.rrule,
    repeatFrom: repeatFrom.present ? repeatFrom.value : this.repeatFrom,
    afterDone: afterDone ?? this.afterDone,
    backlog: backlog ?? this.backlog,
    pausedUntil: pausedUntil.present ? pausedUntil.value : this.pausedUntil,
    restless: restless ?? this.restless,
    label: label ?? this.label,
    templateId: templateId.present ? templateId.value : this.templateId,
    occurrence: occurrence.present ? occurrence.value : this.occurrence,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profile: data.profile.present ? data.profile.value : this.profile,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      sort: data.sort.present ? data.sort.value : this.sort,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      since: data.since.present ? data.since.value : this.since,
      start: data.start.present ? data.start.value : this.start,
      plannedStart: data.plannedStart.present
          ? data.plannedStart.value
          : this.plannedStart,
      plannedEnd: data.plannedEnd.present
          ? data.plannedEnd.value
          : this.plannedEnd,
      due: data.due.present ? data.due.value : this.due,
      inToday: data.inToday.present ? data.inToday.value : this.inToday,
      autoComplete: data.autoComplete.present
          ? data.autoComplete.value
          : this.autoComplete,
      countExternal: data.countExternal.present
          ? data.countExternal.value
          : this.countExternal,
      estimate: data.estimate.present ? data.estimate.value : this.estimate,
      xp: data.xp.present ? data.xp.value : this.xp,
      xpPart: data.xpPart.present ? data.xpPart.value : this.xpPart,
      listed: data.listed.present ? data.listed.value : this.listed,
      isTemplate: data.isTemplate.present
          ? data.isTemplate.value
          : this.isTemplate,
      rrule: data.rrule.present ? data.rrule.value : this.rrule,
      repeatFrom: data.repeatFrom.present
          ? data.repeatFrom.value
          : this.repeatFrom,
      afterDone: data.afterDone.present ? data.afterDone.value : this.afterDone,
      backlog: data.backlog.present ? data.backlog.value : this.backlog,
      pausedUntil: data.pausedUntil.present
          ? data.pausedUntil.value
          : this.pausedUntil,
      restless: data.restless.present ? data.restless.value : this.restless,
      label: data.label.present ? data.label.value : this.label,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      occurrence: data.occurrence.present
          ? data.occurrence.value
          : this.occurrence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('closedAt: $closedAt, ')
          ..write('since: $since, ')
          ..write('start: $start, ')
          ..write('plannedStart: $plannedStart, ')
          ..write('plannedEnd: $plannedEnd, ')
          ..write('due: $due, ')
          ..write('inToday: $inToday, ')
          ..write('autoComplete: $autoComplete, ')
          ..write('countExternal: $countExternal, ')
          ..write('estimate: $estimate, ')
          ..write('xp: $xp, ')
          ..write('xpPart: $xpPart, ')
          ..write('listed: $listed, ')
          ..write('isTemplate: $isTemplate, ')
          ..write('rrule: $rrule, ')
          ..write('repeatFrom: $repeatFrom, ')
          ..write('afterDone: $afterDone, ')
          ..write('backlog: $backlog, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('restless: $restless, ')
          ..write('label: $label, ')
          ..write('templateId: $templateId, ')
          ..write('occurrence: $occurrence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    deleted,
    meta,
    profile,
    title,
    notes,
    parentId,
    sort,
    priority,
    status,
    closedAt,
    since,
    start,
    plannedStart,
    plannedEnd,
    due,
    inToday,
    autoComplete,
    countExternal,
    estimate,
    xp,
    xpPart,
    listed,
    isTemplate,
    rrule,
    repeatFrom,
    afterDone,
    backlog,
    pausedUntil,
    restless,
    label,
    templateId,
    occurrence,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profile == this.profile &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.parentId == this.parentId &&
          other.sort == this.sort &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.closedAt == this.closedAt &&
          other.since == this.since &&
          other.start == this.start &&
          other.plannedStart == this.plannedStart &&
          other.plannedEnd == this.plannedEnd &&
          other.due == this.due &&
          other.inToday == this.inToday &&
          other.autoComplete == this.autoComplete &&
          other.countExternal == this.countExternal &&
          other.estimate == this.estimate &&
          other.xp == this.xp &&
          other.xpPart == this.xpPart &&
          other.listed == this.listed &&
          other.isTemplate == this.isTemplate &&
          other.rrule == this.rrule &&
          other.repeatFrom == this.repeatFrom &&
          other.afterDone == this.afterDone &&
          other.backlog == this.backlog &&
          other.pausedUntil == this.pausedUntil &&
          other.restless == this.restless &&
          other.label == this.label &&
          other.templateId == this.templateId &&
          other.occurrence == this.occurrence);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profile;
  final Value<String> title;
  final Value<String> notes;
  final Value<String?> parentId;
  final Value<double> sort;
  final Value<int> priority;
  final Value<Status> status;
  final Value<int?> closedAt;
  final Value<int> since;
  final Value<String?> start;
  final Value<String?> plannedStart;
  final Value<String?> plannedEnd;
  final Value<String?> due;
  final Value<bool> inToday;
  final Value<bool> autoComplete;
  final Value<bool> countExternal;
  final Value<int?> estimate;
  final Value<int> xp;
  final Value<double> xpPart;
  final Value<bool> listed;
  final Value<bool> isTemplate;
  final Value<String?> rrule;
  final Value<String?> repeatFrom;
  final Value<bool> afterDone;
  final Value<Backlog> backlog;
  final Value<String?> pausedUntil;
  final Value<bool> restless;
  final Value<String> label;
  final Value<String?> templateId;
  final Value<String?> occurrence;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.since = const Value.absent(),
    this.start = const Value.absent(),
    this.plannedStart = const Value.absent(),
    this.plannedEnd = const Value.absent(),
    this.due = const Value.absent(),
    this.inToday = const Value.absent(),
    this.autoComplete = const Value.absent(),
    this.countExternal = const Value.absent(),
    this.estimate = const Value.absent(),
    this.xp = const Value.absent(),
    this.xpPart = const Value.absent(),
    this.listed = const Value.absent(),
    this.isTemplate = const Value.absent(),
    this.rrule = const Value.absent(),
    this.repeatFrom = const Value.absent(),
    this.afterDone = const Value.absent(),
    this.backlog = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.restless = const Value.absent(),
    this.label = const Value.absent(),
    this.templateId = const Value.absent(),
    this.occurrence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.since = const Value.absent(),
    this.start = const Value.absent(),
    this.plannedStart = const Value.absent(),
    this.plannedEnd = const Value.absent(),
    this.due = const Value.absent(),
    this.inToday = const Value.absent(),
    this.autoComplete = const Value.absent(),
    this.countExternal = const Value.absent(),
    this.estimate = const Value.absent(),
    this.xp = const Value.absent(),
    this.xpPart = const Value.absent(),
    this.listed = const Value.absent(),
    this.isTemplate = const Value.absent(),
    this.rrule = const Value.absent(),
    this.repeatFrom = const Value.absent(),
    this.afterDone = const Value.absent(),
    this.backlog = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.restless = const Value.absent(),
    this.label = const Value.absent(),
    this.templateId = const Value.absent(),
    this.occurrence = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profile,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? parentId,
    Expression<double>? sort,
    Expression<int>? priority,
    Expression<String>? status,
    Expression<int>? closedAt,
    Expression<int>? since,
    Expression<String>? start,
    Expression<String>? plannedStart,
    Expression<String>? plannedEnd,
    Expression<String>? due,
    Expression<bool>? inToday,
    Expression<bool>? autoComplete,
    Expression<bool>? countExternal,
    Expression<int>? estimate,
    Expression<int>? xp,
    Expression<double>? xpPart,
    Expression<bool>? listed,
    Expression<bool>? isTemplate,
    Expression<String>? rrule,
    Expression<String>? repeatFrom,
    Expression<bool>? afterDone,
    Expression<String>? backlog,
    Expression<String>? pausedUntil,
    Expression<bool>? restless,
    Expression<String>? label,
    Expression<String>? templateId,
    Expression<String>? occurrence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profile != null) 'profile': profile,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (parentId != null) 'parent_id': parentId,
      if (sort != null) 'sort': sort,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (closedAt != null) 'closed_at': closedAt,
      if (since != null) 'since': since,
      if (start != null) 'start': start,
      if (plannedStart != null) 'planned_start': plannedStart,
      if (plannedEnd != null) 'planned_end': plannedEnd,
      if (due != null) 'due': due,
      if (inToday != null) 'in_today': inToday,
      if (autoComplete != null) 'auto_complete': autoComplete,
      if (countExternal != null) 'count_external': countExternal,
      if (estimate != null) 'estimate': estimate,
      if (xp != null) 'xp': xp,
      if (xpPart != null) 'xp_part': xpPart,
      if (listed != null) 'listed': listed,
      if (isTemplate != null) 'is_template': isTemplate,
      if (rrule != null) 'rrule': rrule,
      if (repeatFrom != null) 'repeat_from': repeatFrom,
      if (afterDone != null) 'after_done': afterDone,
      if (backlog != null) 'backlog': backlog,
      if (pausedUntil != null) 'paused_until': pausedUntil,
      if (restless != null) 'restless': restless,
      if (label != null) 'label': label,
      if (templateId != null) 'template_id': templateId,
      if (occurrence != null) 'occurrence': occurrence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profile,
    Value<String>? title,
    Value<String>? notes,
    Value<String?>? parentId,
    Value<double>? sort,
    Value<int>? priority,
    Value<Status>? status,
    Value<int?>? closedAt,
    Value<int>? since,
    Value<String?>? start,
    Value<String?>? plannedStart,
    Value<String?>? plannedEnd,
    Value<String?>? due,
    Value<bool>? inToday,
    Value<bool>? autoComplete,
    Value<bool>? countExternal,
    Value<int?>? estimate,
    Value<int>? xp,
    Value<double>? xpPart,
    Value<bool>? listed,
    Value<bool>? isTemplate,
    Value<String?>? rrule,
    Value<String?>? repeatFrom,
    Value<bool>? afterDone,
    Value<Backlog>? backlog,
    Value<String?>? pausedUntil,
    Value<bool>? restless,
    Value<String>? label,
    Value<String?>? templateId,
    Value<String?>? occurrence,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profile: profile ?? this.profile,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      parentId: parentId ?? this.parentId,
      sort: sort ?? this.sort,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      closedAt: closedAt ?? this.closedAt,
      since: since ?? this.since,
      start: start ?? this.start,
      plannedStart: plannedStart ?? this.plannedStart,
      plannedEnd: plannedEnd ?? this.plannedEnd,
      due: due ?? this.due,
      inToday: inToday ?? this.inToday,
      autoComplete: autoComplete ?? this.autoComplete,
      countExternal: countExternal ?? this.countExternal,
      estimate: estimate ?? this.estimate,
      xp: xp ?? this.xp,
      xpPart: xpPart ?? this.xpPart,
      listed: listed ?? this.listed,
      isTemplate: isTemplate ?? this.isTemplate,
      rrule: rrule ?? this.rrule,
      repeatFrom: repeatFrom ?? this.repeatFrom,
      afterDone: afterDone ?? this.afterDone,
      backlog: backlog ?? this.backlog,
      pausedUntil: pausedUntil ?? this.pausedUntil,
      restless: restless ?? this.restless,
      label: label ?? this.label,
      templateId: templateId ?? this.templateId,
      occurrence: occurrence ?? this.occurrence,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TasksTable.$converterstatus.toSql(status.value),
      );
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<int>(closedAt.value);
    }
    if (since.present) {
      map['since'] = Variable<int>(since.value);
    }
    if (start.present) {
      map['start'] = Variable<String>(start.value);
    }
    if (plannedStart.present) {
      map['planned_start'] = Variable<String>(plannedStart.value);
    }
    if (plannedEnd.present) {
      map['planned_end'] = Variable<String>(plannedEnd.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    if (inToday.present) {
      map['in_today'] = Variable<bool>(inToday.value);
    }
    if (autoComplete.present) {
      map['auto_complete'] = Variable<bool>(autoComplete.value);
    }
    if (countExternal.present) {
      map['count_external'] = Variable<bool>(countExternal.value);
    }
    if (estimate.present) {
      map['estimate'] = Variable<int>(estimate.value);
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (xpPart.present) {
      map['xp_part'] = Variable<double>(xpPart.value);
    }
    if (listed.present) {
      map['listed'] = Variable<bool>(listed.value);
    }
    if (isTemplate.present) {
      map['is_template'] = Variable<bool>(isTemplate.value);
    }
    if (rrule.present) {
      map['rrule'] = Variable<String>(rrule.value);
    }
    if (repeatFrom.present) {
      map['repeat_from'] = Variable<String>(repeatFrom.value);
    }
    if (afterDone.present) {
      map['after_done'] = Variable<bool>(afterDone.value);
    }
    if (backlog.present) {
      map['backlog'] = Variable<String>(
        $TasksTable.$converterbacklog.toSql(backlog.value),
      );
    }
    if (pausedUntil.present) {
      map['paused_until'] = Variable<String>(pausedUntil.value);
    }
    if (restless.present) {
      map['restless'] = Variable<bool>(restless.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (occurrence.present) {
      map['occurrence'] = Variable<String>(occurrence.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('closedAt: $closedAt, ')
          ..write('since: $since, ')
          ..write('start: $start, ')
          ..write('plannedStart: $plannedStart, ')
          ..write('plannedEnd: $plannedEnd, ')
          ..write('due: $due, ')
          ..write('inToday: $inToday, ')
          ..write('autoComplete: $autoComplete, ')
          ..write('countExternal: $countExternal, ')
          ..write('estimate: $estimate, ')
          ..write('xp: $xp, ')
          ..write('xpPart: $xpPart, ')
          ..write('listed: $listed, ')
          ..write('isTemplate: $isTemplate, ')
          ..write('rrule: $rrule, ')
          ..write('repeatFrom: $repeatFrom, ')
          ..write('afterDone: $afterDone, ')
          ..write('backlog: $backlog, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('restless: $restless, ')
          ..write('label: $label, ')
          ..write('templateId: $templateId, ')
          ..write('occurrence: $occurrence, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskListsTable extends TaskLists
    with TableInfo<$TaskListsTable, TaskList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profileMeta = const VerificationMeta(
    'profile',
  );
  @override
  late final GeneratedColumn<String> profile = GeneratedColumn<String>(
    'profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('list'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF0F766E),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _defaultsIdMeta = const VerificationMeta(
    'defaultsId',
  );
  @override
  late final GeneratedColumn<String> defaultsId = GeneratedColumn<String>(
    'defaults_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profile,
    folderId,
    name,
    icon,
    color,
    parentId,
    sort,
    defaultsId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('defaults_id')) {
      context.handle(
        _defaultsIdMeta,
        defaultsId.isAcceptableOrUnknown(data['defaults_id']!, _defaultsIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      defaultsId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defaults_id'],
      ),
    );
  }

  @override
  $TaskListsTable createAlias(String alias) {
    return $TaskListsTable(attachedDatabase, alias);
  }
}

class TaskList extends DataClass implements Insertable<TaskList> {
  final String id;
  final bool deleted;
  final String meta;
  final String profile;
  final String? folderId;
  final String name;
  final String icon;
  final int color;
  final String? parentId;
  final double sort;

  /// The template that fills in new tasks of this list by itself.
  final String? defaultsId;
  const TaskList({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profile,
    this.folderId,
    required this.name,
    required this.icon,
    required this.color,
    this.parentId,
    required this.sort,
    this.defaultsId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profile'] = Variable<String>(profile);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['sort'] = Variable<double>(sort);
    if (!nullToAbsent || defaultsId != null) {
      map['defaults_id'] = Variable<String>(defaultsId);
    }
    return map;
  }

  TaskListsCompanion toCompanion(bool nullToAbsent) {
    return TaskListsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profile: Value(profile),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      sort: Value(sort),
      defaultsId: defaultsId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultsId),
    );
  }

  factory TaskList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskList(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profile: serializer.fromJson<String>(json['profile']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      sort: serializer.fromJson<double>(json['sort']),
      defaultsId: serializer.fromJson<String?>(json['defaultsId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profile': serializer.toJson<String>(profile),
      'folderId': serializer.toJson<String?>(folderId),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'parentId': serializer.toJson<String?>(parentId),
      'sort': serializer.toJson<double>(sort),
      'defaultsId': serializer.toJson<String?>(defaultsId),
    };
  }

  TaskList copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profile,
    Value<String?> folderId = const Value.absent(),
    String? name,
    String? icon,
    int? color,
    Value<String?> parentId = const Value.absent(),
    double? sort,
    Value<String?> defaultsId = const Value.absent(),
  }) => TaskList(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profile: profile ?? this.profile,
    folderId: folderId.present ? folderId.value : this.folderId,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    parentId: parentId.present ? parentId.value : this.parentId,
    sort: sort ?? this.sort,
    defaultsId: defaultsId.present ? defaultsId.value : this.defaultsId,
  );
  TaskList copyWithCompanion(TaskListsCompanion data) {
    return TaskList(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profile: data.profile.present ? data.profile.value : this.profile,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      sort: data.sort.present ? data.sort.value : this.sort,
      defaultsId: data.defaultsId.present
          ? data.defaultsId.value
          : this.defaultsId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskList(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('folderId: $folderId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort, ')
          ..write('defaultsId: $defaultsId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    profile,
    folderId,
    name,
    icon,
    color,
    parentId,
    sort,
    defaultsId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskList &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profile == this.profile &&
          other.folderId == this.folderId &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.parentId == this.parentId &&
          other.sort == this.sort &&
          other.defaultsId == this.defaultsId);
}

class TaskListsCompanion extends UpdateCompanion<TaskList> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profile;
  final Value<String?> folderId;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<String?> parentId;
  final Value<double> sort;
  final Value<String?> defaultsId;
  final Value<int> rowid;
  const TaskListsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.folderId = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.defaultsId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskListsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.folderId = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.defaultsId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<TaskList> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profile,
    Expression<String>? folderId,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<String>? parentId,
    Expression<double>? sort,
    Expression<String>? defaultsId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profile != null) 'profile': profile,
      if (folderId != null) 'folder_id': folderId,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (parentId != null) 'parent_id': parentId,
      if (sort != null) 'sort': sort,
      if (defaultsId != null) 'defaults_id': defaultsId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskListsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profile,
    Value<String?>? folderId,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<String?>? parentId,
    Value<double>? sort,
    Value<String?>? defaultsId,
    Value<int>? rowid,
  }) {
    return TaskListsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profile: profile ?? this.profile,
      folderId: folderId ?? this.folderId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      parentId: parentId ?? this.parentId,
      sort: sort ?? this.sort,
      defaultsId: defaultsId ?? this.defaultsId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (defaultsId.present) {
      map['defaults_id'] = Variable<String>(defaultsId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskListsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('folderId: $folderId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort, ')
          ..write('defaultsId: $defaultsId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListEntriesTable extends ListEntries
    with TableInfo<$ListEntriesTable, ListEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    taskId,
    listId,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $ListEntriesTable createAlias(String alias) {
    return $ListEntriesTable(attachedDatabase, alias);
  }
}

class ListEntry extends DataClass implements Insertable<ListEntry> {
  final String id;
  final bool deleted;
  final String meta;
  final String taskId;
  final String listId;
  final double sort;
  const ListEntry({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.taskId,
    required this.listId,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['task_id'] = Variable<String>(taskId);
    map['list_id'] = Variable<String>(listId);
    map['sort'] = Variable<double>(sort);
    return map;
  }

  ListEntriesCompanion toCompanion(bool nullToAbsent) {
    return ListEntriesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      taskId: Value(taskId),
      listId: Value(listId),
      sort: Value(sort),
    );
  }

  factory ListEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListEntry(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      taskId: serializer.fromJson<String>(json['taskId']),
      listId: serializer.fromJson<String>(json['listId']),
      sort: serializer.fromJson<double>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'taskId': serializer.toJson<String>(taskId),
      'listId': serializer.toJson<String>(listId),
      'sort': serializer.toJson<double>(sort),
    };
  }

  ListEntry copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? taskId,
    String? listId,
    double? sort,
  }) => ListEntry(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    taskId: taskId ?? this.taskId,
    listId: listId ?? this.listId,
    sort: sort ?? this.sort,
  );
  ListEntry copyWithCompanion(ListEntriesCompanion data) {
    return ListEntry(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      listId: data.listId.present ? data.listId.value : this.listId,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListEntry(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('listId: $listId, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, taskId, listId, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListEntry &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.taskId == this.taskId &&
          other.listId == this.listId &&
          other.sort == this.sort);
}

class ListEntriesCompanion extends UpdateCompanion<ListEntry> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> taskId;
  final Value<String> listId;
  final Value<double> sort;
  final Value<int> rowid;
  const ListEntriesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.listId = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListEntriesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.listId = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<ListEntry> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? taskId,
    Expression<String>? listId,
    Expression<double>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (taskId != null) 'task_id': taskId,
      if (listId != null) 'list_id': listId,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListEntriesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? taskId,
    Value<String>? listId,
    Value<double>? sort,
    Value<int>? rowid,
  }) {
    return ListEntriesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      taskId: taskId ?? this.taskId,
      listId: listId ?? this.listId,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListEntriesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('listId: $listId, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, Activity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profilesMeta = const VerificationMeta(
    'profiles',
  );
  @override
  late final GeneratedColumn<String> profiles = GeneratedColumn<String>(
    'profiles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('run'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF0F766E),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _useSetsMeta = const VerificationMeta(
    'useSets',
  );
  @override
  late final GeneratedColumn<bool> useSets = GeneratedColumn<bool>(
    'use_sets',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use_sets" IN (0, 1))',
    ),
  );
  static const VerificationMeta _restMeta = const VerificationMeta('rest');
  @override
  late final GeneratedColumn<int> rest = GeneratedColumn<int>(
    'rest',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _derivedMeta = const VerificationMeta(
    'derived',
  );
  @override
  late final GeneratedColumn<String> derived = GeneratedColumn<String>(
    'derived',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profiles,
    folderId,
    name,
    notes,
    icon,
    color,
    archived,
    useSets,
    rest,
    derived,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<Activity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profiles')) {
      context.handle(
        _profilesMeta,
        profiles.isAcceptableOrUnknown(data['profiles']!, _profilesMeta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('use_sets')) {
      context.handle(
        _useSetsMeta,
        useSets.isAcceptableOrUnknown(data['use_sets']!, _useSetsMeta),
      );
    }
    if (data.containsKey('rest')) {
      context.handle(
        _restMeta,
        rest.isAcceptableOrUnknown(data['rest']!, _restMeta),
      );
    }
    if (data.containsKey('derived')) {
      context.handle(
        _derivedMeta,
        derived.isAcceptableOrUnknown(data['derived']!, _derivedMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Activity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Activity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profiles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profiles'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      useSets: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use_sets'],
      ),
      rest: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest'],
      ),
      derived: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}derived'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class Activity extends DataClass implements Insertable<Activity> {
  final String id;
  final bool deleted;
  final String meta;
  final String profiles;
  final String? folderId;
  final String name;
  final String notes;
  final String icon;
  final int color;
  final bool archived;

  /// Whether the tracking window offers sets, null lets the metrics decide.
  final bool? useSets;

  /// Seconds to rest after each set, null for no break.
  final int? rest;

  /// Names of the [Derived] values it shows, separated by spaces. Null for the
  /// usual ones.
  final String? derived;
  final double sort;
  const Activity({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profiles,
    this.folderId,
    required this.name,
    required this.notes,
    required this.icon,
    required this.color,
    required this.archived,
    this.useSets,
    this.rest,
    this.derived,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profiles'] = Variable<String>(profiles);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    map['name'] = Variable<String>(name);
    map['notes'] = Variable<String>(notes);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || useSets != null) {
      map['use_sets'] = Variable<bool>(useSets);
    }
    if (!nullToAbsent || rest != null) {
      map['rest'] = Variable<int>(rest);
    }
    if (!nullToAbsent || derived != null) {
      map['derived'] = Variable<String>(derived);
    }
    map['sort'] = Variable<double>(sort);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profiles: Value(profiles),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      name: Value(name),
      notes: Value(notes),
      icon: Value(icon),
      color: Value(color),
      archived: Value(archived),
      useSets: useSets == null && nullToAbsent
          ? const Value.absent()
          : Value(useSets),
      rest: rest == null && nullToAbsent ? const Value.absent() : Value(rest),
      derived: derived == null && nullToAbsent
          ? const Value.absent()
          : Value(derived),
      sort: Value(sort),
    );
  }

  factory Activity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Activity(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profiles: serializer.fromJson<String>(json['profiles']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String>(json['notes']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      archived: serializer.fromJson<bool>(json['archived']),
      useSets: serializer.fromJson<bool?>(json['useSets']),
      rest: serializer.fromJson<int?>(json['rest']),
      derived: serializer.fromJson<String?>(json['derived']),
      sort: serializer.fromJson<double>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profiles': serializer.toJson<String>(profiles),
      'folderId': serializer.toJson<String?>(folderId),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String>(notes),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'archived': serializer.toJson<bool>(archived),
      'useSets': serializer.toJson<bool?>(useSets),
      'rest': serializer.toJson<int?>(rest),
      'derived': serializer.toJson<String?>(derived),
      'sort': serializer.toJson<double>(sort),
    };
  }

  Activity copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profiles,
    Value<String?> folderId = const Value.absent(),
    String? name,
    String? notes,
    String? icon,
    int? color,
    bool? archived,
    Value<bool?> useSets = const Value.absent(),
    Value<int?> rest = const Value.absent(),
    Value<String?> derived = const Value.absent(),
    double? sort,
  }) => Activity(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profiles: profiles ?? this.profiles,
    folderId: folderId.present ? folderId.value : this.folderId,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    archived: archived ?? this.archived,
    useSets: useSets.present ? useSets.value : this.useSets,
    rest: rest.present ? rest.value : this.rest,
    derived: derived.present ? derived.value : this.derived,
    sort: sort ?? this.sort,
  );
  Activity copyWithCompanion(ActivitiesCompanion data) {
    return Activity(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profiles: data.profiles.present ? data.profiles.value : this.profiles,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      archived: data.archived.present ? data.archived.value : this.archived,
      useSets: data.useSets.present ? data.useSets.value : this.useSets,
      rest: data.rest.present ? data.rest.value : this.rest,
      derived: data.derived.present ? data.derived.value : this.derived,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Activity(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('folderId: $folderId, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('archived: $archived, ')
          ..write('useSets: $useSets, ')
          ..write('rest: $rest, ')
          ..write('derived: $derived, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    profiles,
    folderId,
    name,
    notes,
    icon,
    color,
    archived,
    useSets,
    rest,
    derived,
    sort,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Activity &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profiles == this.profiles &&
          other.folderId == this.folderId &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.archived == this.archived &&
          other.useSets == this.useSets &&
          other.rest == this.rest &&
          other.derived == this.derived &&
          other.sort == this.sort);
}

class ActivitiesCompanion extends UpdateCompanion<Activity> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profiles;
  final Value<String?> folderId;
  final Value<String> name;
  final Value<String> notes;
  final Value<String> icon;
  final Value<int> color;
  final Value<bool> archived;
  final Value<bool?> useSets;
  final Value<int?> rest;
  final Value<String?> derived;
  final Value<double> sort;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.folderId = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.archived = const Value.absent(),
    this.useSets = const Value.absent(),
    this.rest = const Value.absent(),
    this.derived = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.folderId = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.archived = const Value.absent(),
    this.useSets = const Value.absent(),
    this.rest = const Value.absent(),
    this.derived = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Activity> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profiles,
    Expression<String>? folderId,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<bool>? archived,
    Expression<bool>? useSets,
    Expression<int>? rest,
    Expression<String>? derived,
    Expression<double>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profiles != null) 'profiles': profiles,
      if (folderId != null) 'folder_id': folderId,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (archived != null) 'archived': archived,
      if (useSets != null) 'use_sets': useSets,
      if (rest != null) 'rest': rest,
      if (derived != null) 'derived': derived,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profiles,
    Value<String?>? folderId,
    Value<String>? name,
    Value<String>? notes,
    Value<String>? icon,
    Value<int>? color,
    Value<bool>? archived,
    Value<bool?>? useSets,
    Value<int?>? rest,
    Value<String?>? derived,
    Value<double>? sort,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profiles: profiles ?? this.profiles,
      folderId: folderId ?? this.folderId,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      archived: archived ?? this.archived,
      useSets: useSets ?? this.useSets,
      rest: rest ?? this.rest,
      derived: derived ?? this.derived,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profiles.present) {
      map['profiles'] = Variable<String>(profiles.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (useSets.present) {
      map['use_sets'] = Variable<bool>(useSets.value);
    }
    if (rest.present) {
      map['rest'] = Variable<int>(rest.value);
    }
    if (derived.present) {
      map['derived'] = Variable<String>(derived.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('folderId: $folderId, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('archived: $archived, ')
          ..write('useSets: $useSets, ')
          ..write('rest: $rest, ')
          ..write('derived: $derived, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetricsTable extends Metrics with TableInfo<$MetricsTable, Metric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Dimension, String> dimension =
      GeneratedColumn<String>(
        'dimension',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('count'),
      ).withConverter<Dimension>($MetricsTable.$converterdimension);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Aggregation, String> aggregation =
      GeneratedColumn<String>(
        'aggregation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('sum'),
      ).withConverter<Aggregation>($MetricsTable.$converteraggregation);
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MetricKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('amount'),
      ).withConverter<MetricKind>($MetricsTable.$converterkind);
  static const VerificationMeta _answersMeta = const VerificationMeta(
    'answers',
  );
  @override
  late final GeneratedColumn<String> answers = GeneratedColumn<String>(
    'answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _endDayMeta = const VerificationMeta('endDay');
  @override
  late final GeneratedColumn<bool> endDay = GeneratedColumn<bool>(
    'end_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("end_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    name,
    dimension,
    unit,
    aggregation,
    sort,
    kind,
    answers,
    endDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<Metric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('answers')) {
      context.handle(
        _answersMeta,
        answers.isAcceptableOrUnknown(data['answers']!, _answersMeta),
      );
    }
    if (data.containsKey('end_day')) {
      context.handle(
        _endDayMeta,
        endDay.isAcceptableOrUnknown(data['end_day']!, _endDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Metric map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Metric(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dimension: $MetricsTable.$converterdimension.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dimension'],
        )!,
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      aggregation: $MetricsTable.$converteraggregation.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aggregation'],
        )!,
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      kind: $MetricsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      answers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers'],
      )!,
      endDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}end_day'],
      )!,
    );
  }

  @override
  $MetricsTable createAlias(String alias) {
    return $MetricsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Dimension, String, String> $converterdimension =
      const EnumNameConverter<Dimension>(Dimension.values);
  static JsonTypeConverter2<Aggregation, String, String> $converteraggregation =
      const EnumNameConverter<Aggregation>(Aggregation.values);
  static JsonTypeConverter2<MetricKind, String, String> $converterkind =
      const EnumNameConverter<MetricKind>(MetricKind.values);
}

class Metric extends DataClass implements Insertable<Metric> {
  final String id;
  final bool deleted;
  final String meta;
  final String name;
  final Dimension dimension;

  /// Display unit, a key of [Dimension.units] or a free label for counts.
  final String unit;
  final Aggregation aggregation;
  final double sort;

  /// Everything but amounts is answered, see `Answers`.
  final MetricKind kind;

  /// Names of the answers, one per line. Entries hold their position.
  final String answers;

  /// Entries count for the day on which they end, such as the night for the
  /// day after it.
  final bool endDay;
  const Metric({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.name,
    required this.dimension,
    required this.unit,
    required this.aggregation,
    required this.sort,
    required this.kind,
    required this.answers,
    required this.endDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['name'] = Variable<String>(name);
    {
      map['dimension'] = Variable<String>(
        $MetricsTable.$converterdimension.toSql(dimension),
      );
    }
    map['unit'] = Variable<String>(unit);
    {
      map['aggregation'] = Variable<String>(
        $MetricsTable.$converteraggregation.toSql(aggregation),
      );
    }
    map['sort'] = Variable<double>(sort);
    {
      map['kind'] = Variable<String>($MetricsTable.$converterkind.toSql(kind));
    }
    map['answers'] = Variable<String>(answers);
    map['end_day'] = Variable<bool>(endDay);
    return map;
  }

  MetricsCompanion toCompanion(bool nullToAbsent) {
    return MetricsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      name: Value(name),
      dimension: Value(dimension),
      unit: Value(unit),
      aggregation: Value(aggregation),
      sort: Value(sort),
      kind: Value(kind),
      answers: Value(answers),
      endDay: Value(endDay),
    );
  }

  factory Metric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Metric(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      name: serializer.fromJson<String>(json['name']),
      dimension: $MetricsTable.$converterdimension.fromJson(
        serializer.fromJson<String>(json['dimension']),
      ),
      unit: serializer.fromJson<String>(json['unit']),
      aggregation: $MetricsTable.$converteraggregation.fromJson(
        serializer.fromJson<String>(json['aggregation']),
      ),
      sort: serializer.fromJson<double>(json['sort']),
      kind: $MetricsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      answers: serializer.fromJson<String>(json['answers']),
      endDay: serializer.fromJson<bool>(json['endDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'name': serializer.toJson<String>(name),
      'dimension': serializer.toJson<String>(
        $MetricsTable.$converterdimension.toJson(dimension),
      ),
      'unit': serializer.toJson<String>(unit),
      'aggregation': serializer.toJson<String>(
        $MetricsTable.$converteraggregation.toJson(aggregation),
      ),
      'sort': serializer.toJson<double>(sort),
      'kind': serializer.toJson<String>(
        $MetricsTable.$converterkind.toJson(kind),
      ),
      'answers': serializer.toJson<String>(answers),
      'endDay': serializer.toJson<bool>(endDay),
    };
  }

  Metric copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? name,
    Dimension? dimension,
    String? unit,
    Aggregation? aggregation,
    double? sort,
    MetricKind? kind,
    String? answers,
    bool? endDay,
  }) => Metric(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    name: name ?? this.name,
    dimension: dimension ?? this.dimension,
    unit: unit ?? this.unit,
    aggregation: aggregation ?? this.aggregation,
    sort: sort ?? this.sort,
    kind: kind ?? this.kind,
    answers: answers ?? this.answers,
    endDay: endDay ?? this.endDay,
  );
  Metric copyWithCompanion(MetricsCompanion data) {
    return Metric(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      name: data.name.present ? data.name.value : this.name,
      dimension: data.dimension.present ? data.dimension.value : this.dimension,
      unit: data.unit.present ? data.unit.value : this.unit,
      aggregation: data.aggregation.present
          ? data.aggregation.value
          : this.aggregation,
      sort: data.sort.present ? data.sort.value : this.sort,
      kind: data.kind.present ? data.kind.value : this.kind,
      answers: data.answers.present ? data.answers.value : this.answers,
      endDay: data.endDay.present ? data.endDay.value : this.endDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Metric(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('dimension: $dimension, ')
          ..write('unit: $unit, ')
          ..write('aggregation: $aggregation, ')
          ..write('sort: $sort, ')
          ..write('kind: $kind, ')
          ..write('answers: $answers, ')
          ..write('endDay: $endDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    name,
    dimension,
    unit,
    aggregation,
    sort,
    kind,
    answers,
    endDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Metric &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.name == this.name &&
          other.dimension == this.dimension &&
          other.unit == this.unit &&
          other.aggregation == this.aggregation &&
          other.sort == this.sort &&
          other.kind == this.kind &&
          other.answers == this.answers &&
          other.endDay == this.endDay);
}

class MetricsCompanion extends UpdateCompanion<Metric> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> name;
  final Value<Dimension> dimension;
  final Value<String> unit;
  final Value<Aggregation> aggregation;
  final Value<double> sort;
  final Value<MetricKind> kind;
  final Value<String> answers;
  final Value<bool> endDay;
  final Value<int> rowid;
  const MetricsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.dimension = const Value.absent(),
    this.unit = const Value.absent(),
    this.aggregation = const Value.absent(),
    this.sort = const Value.absent(),
    this.kind = const Value.absent(),
    this.answers = const Value.absent(),
    this.endDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetricsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.dimension = const Value.absent(),
    this.unit = const Value.absent(),
    this.aggregation = const Value.absent(),
    this.sort = const Value.absent(),
    this.kind = const Value.absent(),
    this.answers = const Value.absent(),
    this.endDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Metric> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? name,
    Expression<String>? dimension,
    Expression<String>? unit,
    Expression<String>? aggregation,
    Expression<double>? sort,
    Expression<String>? kind,
    Expression<String>? answers,
    Expression<bool>? endDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (name != null) 'name': name,
      if (dimension != null) 'dimension': dimension,
      if (unit != null) 'unit': unit,
      if (aggregation != null) 'aggregation': aggregation,
      if (sort != null) 'sort': sort,
      if (kind != null) 'kind': kind,
      if (answers != null) 'answers': answers,
      if (endDay != null) 'end_day': endDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetricsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? name,
    Value<Dimension>? dimension,
    Value<String>? unit,
    Value<Aggregation>? aggregation,
    Value<double>? sort,
    Value<MetricKind>? kind,
    Value<String>? answers,
    Value<bool>? endDay,
    Value<int>? rowid,
  }) {
    return MetricsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      name: name ?? this.name,
      dimension: dimension ?? this.dimension,
      unit: unit ?? this.unit,
      aggregation: aggregation ?? this.aggregation,
      sort: sort ?? this.sort,
      kind: kind ?? this.kind,
      answers: answers ?? this.answers,
      endDay: endDay ?? this.endDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dimension.present) {
      map['dimension'] = Variable<String>(
        $MetricsTable.$converterdimension.toSql(dimension.value),
      );
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (aggregation.present) {
      map['aggregation'] = Variable<String>(
        $MetricsTable.$converteraggregation.toSql(aggregation.value),
      );
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MetricsTable.$converterkind.toSql(kind.value),
      );
    }
    if (answers.present) {
      map['answers'] = Variable<String>(answers.value);
    }
    if (endDay.present) {
      map['end_day'] = Variable<bool>(endDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetricsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('dimension: $dimension, ')
          ..write('unit: $unit, ')
          ..write('aggregation: $aggregation, ')
          ..write('sort: $sort, ')
          ..write('kind: $kind, ')
          ..write('answers: $answers, ')
          ..write('endDay: $endDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityMetricsTable extends ActivityMetrics
    with TableInfo<$ActivityMetricsTable, ActivityMetric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityMetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _metricIdMeta = const VerificationMeta(
    'metricId',
  );
  @override
  late final GeneratedColumn<String> metricId = GeneratedColumn<String>(
    'metric_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TimeMode, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('stopwatch'),
      ).withConverter<TimeMode>($ActivityMetricsTable.$convertermode);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<String> steps = GeneratedColumn<String>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1 10'),
  );
  static const VerificationMeta _overflowMeta = const VerificationMeta(
    'overflow',
  );
  @override
  late final GeneratedColumn<bool> overflow = GeneratedColumn<bool>(
    'overflow',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("overflow" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _raiseMeta = const VerificationMeta('raise');
  @override
  late final GeneratedColumn<double> raise = GeneratedColumn<double>(
    'raise',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _raiseSetsMeta = const VerificationMeta(
    'raiseSets',
  );
  @override
  late final GeneratedColumn<int> raiseSets = GeneratedColumn<int>(
    'raise_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _raiseAtMeta = const VerificationMeta(
    'raiseAt',
  );
  @override
  late final GeneratedColumn<double> raiseAt = GeneratedColumn<double>(
    'raise_at',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    activityId,
    metricId,
    mode,
    unit,
    steps,
    overflow,
    sort,
    raise,
    raiseSets,
    raiseAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityMetric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('metric_id')) {
      context.handle(
        _metricIdMeta,
        metricId.isAcceptableOrUnknown(data['metric_id']!, _metricIdMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('overflow')) {
      context.handle(
        _overflowMeta,
        overflow.isAcceptableOrUnknown(data['overflow']!, _overflowMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('raise')) {
      context.handle(
        _raiseMeta,
        raise.isAcceptableOrUnknown(data['raise']!, _raiseMeta),
      );
    }
    if (data.containsKey('raise_sets')) {
      context.handle(
        _raiseSetsMeta,
        raiseSets.isAcceptableOrUnknown(data['raise_sets']!, _raiseSetsMeta),
      );
    }
    if (data.containsKey('raise_at')) {
      context.handle(
        _raiseAtMeta,
        raiseAt.isAcceptableOrUnknown(data['raise_at']!, _raiseAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityMetric map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityMetric(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      metricId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_id'],
      )!,
      mode: $ActivityMetricsTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps'],
      )!,
      overflow: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}overflow'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      raise: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}raise'],
      ),
      raiseSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}raise_sets'],
      )!,
      raiseAt: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}raise_at'],
      )!,
    );
  }

  @override
  $ActivityMetricsTable createAlias(String alias) {
    return $ActivityMetricsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TimeMode, String, String> $convertermode =
      const EnumNameConverter<TimeMode>(TimeMode.values);
}

class ActivityMetric extends DataClass implements Insertable<ActivityMetric> {
  final String id;
  final bool deleted;
  final String meta;
  final String activityId;
  final String metricId;
  final TimeMode mode;

  /// Display unit if it differs from the metric, such as m for swimming.
  final String? unit;

  /// Quick buttons in the display unit, separated by spaces.
  final String steps;
  final bool overflow;
  final double sort;

  /// How much more is suggested once [raiseSets] sets were full, see
  /// `suggest`. Null for no suggestion.
  final double? raise;
  final int raiseSets;

  /// What makes a set full, such as 12 repetitions.
  final double raiseAt;
  const ActivityMetric({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.activityId,
    required this.metricId,
    required this.mode,
    this.unit,
    required this.steps,
    required this.overflow,
    required this.sort,
    this.raise,
    required this.raiseSets,
    required this.raiseAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['activity_id'] = Variable<String>(activityId);
    map['metric_id'] = Variable<String>(metricId);
    {
      map['mode'] = Variable<String>(
        $ActivityMetricsTable.$convertermode.toSql(mode),
      );
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    map['steps'] = Variable<String>(steps);
    map['overflow'] = Variable<bool>(overflow);
    map['sort'] = Variable<double>(sort);
    if (!nullToAbsent || raise != null) {
      map['raise'] = Variable<double>(raise);
    }
    map['raise_sets'] = Variable<int>(raiseSets);
    map['raise_at'] = Variable<double>(raiseAt);
    return map;
  }

  ActivityMetricsCompanion toCompanion(bool nullToAbsent) {
    return ActivityMetricsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      activityId: Value(activityId),
      metricId: Value(metricId),
      mode: Value(mode),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      steps: Value(steps),
      overflow: Value(overflow),
      sort: Value(sort),
      raise: raise == null && nullToAbsent
          ? const Value.absent()
          : Value(raise),
      raiseSets: Value(raiseSets),
      raiseAt: Value(raiseAt),
    );
  }

  factory ActivityMetric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityMetric(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      activityId: serializer.fromJson<String>(json['activityId']),
      metricId: serializer.fromJson<String>(json['metricId']),
      mode: $ActivityMetricsTable.$convertermode.fromJson(
        serializer.fromJson<String>(json['mode']),
      ),
      unit: serializer.fromJson<String?>(json['unit']),
      steps: serializer.fromJson<String>(json['steps']),
      overflow: serializer.fromJson<bool>(json['overflow']),
      sort: serializer.fromJson<double>(json['sort']),
      raise: serializer.fromJson<double?>(json['raise']),
      raiseSets: serializer.fromJson<int>(json['raiseSets']),
      raiseAt: serializer.fromJson<double>(json['raiseAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'activityId': serializer.toJson<String>(activityId),
      'metricId': serializer.toJson<String>(metricId),
      'mode': serializer.toJson<String>(
        $ActivityMetricsTable.$convertermode.toJson(mode),
      ),
      'unit': serializer.toJson<String?>(unit),
      'steps': serializer.toJson<String>(steps),
      'overflow': serializer.toJson<bool>(overflow),
      'sort': serializer.toJson<double>(sort),
      'raise': serializer.toJson<double?>(raise),
      'raiseSets': serializer.toJson<int>(raiseSets),
      'raiseAt': serializer.toJson<double>(raiseAt),
    };
  }

  ActivityMetric copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? activityId,
    String? metricId,
    TimeMode? mode,
    Value<String?> unit = const Value.absent(),
    String? steps,
    bool? overflow,
    double? sort,
    Value<double?> raise = const Value.absent(),
    int? raiseSets,
    double? raiseAt,
  }) => ActivityMetric(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    activityId: activityId ?? this.activityId,
    metricId: metricId ?? this.metricId,
    mode: mode ?? this.mode,
    unit: unit.present ? unit.value : this.unit,
    steps: steps ?? this.steps,
    overflow: overflow ?? this.overflow,
    sort: sort ?? this.sort,
    raise: raise.present ? raise.value : this.raise,
    raiseSets: raiseSets ?? this.raiseSets,
    raiseAt: raiseAt ?? this.raiseAt,
  );
  ActivityMetric copyWithCompanion(ActivityMetricsCompanion data) {
    return ActivityMetric(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      metricId: data.metricId.present ? data.metricId.value : this.metricId,
      mode: data.mode.present ? data.mode.value : this.mode,
      unit: data.unit.present ? data.unit.value : this.unit,
      steps: data.steps.present ? data.steps.value : this.steps,
      overflow: data.overflow.present ? data.overflow.value : this.overflow,
      sort: data.sort.present ? data.sort.value : this.sort,
      raise: data.raise.present ? data.raise.value : this.raise,
      raiseSets: data.raiseSets.present ? data.raiseSets.value : this.raiseSets,
      raiseAt: data.raiseAt.present ? data.raiseAt.value : this.raiseAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityMetric(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId, ')
          ..write('mode: $mode, ')
          ..write('unit: $unit, ')
          ..write('steps: $steps, ')
          ..write('overflow: $overflow, ')
          ..write('sort: $sort, ')
          ..write('raise: $raise, ')
          ..write('raiseSets: $raiseSets, ')
          ..write('raiseAt: $raiseAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    activityId,
    metricId,
    mode,
    unit,
    steps,
    overflow,
    sort,
    raise,
    raiseSets,
    raiseAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityMetric &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.activityId == this.activityId &&
          other.metricId == this.metricId &&
          other.mode == this.mode &&
          other.unit == this.unit &&
          other.steps == this.steps &&
          other.overflow == this.overflow &&
          other.sort == this.sort &&
          other.raise == this.raise &&
          other.raiseSets == this.raiseSets &&
          other.raiseAt == this.raiseAt);
}

class ActivityMetricsCompanion extends UpdateCompanion<ActivityMetric> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> activityId;
  final Value<String> metricId;
  final Value<TimeMode> mode;
  final Value<String?> unit;
  final Value<String> steps;
  final Value<bool> overflow;
  final Value<double> sort;
  final Value<double?> raise;
  final Value<int> raiseSets;
  final Value<double> raiseAt;
  final Value<int> rowid;
  const ActivityMetricsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.mode = const Value.absent(),
    this.unit = const Value.absent(),
    this.steps = const Value.absent(),
    this.overflow = const Value.absent(),
    this.sort = const Value.absent(),
    this.raise = const Value.absent(),
    this.raiseSets = const Value.absent(),
    this.raiseAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityMetricsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.mode = const Value.absent(),
    this.unit = const Value.absent(),
    this.steps = const Value.absent(),
    this.overflow = const Value.absent(),
    this.sort = const Value.absent(),
    this.raise = const Value.absent(),
    this.raiseSets = const Value.absent(),
    this.raiseAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<ActivityMetric> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? activityId,
    Expression<String>? metricId,
    Expression<String>? mode,
    Expression<String>? unit,
    Expression<String>? steps,
    Expression<bool>? overflow,
    Expression<double>? sort,
    Expression<double>? raise,
    Expression<int>? raiseSets,
    Expression<double>? raiseAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (activityId != null) 'activity_id': activityId,
      if (metricId != null) 'metric_id': metricId,
      if (mode != null) 'mode': mode,
      if (unit != null) 'unit': unit,
      if (steps != null) 'steps': steps,
      if (overflow != null) 'overflow': overflow,
      if (sort != null) 'sort': sort,
      if (raise != null) 'raise': raise,
      if (raiseSets != null) 'raise_sets': raiseSets,
      if (raiseAt != null) 'raise_at': raiseAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityMetricsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? activityId,
    Value<String>? metricId,
    Value<TimeMode>? mode,
    Value<String?>? unit,
    Value<String>? steps,
    Value<bool>? overflow,
    Value<double>? sort,
    Value<double?>? raise,
    Value<int>? raiseSets,
    Value<double>? raiseAt,
    Value<int>? rowid,
  }) {
    return ActivityMetricsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      activityId: activityId ?? this.activityId,
      metricId: metricId ?? this.metricId,
      mode: mode ?? this.mode,
      unit: unit ?? this.unit,
      steps: steps ?? this.steps,
      overflow: overflow ?? this.overflow,
      sort: sort ?? this.sort,
      raise: raise ?? this.raise,
      raiseSets: raiseSets ?? this.raiseSets,
      raiseAt: raiseAt ?? this.raiseAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (metricId.present) {
      map['metric_id'] = Variable<String>(metricId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $ActivityMetricsTable.$convertermode.toSql(mode.value),
      );
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (steps.present) {
      map['steps'] = Variable<String>(steps.value);
    }
    if (overflow.present) {
      map['overflow'] = Variable<bool>(overflow.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (raise.present) {
      map['raise'] = Variable<double>(raise.value);
    }
    if (raiseSets.present) {
      map['raise_sets'] = Variable<int>(raiseSets.value);
    }
    if (raiseAt.present) {
      map['raise_at'] = Variable<double>(raiseAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityMetricsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId, ')
          ..write('mode: $mode, ')
          ..write('unit: $unit, ')
          ..write('steps: $steps, ')
          ..write('overflow: $overflow, ')
          ..write('sort: $sort, ')
          ..write('raise: $raise, ')
          ..write('raiseSets: $raiseSets, ')
          ..write('raiseAt: $raiseAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TargetsTable extends Targets with TableInfo<$TargetsTable, Target> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _metricIdMeta = const VerificationMeta(
    'metricId',
  );
  @override
  late final GeneratedColumn<String> metricId = GeneratedColumn<String>(
    'metric_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    taskId,
    activityId,
    metricId,
    value,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Target> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('metric_id')) {
      context.handle(
        _metricIdMeta,
        metricId.isAcceptableOrUnknown(data['metric_id']!, _metricIdMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Target map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Target(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      metricId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $TargetsTable createAlias(String alias) {
    return $TargetsTable(attachedDatabase, alias);
  }
}

class Target extends DataClass implements Insertable<Target> {
  final String id;
  final bool deleted;
  final String meta;
  final String taskId;
  final String activityId;
  final String metricId;
  final double value;
  const Target({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.taskId,
    required this.activityId,
    required this.metricId,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['task_id'] = Variable<String>(taskId);
    map['activity_id'] = Variable<String>(activityId);
    map['metric_id'] = Variable<String>(metricId);
    map['value'] = Variable<double>(value);
    return map;
  }

  TargetsCompanion toCompanion(bool nullToAbsent) {
    return TargetsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      taskId: Value(taskId),
      activityId: Value(activityId),
      metricId: Value(metricId),
      value: Value(value),
    );
  }

  factory Target.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Target(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      taskId: serializer.fromJson<String>(json['taskId']),
      activityId: serializer.fromJson<String>(json['activityId']),
      metricId: serializer.fromJson<String>(json['metricId']),
      value: serializer.fromJson<double>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'taskId': serializer.toJson<String>(taskId),
      'activityId': serializer.toJson<String>(activityId),
      'metricId': serializer.toJson<String>(metricId),
      'value': serializer.toJson<double>(value),
    };
  }

  Target copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? taskId,
    String? activityId,
    String? metricId,
    double? value,
  }) => Target(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    taskId: taskId ?? this.taskId,
    activityId: activityId ?? this.activityId,
    metricId: metricId ?? this.metricId,
    value: value ?? this.value,
  );
  Target copyWithCompanion(TargetsCompanion data) {
    return Target(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      metricId: data.metricId.present ? data.metricId.value : this.metricId,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Target(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, taskId, activityId, metricId, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Target &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.taskId == this.taskId &&
          other.activityId == this.activityId &&
          other.metricId == this.metricId &&
          other.value == this.value);
}

class TargetsCompanion extends UpdateCompanion<Target> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> taskId;
  final Value<String> activityId;
  final Value<String> metricId;
  final Value<double> value;
  final Value<int> rowid;
  const TargetsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TargetsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Target> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? taskId,
    Expression<String>? activityId,
    Expression<String>? metricId,
    Expression<double>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (taskId != null) 'task_id': taskId,
      if (activityId != null) 'activity_id': activityId,
      if (metricId != null) 'metric_id': metricId,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TargetsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? taskId,
    Value<String>? activityId,
    Value<String>? metricId,
    Value<double>? value,
    Value<int>? rowid,
  }) {
    return TargetsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      taskId: taskId ?? this.taskId,
      activityId: activityId ?? this.activityId,
      metricId: metricId ?? this.metricId,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (metricId.present) {
      map['metric_id'] = Variable<String>(metricId.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TargetsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, Entry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mergedIntoMeta = const VerificationMeta(
    'mergedInto',
  );
  @override
  late final GeneratedColumn<String> mergedInto = GeneratedColumn<String>(
    'merged_into',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    activityId,
    taskId,
    startedAt,
    endedAt,
    day,
    note,
    source,
    mergedInto,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('merged_into')) {
      context.handle(
        _mergedIntoMeta,
        mergedInto.isAcceptableOrUnknown(data['merged_into']!, _mergedIntoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      ),
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      mergedInto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merged_into'],
      ),
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }
}

class Entry extends DataClass implements Insertable<Entry> {
  final String id;
  final bool deleted;
  final String meta;
  final String? activityId;
  final String? taskId;
  final int startedAt;
  final int endedAt;

  /// Local day the entry belongs to.
  final String day;
  final String note;

  /// Where it was imported from, such as "garmin:123". Empty if it was
  /// entered here.
  final String source;

  /// The entry of the same time that took over the values of this one.
  final String? mergedInto;
  const Entry({
    required this.id,
    required this.deleted,
    required this.meta,
    this.activityId,
    this.taskId,
    required this.startedAt,
    required this.endedAt,
    required this.day,
    required this.note,
    required this.source,
    this.mergedInto,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    if (!nullToAbsent || activityId != null) {
      map['activity_id'] = Variable<String>(activityId);
    }
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    map['started_at'] = Variable<int>(startedAt);
    map['ended_at'] = Variable<int>(endedAt);
    map['day'] = Variable<String>(day);
    map['note'] = Variable<String>(note);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || mergedInto != null) {
      map['merged_into'] = Variable<String>(mergedInto);
    }
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      activityId: activityId == null && nullToAbsent
          ? const Value.absent()
          : Value(activityId),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      day: Value(day),
      note: Value(note),
      source: Value(source),
      mergedInto: mergedInto == null && nullToAbsent
          ? const Value.absent()
          : Value(mergedInto),
    );
  }

  factory Entry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entry(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      activityId: serializer.fromJson<String?>(json['activityId']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int>(json['endedAt']),
      day: serializer.fromJson<String>(json['day']),
      note: serializer.fromJson<String>(json['note']),
      source: serializer.fromJson<String>(json['source']),
      mergedInto: serializer.fromJson<String?>(json['mergedInto']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'activityId': serializer.toJson<String?>(activityId),
      'taskId': serializer.toJson<String?>(taskId),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int>(endedAt),
      'day': serializer.toJson<String>(day),
      'note': serializer.toJson<String>(note),
      'source': serializer.toJson<String>(source),
      'mergedInto': serializer.toJson<String?>(mergedInto),
    };
  }

  Entry copyWith({
    String? id,
    bool? deleted,
    String? meta,
    Value<String?> activityId = const Value.absent(),
    Value<String?> taskId = const Value.absent(),
    int? startedAt,
    int? endedAt,
    String? day,
    String? note,
    String? source,
    Value<String?> mergedInto = const Value.absent(),
  }) => Entry(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    activityId: activityId.present ? activityId.value : this.activityId,
    taskId: taskId.present ? taskId.value : this.taskId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    day: day ?? this.day,
    note: note ?? this.note,
    source: source ?? this.source,
    mergedInto: mergedInto.present ? mergedInto.value : this.mergedInto,
  );
  Entry copyWithCompanion(EntriesCompanion data) {
    return Entry(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      day: data.day.present ? data.day.value : this.day,
      note: data.note.present ? data.note.value : this.note,
      source: data.source.present ? data.source.value : this.source,
      mergedInto: data.mergedInto.present
          ? data.mergedInto.value
          : this.mergedInto,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entry(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('taskId: $taskId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('day: $day, ')
          ..write('note: $note, ')
          ..write('source: $source, ')
          ..write('mergedInto: $mergedInto')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    activityId,
    taskId,
    startedAt,
    endedAt,
    day,
    note,
    source,
    mergedInto,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entry &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.activityId == this.activityId &&
          other.taskId == this.taskId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.day == this.day &&
          other.note == this.note &&
          other.source == this.source &&
          other.mergedInto == this.mergedInto);
}

class EntriesCompanion extends UpdateCompanion<Entry> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String?> activityId;
  final Value<String?> taskId;
  final Value<int> startedAt;
  final Value<int> endedAt;
  final Value<String> day;
  final Value<String> note;
  final Value<String> source;
  final Value<String?> mergedInto;
  final Value<int> rowid;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.mergedInto = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.mergedInto = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Entry> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? activityId,
    Expression<String>? taskId,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<String>? day,
    Expression<String>? note,
    Expression<String>? source,
    Expression<String>? mergedInto,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (activityId != null) 'activity_id': activityId,
      if (taskId != null) 'task_id': taskId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (day != null) 'day': day,
      if (note != null) 'note': note,
      if (source != null) 'source': source,
      if (mergedInto != null) 'merged_into': mergedInto,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String?>? activityId,
    Value<String?>? taskId,
    Value<int>? startedAt,
    Value<int>? endedAt,
    Value<String>? day,
    Value<String>? note,
    Value<String>? source,
    Value<String?>? mergedInto,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      activityId: activityId ?? this.activityId,
      taskId: taskId ?? this.taskId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      day: day ?? this.day,
      note: note ?? this.note,
      source: source ?? this.source,
      mergedInto: mergedInto ?? this.mergedInto,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (mergedInto.present) {
      map['merged_into'] = Variable<String>(mergedInto.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('taskId: $taskId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('day: $day, ')
          ..write('note: $note, ')
          ..write('source: $source, ')
          ..write('mergedInto: $mergedInto, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntryValuesTable extends EntryValues
    with TableInfo<$EntryValuesTable, EntryValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntryValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _metricIdMeta = const VerificationMeta(
    'metricId',
  );
  @override
  late final GeneratedColumn<String> metricId = GeneratedColumn<String>(
    'metric_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _setIndexMeta = const VerificationMeta(
    'setIndex',
  );
  @override
  late final GeneratedColumn<int> setIndex = GeneratedColumn<int>(
    'set_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    entryId,
    metricId,
    setIndex,
    value,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entry_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntryValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    }
    if (data.containsKey('metric_id')) {
      context.handle(
        _metricIdMeta,
        metricId.isAcceptableOrUnknown(data['metric_id']!, _metricIdMeta),
      );
    }
    if (data.containsKey('set_index')) {
      context.handle(
        _setIndexMeta,
        setIndex.isAcceptableOrUnknown(data['set_index']!, _setIndexMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryValue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      metricId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_id'],
      )!,
      setIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_index'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $EntryValuesTable createAlias(String alias) {
    return $EntryValuesTable(attachedDatabase, alias);
  }
}

class EntryValue extends DataClass implements Insertable<EntryValue> {
  final String id;
  final bool deleted;
  final String meta;
  final String entryId;
  final String metricId;
  final int setIndex;
  final double value;
  const EntryValue({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.entryId,
    required this.metricId,
    required this.setIndex,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['entry_id'] = Variable<String>(entryId);
    map['metric_id'] = Variable<String>(metricId);
    map['set_index'] = Variable<int>(setIndex);
    map['value'] = Variable<double>(value);
    return map;
  }

  EntryValuesCompanion toCompanion(bool nullToAbsent) {
    return EntryValuesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      entryId: Value(entryId),
      metricId: Value(metricId),
      setIndex: Value(setIndex),
      value: Value(value),
    );
  }

  factory EntryValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryValue(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      entryId: serializer.fromJson<String>(json['entryId']),
      metricId: serializer.fromJson<String>(json['metricId']),
      setIndex: serializer.fromJson<int>(json['setIndex']),
      value: serializer.fromJson<double>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'entryId': serializer.toJson<String>(entryId),
      'metricId': serializer.toJson<String>(metricId),
      'setIndex': serializer.toJson<int>(setIndex),
      'value': serializer.toJson<double>(value),
    };
  }

  EntryValue copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? entryId,
    String? metricId,
    int? setIndex,
    double? value,
  }) => EntryValue(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    entryId: entryId ?? this.entryId,
    metricId: metricId ?? this.metricId,
    setIndex: setIndex ?? this.setIndex,
    value: value ?? this.value,
  );
  EntryValue copyWithCompanion(EntryValuesCompanion data) {
    return EntryValue(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      metricId: data.metricId.present ? data.metricId.value : this.metricId,
      setIndex: data.setIndex.present ? data.setIndex.value : this.setIndex,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryValue(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('entryId: $entryId, ')
          ..write('metricId: $metricId, ')
          ..write('setIndex: $setIndex, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, entryId, metricId, setIndex, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryValue &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.entryId == this.entryId &&
          other.metricId == this.metricId &&
          other.setIndex == this.setIndex &&
          other.value == this.value);
}

class EntryValuesCompanion extends UpdateCompanion<EntryValue> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> entryId;
  final Value<String> metricId;
  final Value<int> setIndex;
  final Value<double> value;
  final Value<int> rowid;
  const EntryValuesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.entryId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntryValuesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.entryId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<EntryValue> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? entryId,
    Expression<String>? metricId,
    Expression<int>? setIndex,
    Expression<double>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (entryId != null) 'entry_id': entryId,
      if (metricId != null) 'metric_id': metricId,
      if (setIndex != null) 'set_index': setIndex,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntryValuesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? entryId,
    Value<String>? metricId,
    Value<int>? setIndex,
    Value<double>? value,
    Value<int>? rowid,
  }) {
    return EntryValuesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      entryId: entryId ?? this.entryId,
      metricId: metricId ?? this.metricId,
      setIndex: setIndex ?? this.setIndex,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (metricId.present) {
      map['metric_id'] = Variable<String>(metricId.value);
    }
    if (setIndex.present) {
      map['set_index'] = Variable<int>(setIndex.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntryValuesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('entryId: $entryId, ')
          ..write('metricId: $metricId, ')
          ..write('setIndex: $setIndex, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _runningSinceMeta = const VerificationMeta(
    'runningSince',
  );
  @override
  late final GeneratedColumn<int> runningSince = GeneratedColumn<int>(
    'running_since',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectedMeta = const VerificationMeta(
    'collected',
  );
  @override
  late final GeneratedColumn<int> collected = GeneratedColumn<int>(
    'collected',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TimeMode, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('stopwatch'),
      ).withConverter<TimeMode>($SessionsTable.$convertermode);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _overflowMeta = const VerificationMeta(
    'overflow',
  );
  @override
  late final GeneratedColumn<bool> overflow = GeneratedColumn<bool>(
    'overflow',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("overflow" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _draftMeta = const VerificationMeta('draft');
  @override
  late final GeneratedColumn<String> draft = GeneratedColumn<String>(
    'draft',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<String> sets = GeneratedColumn<String>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _restUntilMeta = const VerificationMeta(
    'restUntil',
  );
  @override
  late final GeneratedColumn<int> restUntil = GeneratedColumn<int>(
    'rest_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planMeta = const VerificationMeta('plan');
  @override
  late final GeneratedColumn<String> plan = GeneratedColumn<String>(
    'plan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<int> phase = GeneratedColumn<int>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _logMeta = const VerificationMeta('log');
  @override
  late final GeneratedColumn<String> log = GeneratedColumn<String>(
    'log',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _rewardIdMeta = const VerificationMeta(
    'rewardId',
  );
  @override
  late final GeneratedColumn<String> rewardId = GeneratedColumn<String>(
    'reward_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    activityId,
    taskId,
    createdAt,
    runningSince,
    collected,
    mode,
    target,
    overflow,
    draft,
    sets,
    restUntil,
    routineId,
    plan,
    phase,
    log,
    rewardId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('running_since')) {
      context.handle(
        _runningSinceMeta,
        runningSince.isAcceptableOrUnknown(
          data['running_since']!,
          _runningSinceMeta,
        ),
      );
    }
    if (data.containsKey('collected')) {
      context.handle(
        _collectedMeta,
        collected.isAcceptableOrUnknown(data['collected']!, _collectedMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('overflow')) {
      context.handle(
        _overflowMeta,
        overflow.isAcceptableOrUnknown(data['overflow']!, _overflowMeta),
      );
    }
    if (data.containsKey('draft')) {
      context.handle(
        _draftMeta,
        draft.isAcceptableOrUnknown(data['draft']!, _draftMeta),
      );
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    }
    if (data.containsKey('rest_until')) {
      context.handle(
        _restUntilMeta,
        restUntil.isAcceptableOrUnknown(data['rest_until']!, _restUntilMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    if (data.containsKey('plan')) {
      context.handle(
        _planMeta,
        plan.isAcceptableOrUnknown(data['plan']!, _planMeta),
      );
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    }
    if (data.containsKey('log')) {
      context.handle(
        _logMeta,
        log.isAcceptableOrUnknown(data['log']!, _logMeta),
      );
    }
    if (data.containsKey('reward_id')) {
      context.handle(
        _rewardIdMeta,
        rewardId.isAcceptableOrUnknown(data['reward_id']!, _rewardIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      ),
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      runningSince: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}running_since'],
      ),
      collected: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collected'],
      )!,
      mode: $SessionsTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target'],
      ),
      overflow: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}overflow'],
      )!,
      draft: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft'],
      )!,
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sets'],
      )!,
      restUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_until'],
      ),
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      ),
      plan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}phase'],
      )!,
      log: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log'],
      )!,
      rewardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_id'],
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TimeMode, String, String> $convertermode =
      const EnumNameConverter<TimeMode>(TimeMode.values);
}

class Session extends DataClass implements Insertable<Session> {
  final String id;
  final bool deleted;
  final String meta;
  final String? activityId;
  final String? taskId;
  final int createdAt;

  /// Start of the running stretch, null while paused.
  final int? runningSince;

  /// Milliseconds collected before [runningSince].
  final int collected;
  final TimeMode mode;

  /// Timer length in seconds.
  final double? target;
  final bool overflow;

  /// JSON object: metric id to value in the base unit.
  final String draft;

  /// Finished sets, a JSON list of objects like [draft].
  final String sets;

  /// End of the break after a set (UTC milliseconds).
  final int? restUntil;
  final String? routineId;

  /// All phases as they were at the start, see `Phase`.
  final String plan;
  final int phase;

  /// JSON object: position in [plan] to what was done there, see `Done`.
  final String log;

  /// The reward whose time runs here.
  final String? rewardId;
  const Session({
    required this.id,
    required this.deleted,
    required this.meta,
    this.activityId,
    this.taskId,
    required this.createdAt,
    this.runningSince,
    required this.collected,
    required this.mode,
    this.target,
    required this.overflow,
    required this.draft,
    required this.sets,
    this.restUntil,
    this.routineId,
    required this.plan,
    required this.phase,
    required this.log,
    this.rewardId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    if (!nullToAbsent || activityId != null) {
      map['activity_id'] = Variable<String>(activityId);
    }
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || runningSince != null) {
      map['running_since'] = Variable<int>(runningSince);
    }
    map['collected'] = Variable<int>(collected);
    {
      map['mode'] = Variable<String>($SessionsTable.$convertermode.toSql(mode));
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<double>(target);
    }
    map['overflow'] = Variable<bool>(overflow);
    map['draft'] = Variable<String>(draft);
    map['sets'] = Variable<String>(sets);
    if (!nullToAbsent || restUntil != null) {
      map['rest_until'] = Variable<int>(restUntil);
    }
    if (!nullToAbsent || routineId != null) {
      map['routine_id'] = Variable<String>(routineId);
    }
    map['plan'] = Variable<String>(plan);
    map['phase'] = Variable<int>(phase);
    map['log'] = Variable<String>(log);
    if (!nullToAbsent || rewardId != null) {
      map['reward_id'] = Variable<String>(rewardId);
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      activityId: activityId == null && nullToAbsent
          ? const Value.absent()
          : Value(activityId),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
      createdAt: Value(createdAt),
      runningSince: runningSince == null && nullToAbsent
          ? const Value.absent()
          : Value(runningSince),
      collected: Value(collected),
      mode: Value(mode),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      overflow: Value(overflow),
      draft: Value(draft),
      sets: Value(sets),
      restUntil: restUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(restUntil),
      routineId: routineId == null && nullToAbsent
          ? const Value.absent()
          : Value(routineId),
      plan: Value(plan),
      phase: Value(phase),
      log: Value(log),
      rewardId: rewardId == null && nullToAbsent
          ? const Value.absent()
          : Value(rewardId),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      activityId: serializer.fromJson<String?>(json['activityId']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      runningSince: serializer.fromJson<int?>(json['runningSince']),
      collected: serializer.fromJson<int>(json['collected']),
      mode: $SessionsTable.$convertermode.fromJson(
        serializer.fromJson<String>(json['mode']),
      ),
      target: serializer.fromJson<double?>(json['target']),
      overflow: serializer.fromJson<bool>(json['overflow']),
      draft: serializer.fromJson<String>(json['draft']),
      sets: serializer.fromJson<String>(json['sets']),
      restUntil: serializer.fromJson<int?>(json['restUntil']),
      routineId: serializer.fromJson<String?>(json['routineId']),
      plan: serializer.fromJson<String>(json['plan']),
      phase: serializer.fromJson<int>(json['phase']),
      log: serializer.fromJson<String>(json['log']),
      rewardId: serializer.fromJson<String?>(json['rewardId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'activityId': serializer.toJson<String?>(activityId),
      'taskId': serializer.toJson<String?>(taskId),
      'createdAt': serializer.toJson<int>(createdAt),
      'runningSince': serializer.toJson<int?>(runningSince),
      'collected': serializer.toJson<int>(collected),
      'mode': serializer.toJson<String>(
        $SessionsTable.$convertermode.toJson(mode),
      ),
      'target': serializer.toJson<double?>(target),
      'overflow': serializer.toJson<bool>(overflow),
      'draft': serializer.toJson<String>(draft),
      'sets': serializer.toJson<String>(sets),
      'restUntil': serializer.toJson<int?>(restUntil),
      'routineId': serializer.toJson<String?>(routineId),
      'plan': serializer.toJson<String>(plan),
      'phase': serializer.toJson<int>(phase),
      'log': serializer.toJson<String>(log),
      'rewardId': serializer.toJson<String?>(rewardId),
    };
  }

  Session copyWith({
    String? id,
    bool? deleted,
    String? meta,
    Value<String?> activityId = const Value.absent(),
    Value<String?> taskId = const Value.absent(),
    int? createdAt,
    Value<int?> runningSince = const Value.absent(),
    int? collected,
    TimeMode? mode,
    Value<double?> target = const Value.absent(),
    bool? overflow,
    String? draft,
    String? sets,
    Value<int?> restUntil = const Value.absent(),
    Value<String?> routineId = const Value.absent(),
    String? plan,
    int? phase,
    String? log,
    Value<String?> rewardId = const Value.absent(),
  }) => Session(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    activityId: activityId.present ? activityId.value : this.activityId,
    taskId: taskId.present ? taskId.value : this.taskId,
    createdAt: createdAt ?? this.createdAt,
    runningSince: runningSince.present ? runningSince.value : this.runningSince,
    collected: collected ?? this.collected,
    mode: mode ?? this.mode,
    target: target.present ? target.value : this.target,
    overflow: overflow ?? this.overflow,
    draft: draft ?? this.draft,
    sets: sets ?? this.sets,
    restUntil: restUntil.present ? restUntil.value : this.restUntil,
    routineId: routineId.present ? routineId.value : this.routineId,
    plan: plan ?? this.plan,
    phase: phase ?? this.phase,
    log: log ?? this.log,
    rewardId: rewardId.present ? rewardId.value : this.rewardId,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      runningSince: data.runningSince.present
          ? data.runningSince.value
          : this.runningSince,
      collected: data.collected.present ? data.collected.value : this.collected,
      mode: data.mode.present ? data.mode.value : this.mode,
      target: data.target.present ? data.target.value : this.target,
      overflow: data.overflow.present ? data.overflow.value : this.overflow,
      draft: data.draft.present ? data.draft.value : this.draft,
      sets: data.sets.present ? data.sets.value : this.sets,
      restUntil: data.restUntil.present ? data.restUntil.value : this.restUntil,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      plan: data.plan.present ? data.plan.value : this.plan,
      phase: data.phase.present ? data.phase.value : this.phase,
      log: data.log.present ? data.log.value : this.log,
      rewardId: data.rewardId.present ? data.rewardId.value : this.rewardId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('taskId: $taskId, ')
          ..write('createdAt: $createdAt, ')
          ..write('runningSince: $runningSince, ')
          ..write('collected: $collected, ')
          ..write('mode: $mode, ')
          ..write('target: $target, ')
          ..write('overflow: $overflow, ')
          ..write('draft: $draft, ')
          ..write('sets: $sets, ')
          ..write('restUntil: $restUntil, ')
          ..write('routineId: $routineId, ')
          ..write('plan: $plan, ')
          ..write('phase: $phase, ')
          ..write('log: $log, ')
          ..write('rewardId: $rewardId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    activityId,
    taskId,
    createdAt,
    runningSince,
    collected,
    mode,
    target,
    overflow,
    draft,
    sets,
    restUntil,
    routineId,
    plan,
    phase,
    log,
    rewardId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.activityId == this.activityId &&
          other.taskId == this.taskId &&
          other.createdAt == this.createdAt &&
          other.runningSince == this.runningSince &&
          other.collected == this.collected &&
          other.mode == this.mode &&
          other.target == this.target &&
          other.overflow == this.overflow &&
          other.draft == this.draft &&
          other.sets == this.sets &&
          other.restUntil == this.restUntil &&
          other.routineId == this.routineId &&
          other.plan == this.plan &&
          other.phase == this.phase &&
          other.log == this.log &&
          other.rewardId == this.rewardId);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String?> activityId;
  final Value<String?> taskId;
  final Value<int> createdAt;
  final Value<int?> runningSince;
  final Value<int> collected;
  final Value<TimeMode> mode;
  final Value<double?> target;
  final Value<bool> overflow;
  final Value<String> draft;
  final Value<String> sets;
  final Value<int?> restUntil;
  final Value<String?> routineId;
  final Value<String> plan;
  final Value<int> phase;
  final Value<String> log;
  final Value<String?> rewardId;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.runningSince = const Value.absent(),
    this.collected = const Value.absent(),
    this.mode = const Value.absent(),
    this.target = const Value.absent(),
    this.overflow = const Value.absent(),
    this.draft = const Value.absent(),
    this.sets = const Value.absent(),
    this.restUntil = const Value.absent(),
    this.routineId = const Value.absent(),
    this.plan = const Value.absent(),
    this.phase = const Value.absent(),
    this.log = const Value.absent(),
    this.rewardId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.runningSince = const Value.absent(),
    this.collected = const Value.absent(),
    this.mode = const Value.absent(),
    this.target = const Value.absent(),
    this.overflow = const Value.absent(),
    this.draft = const Value.absent(),
    this.sets = const Value.absent(),
    this.restUntil = const Value.absent(),
    this.routineId = const Value.absent(),
    this.plan = const Value.absent(),
    this.phase = const Value.absent(),
    this.log = const Value.absent(),
    this.rewardId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Session> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? activityId,
    Expression<String>? taskId,
    Expression<int>? createdAt,
    Expression<int>? runningSince,
    Expression<int>? collected,
    Expression<String>? mode,
    Expression<double>? target,
    Expression<bool>? overflow,
    Expression<String>? draft,
    Expression<String>? sets,
    Expression<int>? restUntil,
    Expression<String>? routineId,
    Expression<String>? plan,
    Expression<int>? phase,
    Expression<String>? log,
    Expression<String>? rewardId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (activityId != null) 'activity_id': activityId,
      if (taskId != null) 'task_id': taskId,
      if (createdAt != null) 'created_at': createdAt,
      if (runningSince != null) 'running_since': runningSince,
      if (collected != null) 'collected': collected,
      if (mode != null) 'mode': mode,
      if (target != null) 'target': target,
      if (overflow != null) 'overflow': overflow,
      if (draft != null) 'draft': draft,
      if (sets != null) 'sets': sets,
      if (restUntil != null) 'rest_until': restUntil,
      if (routineId != null) 'routine_id': routineId,
      if (plan != null) 'plan': plan,
      if (phase != null) 'phase': phase,
      if (log != null) 'log': log,
      if (rewardId != null) 'reward_id': rewardId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String?>? activityId,
    Value<String?>? taskId,
    Value<int>? createdAt,
    Value<int?>? runningSince,
    Value<int>? collected,
    Value<TimeMode>? mode,
    Value<double?>? target,
    Value<bool>? overflow,
    Value<String>? draft,
    Value<String>? sets,
    Value<int?>? restUntil,
    Value<String?>? routineId,
    Value<String>? plan,
    Value<int>? phase,
    Value<String>? log,
    Value<String?>? rewardId,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      activityId: activityId ?? this.activityId,
      taskId: taskId ?? this.taskId,
      createdAt: createdAt ?? this.createdAt,
      runningSince: runningSince ?? this.runningSince,
      collected: collected ?? this.collected,
      mode: mode ?? this.mode,
      target: target ?? this.target,
      overflow: overflow ?? this.overflow,
      draft: draft ?? this.draft,
      sets: sets ?? this.sets,
      restUntil: restUntil ?? this.restUntil,
      routineId: routineId ?? this.routineId,
      plan: plan ?? this.plan,
      phase: phase ?? this.phase,
      log: log ?? this.log,
      rewardId: rewardId ?? this.rewardId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (runningSince.present) {
      map['running_since'] = Variable<int>(runningSince.value);
    }
    if (collected.present) {
      map['collected'] = Variable<int>(collected.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $SessionsTable.$convertermode.toSql(mode.value),
      );
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (overflow.present) {
      map['overflow'] = Variable<bool>(overflow.value);
    }
    if (draft.present) {
      map['draft'] = Variable<String>(draft.value);
    }
    if (sets.present) {
      map['sets'] = Variable<String>(sets.value);
    }
    if (restUntil.present) {
      map['rest_until'] = Variable<int>(restUntil.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (plan.present) {
      map['plan'] = Variable<String>(plan.value);
    }
    if (phase.present) {
      map['phase'] = Variable<int>(phase.value);
    }
    if (log.present) {
      map['log'] = Variable<String>(log.value);
    }
    if (rewardId.present) {
      map['reward_id'] = Variable<String>(rewardId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('taskId: $taskId, ')
          ..write('createdAt: $createdAt, ')
          ..write('runningSince: $runningSince, ')
          ..write('collected: $collected, ')
          ..write('mode: $mode, ')
          ..write('target: $target, ')
          ..write('overflow: $overflow, ')
          ..write('draft: $draft, ')
          ..write('sets: $sets, ')
          ..write('restUntil: $restUntil, ')
          ..write('routineId: $routineId, ')
          ..write('plan: $plan, ')
          ..write('phase: $phase, ')
          ..write('log: $log, ')
          ..write('rewardId: $rewardId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, deleted, meta, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String id;
  final bool deleted;
  final String meta;
  final String value;
  const Setting({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      value: Value(value),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? id, bool? deleted, String? meta, String? value}) =>
      Setting(
        id: id ?? this.id,
        deleted: deleted ?? this.deleted,
        meta: meta ?? this.meta,
        value: value ?? this.value,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Setting> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<String> at = GeneratedColumn<String>(
    'at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Anchor?, String> anchor =
      GeneratedColumn<String>(
        'anchor',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Anchor?>($RemindersTable.$converteranchorn);
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _snoozedMeta = const VerificationMeta(
    'snoozed',
  );
  @override
  late final GeneratedColumn<int> snoozed = GeneratedColumn<int>(
    'snoozed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _everyMeta = const VerificationMeta('every');
  @override
  late final GeneratedColumn<int> every = GeneratedColumn<int>(
    'every',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    taskId,
    at,
    anchor,
    minutes,
    snoozed,
    every,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('snoozed')) {
      context.handle(
        _snoozedMeta,
        snoozed.isAcceptableOrUnknown(data['snoozed']!, _snoozedMeta),
      );
    }
    if (data.containsKey('every')) {
      context.handle(
        _everyMeta,
        every.isAcceptableOrUnknown(data['every']!, _everyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}at'],
      ),
      anchor: $RemindersTable.$converteranchorn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}anchor'],
        ),
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      snoozed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snoozed'],
      ),
      every: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every'],
      ),
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Anchor, String, String> $converteranchor =
      const EnumNameConverter<Anchor>(Anchor.values);
  static JsonTypeConverter2<Anchor?, String?, String?> $converteranchorn =
      JsonTypeConverter2.asNullable($converteranchor);
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final String id;
  final bool deleted;
  final String meta;
  final String taskId;
  final String? at;
  final Anchor? anchor;
  final int minutes;

  /// Rings again at this time (UTC milliseconds).
  final int? snoozed;

  /// Rings again after so many minutes until the task is closed.
  final int? every;
  const Reminder({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.taskId,
    this.at,
    this.anchor,
    required this.minutes,
    this.snoozed,
    this.every,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['task_id'] = Variable<String>(taskId);
    if (!nullToAbsent || at != null) {
      map['at'] = Variable<String>(at);
    }
    if (!nullToAbsent || anchor != null) {
      map['anchor'] = Variable<String>(
        $RemindersTable.$converteranchorn.toSql(anchor),
      );
    }
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || snoozed != null) {
      map['snoozed'] = Variable<int>(snoozed);
    }
    if (!nullToAbsent || every != null) {
      map['every'] = Variable<int>(every);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      taskId: Value(taskId),
      at: at == null && nullToAbsent ? const Value.absent() : Value(at),
      anchor: anchor == null && nullToAbsent
          ? const Value.absent()
          : Value(anchor),
      minutes: Value(minutes),
      snoozed: snoozed == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozed),
      every: every == null && nullToAbsent
          ? const Value.absent()
          : Value(every),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      taskId: serializer.fromJson<String>(json['taskId']),
      at: serializer.fromJson<String?>(json['at']),
      anchor: $RemindersTable.$converteranchorn.fromJson(
        serializer.fromJson<String?>(json['anchor']),
      ),
      minutes: serializer.fromJson<int>(json['minutes']),
      snoozed: serializer.fromJson<int?>(json['snoozed']),
      every: serializer.fromJson<int?>(json['every']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'taskId': serializer.toJson<String>(taskId),
      'at': serializer.toJson<String?>(at),
      'anchor': serializer.toJson<String?>(
        $RemindersTable.$converteranchorn.toJson(anchor),
      ),
      'minutes': serializer.toJson<int>(minutes),
      'snoozed': serializer.toJson<int?>(snoozed),
      'every': serializer.toJson<int?>(every),
    };
  }

  Reminder copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? taskId,
    Value<String?> at = const Value.absent(),
    Value<Anchor?> anchor = const Value.absent(),
    int? minutes,
    Value<int?> snoozed = const Value.absent(),
    Value<int?> every = const Value.absent(),
  }) => Reminder(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    taskId: taskId ?? this.taskId,
    at: at.present ? at.value : this.at,
    anchor: anchor.present ? anchor.value : this.anchor,
    minutes: minutes ?? this.minutes,
    snoozed: snoozed.present ? snoozed.value : this.snoozed,
    every: every.present ? every.value : this.every,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      at: data.at.present ? data.at.value : this.at,
      anchor: data.anchor.present ? data.anchor.value : this.anchor,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      snoozed: data.snoozed.present ? data.snoozed.value : this.snoozed,
      every: data.every.present ? data.every.value : this.every,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('at: $at, ')
          ..write('anchor: $anchor, ')
          ..write('minutes: $minutes, ')
          ..write('snoozed: $snoozed, ')
          ..write('every: $every')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    taskId,
    at,
    anchor,
    minutes,
    snoozed,
    every,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.taskId == this.taskId &&
          other.at == this.at &&
          other.anchor == this.anchor &&
          other.minutes == this.minutes &&
          other.snoozed == this.snoozed &&
          other.every == this.every);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> taskId;
  final Value<String?> at;
  final Value<Anchor?> anchor;
  final Value<int> minutes;
  final Value<int?> snoozed;
  final Value<int?> every;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.at = const Value.absent(),
    this.anchor = const Value.absent(),
    this.minutes = const Value.absent(),
    this.snoozed = const Value.absent(),
    this.every = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.at = const Value.absent(),
    this.anchor = const Value.absent(),
    this.minutes = const Value.absent(),
    this.snoozed = const Value.absent(),
    this.every = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Reminder> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? taskId,
    Expression<String>? at,
    Expression<String>? anchor,
    Expression<int>? minutes,
    Expression<int>? snoozed,
    Expression<int>? every,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (taskId != null) 'task_id': taskId,
      if (at != null) 'at': at,
      if (anchor != null) 'anchor': anchor,
      if (minutes != null) 'minutes': minutes,
      if (snoozed != null) 'snoozed': snoozed,
      if (every != null) 'every': every,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? taskId,
    Value<String?>? at,
    Value<Anchor?>? anchor,
    Value<int>? minutes,
    Value<int?>? snoozed,
    Value<int?>? every,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      taskId: taskId ?? this.taskId,
      at: at ?? this.at,
      anchor: anchor ?? this.anchor,
      minutes: minutes ?? this.minutes,
      snoozed: snoozed ?? this.snoozed,
      every: every ?? this.every,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (at.present) {
      map['at'] = Variable<String>(at.value);
    }
    if (anchor.present) {
      map['anchor'] = Variable<String>(
        $RemindersTable.$converteranchorn.toSql(anchor.value),
      );
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (snoozed.present) {
      map['snoozed'] = Variable<int>(snoozed.value);
    }
    if (every.present) {
      map['every'] = Variable<int>(every.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('at: $at, ')
          ..write('anchor: $anchor, ')
          ..write('minutes: $minutes, ')
          ..write('snoozed: $snoozed, ')
          ..write('every: $every, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ViewsTable extends Views with TableInfo<$ViewsTable, SavedView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ViewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profileMeta = const VerificationMeta(
    'profile',
  );
  @override
  late final GeneratedColumn<String> profile = GeneratedColumn<String>(
    'profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('filter'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF0F766E),
  );
  static const VerificationMeta _filterMeta = const VerificationMeta('filter');
  @override
  late final GeneratedColumn<String> filter = GeneratedColumn<String>(
    'filter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profile,
    name,
    icon,
    color,
    filter,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'views';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedView> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('filter')) {
      context.handle(
        _filterMeta,
        filter.isAcceptableOrUnknown(data['filter']!, _filterMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedView(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      filter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filter'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $ViewsTable createAlias(String alias) {
    return $ViewsTable(attachedDatabase, alias);
  }
}

class SavedView extends DataClass implements Insertable<SavedView> {
  final String id;
  final bool deleted;
  final String meta;
  final String profile;
  final String name;
  final String icon;
  final int color;
  final String filter;
  final double sort;
  const SavedView({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profile,
    required this.name,
    required this.icon,
    required this.color,
    required this.filter,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profile'] = Variable<String>(profile);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['filter'] = Variable<String>(filter);
    map['sort'] = Variable<double>(sort);
    return map;
  }

  ViewsCompanion toCompanion(bool nullToAbsent) {
    return ViewsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profile: Value(profile),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      filter: Value(filter),
      sort: Value(sort),
    );
  }

  factory SavedView.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedView(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profile: serializer.fromJson<String>(json['profile']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      filter: serializer.fromJson<String>(json['filter']),
      sort: serializer.fromJson<double>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profile': serializer.toJson<String>(profile),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'filter': serializer.toJson<String>(filter),
      'sort': serializer.toJson<double>(sort),
    };
  }

  SavedView copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profile,
    String? name,
    String? icon,
    int? color,
    String? filter,
    double? sort,
  }) => SavedView(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profile: profile ?? this.profile,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
  );
  SavedView copyWithCompanion(ViewsCompanion data) {
    return SavedView(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profile: data.profile.present ? data.profile.value : this.profile,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      filter: data.filter.present ? data.filter.value : this.filter,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedView(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('filter: $filter, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, profile, name, icon, color, filter, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedView &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profile == this.profile &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.filter == this.filter &&
          other.sort == this.sort);
}

class ViewsCompanion extends UpdateCompanion<SavedView> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profile;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<String> filter;
  final Value<double> sort;
  final Value<int> rowid;
  const ViewsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.filter = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ViewsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.filter = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<SavedView> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profile,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<String>? filter,
    Expression<double>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profile != null) 'profile': profile,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (filter != null) 'filter': filter,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ViewsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profile,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<String>? filter,
    Value<double>? sort,
    Value<int>? rowid,
  }) {
    return ViewsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profile: profile ?? this.profile,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (filter.present) {
      map['filter'] = Variable<String>(filter.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ViewsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('filter: $filter, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TriggersTable extends Triggers
    with TableInfo<$TriggersTable, TriggerLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TriggersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Source, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('schedule'),
      ).withConverter<Source>($TriggersTable.$convertersource);
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    templateId,
    taskId,
    at,
    source,
    device,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'triggers';
  @override
  VerificationContext validateIntegrity(
    Insertable<TriggerLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TriggerLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TriggerLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      source: $TriggersTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      )!,
    );
  }

  @override
  $TriggersTable createAlias(String alias) {
    return $TriggersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Source, String, String> $convertersource =
      const EnumNameConverter<Source>(Source.values);
}

class TriggerLog extends DataClass implements Insertable<TriggerLog> {
  final String id;
  final bool deleted;
  final String meta;
  final String templateId;
  final String taskId;
  final int at;
  final Source source;
  final String device;
  const TriggerLog({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.templateId,
    required this.taskId,
    required this.at,
    required this.source,
    required this.device,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['template_id'] = Variable<String>(templateId);
    map['task_id'] = Variable<String>(taskId);
    map['at'] = Variable<int>(at);
    {
      map['source'] = Variable<String>(
        $TriggersTable.$convertersource.toSql(source),
      );
    }
    map['device'] = Variable<String>(device);
    return map;
  }

  TriggersCompanion toCompanion(bool nullToAbsent) {
    return TriggersCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      templateId: Value(templateId),
      taskId: Value(taskId),
      at: Value(at),
      source: Value(source),
      device: Value(device),
    );
  }

  factory TriggerLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TriggerLog(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      templateId: serializer.fromJson<String>(json['templateId']),
      taskId: serializer.fromJson<String>(json['taskId']),
      at: serializer.fromJson<int>(json['at']),
      source: $TriggersTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      device: serializer.fromJson<String>(json['device']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'templateId': serializer.toJson<String>(templateId),
      'taskId': serializer.toJson<String>(taskId),
      'at': serializer.toJson<int>(at),
      'source': serializer.toJson<String>(
        $TriggersTable.$convertersource.toJson(source),
      ),
      'device': serializer.toJson<String>(device),
    };
  }

  TriggerLog copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? templateId,
    String? taskId,
    int? at,
    Source? source,
    String? device,
  }) => TriggerLog(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    templateId: templateId ?? this.templateId,
    taskId: taskId ?? this.taskId,
    at: at ?? this.at,
    source: source ?? this.source,
    device: device ?? this.device,
  );
  TriggerLog copyWithCompanion(TriggersCompanion data) {
    return TriggerLog(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      at: data.at.present ? data.at.value : this.at,
      source: data.source.present ? data.source.value : this.source,
      device: data.device.present ? data.device.value : this.device,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TriggerLog(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('templateId: $templateId, ')
          ..write('taskId: $taskId, ')
          ..write('at: $at, ')
          ..write('source: $source, ')
          ..write('device: $device')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, templateId, taskId, at, source, device);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TriggerLog &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.templateId == this.templateId &&
          other.taskId == this.taskId &&
          other.at == this.at &&
          other.source == this.source &&
          other.device == this.device);
}

class TriggersCompanion extends UpdateCompanion<TriggerLog> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> templateId;
  final Value<String> taskId;
  final Value<int> at;
  final Value<Source> source;
  final Value<String> device;
  final Value<int> rowid;
  const TriggersCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.templateId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.at = const Value.absent(),
    this.source = const Value.absent(),
    this.device = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TriggersCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.templateId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.at = const Value.absent(),
    this.source = const Value.absent(),
    this.device = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<TriggerLog> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? templateId,
    Expression<String>? taskId,
    Expression<int>? at,
    Expression<String>? source,
    Expression<String>? device,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (templateId != null) 'template_id': templateId,
      if (taskId != null) 'task_id': taskId,
      if (at != null) 'at': at,
      if (source != null) 'source': source,
      if (device != null) 'device': device,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TriggersCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? templateId,
    Value<String>? taskId,
    Value<int>? at,
    Value<Source>? source,
    Value<String>? device,
    Value<int>? rowid,
  }) {
    return TriggersCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      templateId: templateId ?? this.templateId,
      taskId: taskId ?? this.taskId,
      at: at ?? this.at,
      source: source ?? this.source,
      device: device ?? this.device,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $TriggersTable.$convertersource.toSql(source.value),
      );
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TriggersCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('templateId: $templateId, ')
          ..write('taskId: $taskId, ')
          ..write('at: $at, ')
          ..write('source: $source, ')
          ..write('device: $device, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profilesMeta = const VerificationMeta(
    'profiles',
  );
  @override
  late final GeneratedColumn<String> profiles = GeneratedColumn<String>(
    'profiles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('currency'),
      ).withConverter<AccountKind>($AccountsTable.$converterkind);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('star'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFFD97706),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _creditMeta = const VerificationMeta('credit');
  @override
  late final GeneratedColumn<double> credit = GeneratedColumn<double>(
    'credit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profiles,
    folderId,
    kind,
    name,
    icon,
    color,
    sort,
    credit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profiles')) {
      context.handle(
        _profilesMeta,
        profiles.isAcceptableOrUnknown(data['profiles']!, _profilesMeta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('credit')) {
      context.handle(
        _creditMeta,
        credit.isAcceptableOrUnknown(data['credit']!, _creditMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profiles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profiles'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      kind: $AccountsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      credit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}credit'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountKind, String, String> $converterkind =
      const EnumNameConverter<AccountKind>(AccountKind.values);
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final bool deleted;
  final String meta;
  final String profiles;
  final String? folderId;
  final AccountKind kind;
  final String name;
  final String icon;
  final int color;
  final double sort;

  /// How far purchases may bring a currency below zero.
  final double credit;
  const Account({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profiles,
    this.folderId,
    required this.kind,
    required this.name,
    required this.icon,
    required this.color,
    required this.sort,
    required this.credit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profiles'] = Variable<String>(profiles);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    {
      map['kind'] = Variable<String>($AccountsTable.$converterkind.toSql(kind));
    }
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['sort'] = Variable<double>(sort);
    map['credit'] = Variable<double>(credit);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profiles: Value(profiles),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      kind: Value(kind),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      sort: Value(sort),
      credit: Value(credit),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profiles: serializer.fromJson<String>(json['profiles']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      kind: $AccountsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      sort: serializer.fromJson<double>(json['sort']),
      credit: serializer.fromJson<double>(json['credit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profiles': serializer.toJson<String>(profiles),
      'folderId': serializer.toJson<String?>(folderId),
      'kind': serializer.toJson<String>(
        $AccountsTable.$converterkind.toJson(kind),
      ),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'sort': serializer.toJson<double>(sort),
      'credit': serializer.toJson<double>(credit),
    };
  }

  Account copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profiles,
    Value<String?> folderId = const Value.absent(),
    AccountKind? kind,
    String? name,
    String? icon,
    int? color,
    double? sort,
    double? credit,
  }) => Account(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profiles: profiles ?? this.profiles,
    folderId: folderId.present ? folderId.value : this.folderId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    sort: sort ?? this.sort,
    credit: credit ?? this.credit,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profiles: data.profiles.present ? data.profiles.value : this.profiles,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      sort: data.sort.present ? data.sort.value : this.sort,
      credit: data.credit.present ? data.credit.value : this.credit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('folderId: $folderId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('credit: $credit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    profiles,
    folderId,
    kind,
    name,
    icon,
    color,
    sort,
    credit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profiles == this.profiles &&
          other.folderId == this.folderId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.sort == this.sort &&
          other.credit == this.credit);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profiles;
  final Value<String?> folderId;
  final Value<AccountKind> kind;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<double> sort;
  final Value<double> credit;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.folderId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.credit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.folderId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.credit = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profiles,
    Expression<String>? folderId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<double>? sort,
    Expression<double>? credit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profiles != null) 'profiles': profiles,
      if (folderId != null) 'folder_id': folderId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (sort != null) 'sort': sort,
      if (credit != null) 'credit': credit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profiles,
    Value<String?>? folderId,
    Value<AccountKind>? kind,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<double>? sort,
    Value<double>? credit,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profiles: profiles ?? this.profiles,
      folderId: folderId ?? this.folderId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sort: sort ?? this.sort,
      credit: credit ?? this.credit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profiles.present) {
      map['profiles'] = Variable<String>(profiles.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AccountsTable.$converterkind.toSql(kind.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (credit.present) {
      map['credit'] = Variable<double>(credit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('folderId: $folderId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('credit: $credit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $YieldsTable extends Yields with TableInfo<$YieldsTable, Yield> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $YieldsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _metricIdMeta = const VerificationMeta(
    'metricId',
  );
  @override
  late final GeneratedColumn<String> metricId = GeneratedColumn<String>(
    'metric_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _exponentMeta = const VerificationMeta(
    'exponent',
  );
  @override
  late final GeneratedColumn<double> exponent = GeneratedColumn<double>(
    'exponent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    owner,
    account,
    amount,
    metricId,
    unit,
    exponent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'yields';
  @override
  VerificationContext validateIntegrity(
    Insertable<Yield> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('metric_id')) {
      context.handle(
        _metricIdMeta,
        metricId.isAcceptableOrUnknown(data['metric_id']!, _metricIdMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('exponent')) {
      context.handle(
        _exponentMeta,
        exponent.isAcceptableOrUnknown(data['exponent']!, _exponentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Yield map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Yield(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      metricId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_id'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      exponent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exponent'],
      )!,
    );
  }

  @override
  $YieldsTable createAlias(String alias) {
    return $YieldsTable(attachedDatabase, alias);
  }
}

class Yield extends DataClass implements Insertable<Yield> {
  final String id;
  final bool deleted;
  final String meta;
  final String owner;
  final String account;
  final double amount;
  final String? metricId;
  final String unit;
  final double exponent;
  const Yield({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.owner,
    required this.account,
    required this.amount,
    this.metricId,
    required this.unit,
    required this.exponent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['owner'] = Variable<String>(owner);
    map['account'] = Variable<String>(account);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || metricId != null) {
      map['metric_id'] = Variable<String>(metricId);
    }
    map['unit'] = Variable<String>(unit);
    map['exponent'] = Variable<double>(exponent);
    return map;
  }

  YieldsCompanion toCompanion(bool nullToAbsent) {
    return YieldsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      owner: Value(owner),
      account: Value(account),
      amount: Value(amount),
      metricId: metricId == null && nullToAbsent
          ? const Value.absent()
          : Value(metricId),
      unit: Value(unit),
      exponent: Value(exponent),
    );
  }

  factory Yield.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Yield(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      owner: serializer.fromJson<String>(json['owner']),
      account: serializer.fromJson<String>(json['account']),
      amount: serializer.fromJson<double>(json['amount']),
      metricId: serializer.fromJson<String?>(json['metricId']),
      unit: serializer.fromJson<String>(json['unit']),
      exponent: serializer.fromJson<double>(json['exponent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'owner': serializer.toJson<String>(owner),
      'account': serializer.toJson<String>(account),
      'amount': serializer.toJson<double>(amount),
      'metricId': serializer.toJson<String?>(metricId),
      'unit': serializer.toJson<String>(unit),
      'exponent': serializer.toJson<double>(exponent),
    };
  }

  Yield copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? owner,
    String? account,
    double? amount,
    Value<String?> metricId = const Value.absent(),
    String? unit,
    double? exponent,
  }) => Yield(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    owner: owner ?? this.owner,
    account: account ?? this.account,
    amount: amount ?? this.amount,
    metricId: metricId.present ? metricId.value : this.metricId,
    unit: unit ?? this.unit,
    exponent: exponent ?? this.exponent,
  );
  Yield copyWithCompanion(YieldsCompanion data) {
    return Yield(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      owner: data.owner.present ? data.owner.value : this.owner,
      account: data.account.present ? data.account.value : this.account,
      amount: data.amount.present ? data.amount.value : this.amount,
      metricId: data.metricId.present ? data.metricId.value : this.metricId,
      unit: data.unit.present ? data.unit.value : this.unit,
      exponent: data.exponent.present ? data.exponent.value : this.exponent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Yield(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('owner: $owner, ')
          ..write('account: $account, ')
          ..write('amount: $amount, ')
          ..write('metricId: $metricId, ')
          ..write('unit: $unit, ')
          ..write('exponent: $exponent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    owner,
    account,
    amount,
    metricId,
    unit,
    exponent,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Yield &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.owner == this.owner &&
          other.account == this.account &&
          other.amount == this.amount &&
          other.metricId == this.metricId &&
          other.unit == this.unit &&
          other.exponent == this.exponent);
}

class YieldsCompanion extends UpdateCompanion<Yield> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> owner;
  final Value<String> account;
  final Value<double> amount;
  final Value<String?> metricId;
  final Value<String> unit;
  final Value<double> exponent;
  final Value<int> rowid;
  const YieldsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.owner = const Value.absent(),
    this.account = const Value.absent(),
    this.amount = const Value.absent(),
    this.metricId = const Value.absent(),
    this.unit = const Value.absent(),
    this.exponent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  YieldsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.owner = const Value.absent(),
    this.account = const Value.absent(),
    this.amount = const Value.absent(),
    this.metricId = const Value.absent(),
    this.unit = const Value.absent(),
    this.exponent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Yield> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? owner,
    Expression<String>? account,
    Expression<double>? amount,
    Expression<String>? metricId,
    Expression<String>? unit,
    Expression<double>? exponent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (owner != null) 'owner': owner,
      if (account != null) 'account': account,
      if (amount != null) 'amount': amount,
      if (metricId != null) 'metric_id': metricId,
      if (unit != null) 'unit': unit,
      if (exponent != null) 'exponent': exponent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  YieldsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? owner,
    Value<String>? account,
    Value<double>? amount,
    Value<String?>? metricId,
    Value<String>? unit,
    Value<double>? exponent,
    Value<int>? rowid,
  }) {
    return YieldsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      owner: owner ?? this.owner,
      account: account ?? this.account,
      amount: amount ?? this.amount,
      metricId: metricId ?? this.metricId,
      unit: unit ?? this.unit,
      exponent: exponent ?? this.exponent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (metricId.present) {
      map['metric_id'] = Variable<String>(metricId.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (exponent.present) {
      map['exponent'] = Variable<double>(exponent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('YieldsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('owner: $owner, ')
          ..write('account: $account, ')
          ..write('amount: $amount, ')
          ..write('metricId: $metricId, ')
          ..write('unit: $unit, ')
          ..write('exponent: $exponent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookingsTable extends Bookings with TableInfo<$BookingsTable, Booking> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    account,
    amount,
    at,
    source,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Booking> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Booking map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Booking(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $BookingsTable createAlias(String alias) {
    return $BookingsTable(attachedDatabase, alias);
  }
}

class Booking extends DataClass implements Insertable<Booking> {
  final String id;
  final bool deleted;
  final String meta;
  final String account;
  final double amount;
  final int at;

  /// Task, entry or purchase.
  final String source;
  final String note;
  const Booking({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.account,
    required this.amount,
    required this.at,
    required this.source,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['account'] = Variable<String>(account);
    map['amount'] = Variable<double>(amount);
    map['at'] = Variable<int>(at);
    map['source'] = Variable<String>(source);
    map['note'] = Variable<String>(note);
    return map;
  }

  BookingsCompanion toCompanion(bool nullToAbsent) {
    return BookingsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      account: Value(account),
      amount: Value(amount),
      at: Value(at),
      source: Value(source),
      note: Value(note),
    );
  }

  factory Booking.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Booking(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      account: serializer.fromJson<String>(json['account']),
      amount: serializer.fromJson<double>(json['amount']),
      at: serializer.fromJson<int>(json['at']),
      source: serializer.fromJson<String>(json['source']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'account': serializer.toJson<String>(account),
      'amount': serializer.toJson<double>(amount),
      'at': serializer.toJson<int>(at),
      'source': serializer.toJson<String>(source),
      'note': serializer.toJson<String>(note),
    };
  }

  Booking copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? account,
    double? amount,
    int? at,
    String? source,
    String? note,
  }) => Booking(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    account: account ?? this.account,
    amount: amount ?? this.amount,
    at: at ?? this.at,
    source: source ?? this.source,
    note: note ?? this.note,
  );
  Booking copyWithCompanion(BookingsCompanion data) {
    return Booking(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      account: data.account.present ? data.account.value : this.account,
      amount: data.amount.present ? data.amount.value : this.amount,
      at: data.at.present ? data.at.value : this.at,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Booking(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('account: $account, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('source: $source, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, account, amount, at, source, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Booking &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.account == this.account &&
          other.amount == this.amount &&
          other.at == this.at &&
          other.source == this.source &&
          other.note == this.note);
}

class BookingsCompanion extends UpdateCompanion<Booking> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> account;
  final Value<double> amount;
  final Value<int> at;
  final Value<String> source;
  final Value<String> note;
  final Value<int> rowid;
  const BookingsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.account = const Value.absent(),
    this.amount = const Value.absent(),
    this.at = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookingsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.account = const Value.absent(),
    this.amount = const Value.absent(),
    this.at = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Booking> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? account,
    Expression<double>? amount,
    Expression<int>? at,
    Expression<String>? source,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (account != null) 'account': account,
      if (amount != null) 'amount': amount,
      if (at != null) 'at': at,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookingsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? account,
    Value<double>? amount,
    Value<int>? at,
    Value<String>? source,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return BookingsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      account: account ?? this.account,
      amount: amount ?? this.amount,
      at: at ?? this.at,
      source: source ?? this.source,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookingsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('account: $account, ')
          ..write('amount: $amount, ')
          ..write('at: $at, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RewardsTable extends Rewards with TableInfo<$RewardsTable, Reward> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RewardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profilesMeta = const VerificationMeta(
    'profiles',
  );
  @override
  late final GeneratedColumn<String> profiles = GeneratedColumn<String>(
    'profiles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gift'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF7C3AED),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _factorMeta = const VerificationMeta('factor');
  @override
  late final GeneratedColumn<double> factor = GeneratedColumn<double>(
    'factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _surchargeMeta = const VerificationMeta(
    'surcharge',
  );
  @override
  late final GeneratedColumn<double> surcharge = GeneratedColumn<double>(
    'surcharge',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _coolDaysMeta = const VerificationMeta(
    'coolDays',
  );
  @override
  late final GeneratedColumn<double> coolDays = GeneratedColumn<double>(
    'cool_days',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  @override
  late final GeneratedColumn<int> stock = GeneratedColumn<int>(
    'stock',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profiles,
    folderId,
    name,
    icon,
    color,
    sort,
    factor,
    surcharge,
    coolDays,
    stock,
    seconds,
    activityId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rewards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reward> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profiles')) {
      context.handle(
        _profilesMeta,
        profiles.isAcceptableOrUnknown(data['profiles']!, _profilesMeta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('factor')) {
      context.handle(
        _factorMeta,
        factor.isAcceptableOrUnknown(data['factor']!, _factorMeta),
      );
    }
    if (data.containsKey('surcharge')) {
      context.handle(
        _surchargeMeta,
        surcharge.isAcceptableOrUnknown(data['surcharge']!, _surchargeMeta),
      );
    }
    if (data.containsKey('cool_days')) {
      context.handle(
        _coolDaysMeta,
        coolDays.isAcceptableOrUnknown(data['cool_days']!, _coolDaysMeta),
      );
    }
    if (data.containsKey('stock')) {
      context.handle(
        _stockMeta,
        stock.isAcceptableOrUnknown(data['stock']!, _stockMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reward map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reward(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profiles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profiles'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      factor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}factor'],
      )!,
      surcharge: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}surcharge'],
      )!,
      coolDays: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cool_days'],
      ),
      stock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      ),
    );
  }

  @override
  $RewardsTable createAlias(String alias) {
    return $RewardsTable(attachedDatabase, alias);
  }
}

class Reward extends DataClass implements Insertable<Reward> {
  final String id;
  final bool deleted;
  final String meta;
  final String profiles;
  final String? folderId;
  final String name;
  final String icon;
  final int color;
  final double sort;

  /// For prices from before version 16, see [Prices.factor].
  final double factor;
  final double surcharge;
  final double? coolDays;

  /// How often it can be bought at all, null for no limit.
  final int? stock;

  /// Using it starts a timer of this length. The time counts for the activity,
  /// if there is one.
  final int? seconds;
  final String? activityId;
  const Reward({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profiles,
    this.folderId,
    required this.name,
    required this.icon,
    required this.color,
    required this.sort,
    required this.factor,
    required this.surcharge,
    this.coolDays,
    this.stock,
    this.seconds,
    this.activityId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profiles'] = Variable<String>(profiles);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['sort'] = Variable<double>(sort);
    map['factor'] = Variable<double>(factor);
    map['surcharge'] = Variable<double>(surcharge);
    if (!nullToAbsent || coolDays != null) {
      map['cool_days'] = Variable<double>(coolDays);
    }
    if (!nullToAbsent || stock != null) {
      map['stock'] = Variable<int>(stock);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    if (!nullToAbsent || activityId != null) {
      map['activity_id'] = Variable<String>(activityId);
    }
    return map;
  }

  RewardsCompanion toCompanion(bool nullToAbsent) {
    return RewardsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profiles: Value(profiles),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      sort: Value(sort),
      factor: Value(factor),
      surcharge: Value(surcharge),
      coolDays: coolDays == null && nullToAbsent
          ? const Value.absent()
          : Value(coolDays),
      stock: stock == null && nullToAbsent
          ? const Value.absent()
          : Value(stock),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      activityId: activityId == null && nullToAbsent
          ? const Value.absent()
          : Value(activityId),
    );
  }

  factory Reward.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reward(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profiles: serializer.fromJson<String>(json['profiles']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      sort: serializer.fromJson<double>(json['sort']),
      factor: serializer.fromJson<double>(json['factor']),
      surcharge: serializer.fromJson<double>(json['surcharge']),
      coolDays: serializer.fromJson<double?>(json['coolDays']),
      stock: serializer.fromJson<int?>(json['stock']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      activityId: serializer.fromJson<String?>(json['activityId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profiles': serializer.toJson<String>(profiles),
      'folderId': serializer.toJson<String?>(folderId),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'sort': serializer.toJson<double>(sort),
      'factor': serializer.toJson<double>(factor),
      'surcharge': serializer.toJson<double>(surcharge),
      'coolDays': serializer.toJson<double?>(coolDays),
      'stock': serializer.toJson<int?>(stock),
      'seconds': serializer.toJson<int?>(seconds),
      'activityId': serializer.toJson<String?>(activityId),
    };
  }

  Reward copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profiles,
    Value<String?> folderId = const Value.absent(),
    String? name,
    String? icon,
    int? color,
    double? sort,
    double? factor,
    double? surcharge,
    Value<double?> coolDays = const Value.absent(),
    Value<int?> stock = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    Value<String?> activityId = const Value.absent(),
  }) => Reward(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profiles: profiles ?? this.profiles,
    folderId: folderId.present ? folderId.value : this.folderId,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    sort: sort ?? this.sort,
    factor: factor ?? this.factor,
    surcharge: surcharge ?? this.surcharge,
    coolDays: coolDays.present ? coolDays.value : this.coolDays,
    stock: stock.present ? stock.value : this.stock,
    seconds: seconds.present ? seconds.value : this.seconds,
    activityId: activityId.present ? activityId.value : this.activityId,
  );
  Reward copyWithCompanion(RewardsCompanion data) {
    return Reward(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profiles: data.profiles.present ? data.profiles.value : this.profiles,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      sort: data.sort.present ? data.sort.value : this.sort,
      factor: data.factor.present ? data.factor.value : this.factor,
      surcharge: data.surcharge.present ? data.surcharge.value : this.surcharge,
      coolDays: data.coolDays.present ? data.coolDays.value : this.coolDays,
      stock: data.stock.present ? data.stock.value : this.stock,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reward(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('folderId: $folderId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('factor: $factor, ')
          ..write('surcharge: $surcharge, ')
          ..write('coolDays: $coolDays, ')
          ..write('stock: $stock, ')
          ..write('seconds: $seconds, ')
          ..write('activityId: $activityId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    profiles,
    folderId,
    name,
    icon,
    color,
    sort,
    factor,
    surcharge,
    coolDays,
    stock,
    seconds,
    activityId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reward &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profiles == this.profiles &&
          other.folderId == this.folderId &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.sort == this.sort &&
          other.factor == this.factor &&
          other.surcharge == this.surcharge &&
          other.coolDays == this.coolDays &&
          other.stock == this.stock &&
          other.seconds == this.seconds &&
          other.activityId == this.activityId);
}

class RewardsCompanion extends UpdateCompanion<Reward> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profiles;
  final Value<String?> folderId;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<double> sort;
  final Value<double> factor;
  final Value<double> surcharge;
  final Value<double?> coolDays;
  final Value<int?> stock;
  final Value<int?> seconds;
  final Value<String?> activityId;
  final Value<int> rowid;
  const RewardsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.folderId = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.factor = const Value.absent(),
    this.surcharge = const Value.absent(),
    this.coolDays = const Value.absent(),
    this.stock = const Value.absent(),
    this.seconds = const Value.absent(),
    this.activityId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RewardsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.folderId = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.factor = const Value.absent(),
    this.surcharge = const Value.absent(),
    this.coolDays = const Value.absent(),
    this.stock = const Value.absent(),
    this.seconds = const Value.absent(),
    this.activityId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Reward> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profiles,
    Expression<String>? folderId,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<double>? sort,
    Expression<double>? factor,
    Expression<double>? surcharge,
    Expression<double>? coolDays,
    Expression<int>? stock,
    Expression<int>? seconds,
    Expression<String>? activityId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profiles != null) 'profiles': profiles,
      if (folderId != null) 'folder_id': folderId,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (sort != null) 'sort': sort,
      if (factor != null) 'factor': factor,
      if (surcharge != null) 'surcharge': surcharge,
      if (coolDays != null) 'cool_days': coolDays,
      if (stock != null) 'stock': stock,
      if (seconds != null) 'seconds': seconds,
      if (activityId != null) 'activity_id': activityId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RewardsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profiles,
    Value<String?>? folderId,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<double>? sort,
    Value<double>? factor,
    Value<double>? surcharge,
    Value<double?>? coolDays,
    Value<int?>? stock,
    Value<int?>? seconds,
    Value<String?>? activityId,
    Value<int>? rowid,
  }) {
    return RewardsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profiles: profiles ?? this.profiles,
      folderId: folderId ?? this.folderId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sort: sort ?? this.sort,
      factor: factor ?? this.factor,
      surcharge: surcharge ?? this.surcharge,
      coolDays: coolDays ?? this.coolDays,
      stock: stock ?? this.stock,
      seconds: seconds ?? this.seconds,
      activityId: activityId ?? this.activityId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profiles.present) {
      map['profiles'] = Variable<String>(profiles.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (factor.present) {
      map['factor'] = Variable<double>(factor.value);
    }
    if (surcharge.present) {
      map['surcharge'] = Variable<double>(surcharge.value);
    }
    if (coolDays.present) {
      map['cool_days'] = Variable<double>(coolDays.value);
    }
    if (stock.present) {
      map['stock'] = Variable<int>(stock.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RewardsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('folderId: $folderId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('factor: $factor, ')
          ..write('surcharge: $surcharge, ')
          ..write('coolDays: $coolDays, ')
          ..write('stock: $stock, ')
          ..write('seconds: $seconds, ')
          ..write('activityId: $activityId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PricesTable extends Prices with TableInfo<$PricesTable, Price> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PricesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _rewardIdMeta = const VerificationMeta(
    'rewardId',
  );
  @override
  late final GeneratedColumn<String> rewardId = GeneratedColumn<String>(
    'reward_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _factorMeta = const VerificationMeta('factor');
  @override
  late final GeneratedColumn<double> factor = GeneratedColumn<double>(
    'factor',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surchargeMeta = const VerificationMeta(
    'surcharge',
  );
  @override
  late final GeneratedColumn<double> surcharge = GeneratedColumn<double>(
    'surcharge',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _coolDaysMeta = const VerificationMeta(
    'coolDays',
  );
  @override
  late final GeneratedColumn<double> coolDays = GeneratedColumn<double>(
    'cool_days',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    rewardId,
    account,
    amount,
    factor,
    surcharge,
    coolDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Price> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('reward_id')) {
      context.handle(
        _rewardIdMeta,
        rewardId.isAcceptableOrUnknown(data['reward_id']!, _rewardIdMeta),
      );
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('factor')) {
      context.handle(
        _factorMeta,
        factor.isAcceptableOrUnknown(data['factor']!, _factorMeta),
      );
    }
    if (data.containsKey('surcharge')) {
      context.handle(
        _surchargeMeta,
        surcharge.isAcceptableOrUnknown(data['surcharge']!, _surchargeMeta),
      );
    }
    if (data.containsKey('cool_days')) {
      context.handle(
        _coolDaysMeta,
        coolDays.isAcceptableOrUnknown(data['cool_days']!, _coolDaysMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Price map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Price(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      rewardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_id'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      factor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}factor'],
      ),
      surcharge: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}surcharge'],
      )!,
      coolDays: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cool_days'],
      ),
    );
  }

  @override
  $PricesTable createAlias(String alias) {
    return $PricesTable(attachedDatabase, alias);
  }
}

class Price extends DataClass implements Insertable<Price> {
  final String id;
  final bool deleted;
  final String meta;
  final String rewardId;
  final String account;
  final double amount;

  /// Each purchase multiplies the price and adds a fixed amount. Without a
  /// factor the reward has all three values, from before version 16.
  final double? factor;
  final double surcharge;

  /// Days in which the price forgets one purchase, null for never.
  final double? coolDays;
  const Price({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.rewardId,
    required this.account,
    required this.amount,
    this.factor,
    required this.surcharge,
    this.coolDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['reward_id'] = Variable<String>(rewardId);
    map['account'] = Variable<String>(account);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || factor != null) {
      map['factor'] = Variable<double>(factor);
    }
    map['surcharge'] = Variable<double>(surcharge);
    if (!nullToAbsent || coolDays != null) {
      map['cool_days'] = Variable<double>(coolDays);
    }
    return map;
  }

  PricesCompanion toCompanion(bool nullToAbsent) {
    return PricesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      rewardId: Value(rewardId),
      account: Value(account),
      amount: Value(amount),
      factor: factor == null && nullToAbsent
          ? const Value.absent()
          : Value(factor),
      surcharge: Value(surcharge),
      coolDays: coolDays == null && nullToAbsent
          ? const Value.absent()
          : Value(coolDays),
    );
  }

  factory Price.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Price(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      rewardId: serializer.fromJson<String>(json['rewardId']),
      account: serializer.fromJson<String>(json['account']),
      amount: serializer.fromJson<double>(json['amount']),
      factor: serializer.fromJson<double?>(json['factor']),
      surcharge: serializer.fromJson<double>(json['surcharge']),
      coolDays: serializer.fromJson<double?>(json['coolDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'rewardId': serializer.toJson<String>(rewardId),
      'account': serializer.toJson<String>(account),
      'amount': serializer.toJson<double>(amount),
      'factor': serializer.toJson<double?>(factor),
      'surcharge': serializer.toJson<double>(surcharge),
      'coolDays': serializer.toJson<double?>(coolDays),
    };
  }

  Price copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? rewardId,
    String? account,
    double? amount,
    Value<double?> factor = const Value.absent(),
    double? surcharge,
    Value<double?> coolDays = const Value.absent(),
  }) => Price(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    rewardId: rewardId ?? this.rewardId,
    account: account ?? this.account,
    amount: amount ?? this.amount,
    factor: factor.present ? factor.value : this.factor,
    surcharge: surcharge ?? this.surcharge,
    coolDays: coolDays.present ? coolDays.value : this.coolDays,
  );
  Price copyWithCompanion(PricesCompanion data) {
    return Price(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      rewardId: data.rewardId.present ? data.rewardId.value : this.rewardId,
      account: data.account.present ? data.account.value : this.account,
      amount: data.amount.present ? data.amount.value : this.amount,
      factor: data.factor.present ? data.factor.value : this.factor,
      surcharge: data.surcharge.present ? data.surcharge.value : this.surcharge,
      coolDays: data.coolDays.present ? data.coolDays.value : this.coolDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Price(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('rewardId: $rewardId, ')
          ..write('account: $account, ')
          ..write('amount: $amount, ')
          ..write('factor: $factor, ')
          ..write('surcharge: $surcharge, ')
          ..write('coolDays: $coolDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    rewardId,
    account,
    amount,
    factor,
    surcharge,
    coolDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Price &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.rewardId == this.rewardId &&
          other.account == this.account &&
          other.amount == this.amount &&
          other.factor == this.factor &&
          other.surcharge == this.surcharge &&
          other.coolDays == this.coolDays);
}

class PricesCompanion extends UpdateCompanion<Price> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> rewardId;
  final Value<String> account;
  final Value<double> amount;
  final Value<double?> factor;
  final Value<double> surcharge;
  final Value<double?> coolDays;
  final Value<int> rowid;
  const PricesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.rewardId = const Value.absent(),
    this.account = const Value.absent(),
    this.amount = const Value.absent(),
    this.factor = const Value.absent(),
    this.surcharge = const Value.absent(),
    this.coolDays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PricesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.rewardId = const Value.absent(),
    this.account = const Value.absent(),
    this.amount = const Value.absent(),
    this.factor = const Value.absent(),
    this.surcharge = const Value.absent(),
    this.coolDays = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Price> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? rewardId,
    Expression<String>? account,
    Expression<double>? amount,
    Expression<double>? factor,
    Expression<double>? surcharge,
    Expression<double>? coolDays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (rewardId != null) 'reward_id': rewardId,
      if (account != null) 'account': account,
      if (amount != null) 'amount': amount,
      if (factor != null) 'factor': factor,
      if (surcharge != null) 'surcharge': surcharge,
      if (coolDays != null) 'cool_days': coolDays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PricesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? rewardId,
    Value<String>? account,
    Value<double>? amount,
    Value<double?>? factor,
    Value<double>? surcharge,
    Value<double?>? coolDays,
    Value<int>? rowid,
  }) {
    return PricesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      rewardId: rewardId ?? this.rewardId,
      account: account ?? this.account,
      amount: amount ?? this.amount,
      factor: factor ?? this.factor,
      surcharge: surcharge ?? this.surcharge,
      coolDays: coolDays ?? this.coolDays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (rewardId.present) {
      map['reward_id'] = Variable<String>(rewardId.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (factor.present) {
      map['factor'] = Variable<double>(factor.value);
    }
    if (surcharge.present) {
      map['surcharge'] = Variable<double>(surcharge.value);
    }
    if (coolDays.present) {
      map['cool_days'] = Variable<double>(coolDays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PricesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('rewardId: $rewardId, ')
          ..write('account: $account, ')
          ..write('amount: $amount, ')
          ..write('factor: $factor, ')
          ..write('surcharge: $surcharge, ')
          ..write('coolDays: $coolDays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTable extends Purchases
    with TableInfo<$PurchasesTable, Purchase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _rewardIdMeta = const VerificationMeta(
    'rewardId',
  );
  @override
  late final GeneratedColumn<String> rewardId = GeneratedColumn<String>(
    'reward_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<int> usedAt = GeneratedColumn<int>(
    'used_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    rewardId,
    at,
    usedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Purchase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('reward_id')) {
      context.handle(
        _rewardIdMeta,
        rewardId.isAcceptableOrUnknown(data['reward_id']!, _rewardIdMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Purchase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Purchase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      rewardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_at'],
      ),
    );
  }

  @override
  $PurchasesTable createAlias(String alias) {
    return $PurchasesTable(attachedDatabase, alias);
  }
}

class Purchase extends DataClass implements Insertable<Purchase> {
  final String id;
  final bool deleted;
  final String meta;
  final String rewardId;
  final int at;
  final int? usedAt;
  const Purchase({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.rewardId,
    required this.at,
    this.usedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['reward_id'] = Variable<String>(rewardId);
    map['at'] = Variable<int>(at);
    if (!nullToAbsent || usedAt != null) {
      map['used_at'] = Variable<int>(usedAt);
    }
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      rewardId: Value(rewardId),
      at: Value(at),
      usedAt: usedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(usedAt),
    );
  }

  factory Purchase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Purchase(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      rewardId: serializer.fromJson<String>(json['rewardId']),
      at: serializer.fromJson<int>(json['at']),
      usedAt: serializer.fromJson<int?>(json['usedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'rewardId': serializer.toJson<String>(rewardId),
      'at': serializer.toJson<int>(at),
      'usedAt': serializer.toJson<int?>(usedAt),
    };
  }

  Purchase copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? rewardId,
    int? at,
    Value<int?> usedAt = const Value.absent(),
  }) => Purchase(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    rewardId: rewardId ?? this.rewardId,
    at: at ?? this.at,
    usedAt: usedAt.present ? usedAt.value : this.usedAt,
  );
  Purchase copyWithCompanion(PurchasesCompanion data) {
    return Purchase(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      rewardId: data.rewardId.present ? data.rewardId.value : this.rewardId,
      at: data.at.present ? data.at.value : this.at,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Purchase(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('rewardId: $rewardId, ')
          ..write('at: $at, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, rewardId, at, usedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.rewardId == this.rewardId &&
          other.at == this.at &&
          other.usedAt == this.usedAt);
}

class PurchasesCompanion extends UpdateCompanion<Purchase> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> rewardId;
  final Value<int> at;
  final Value<int?> usedAt;
  final Value<int> rowid;
  const PurchasesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.rewardId = const Value.absent(),
    this.at = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchasesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.rewardId = const Value.absent(),
    this.at = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Purchase> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? rewardId,
    Expression<int>? at,
    Expression<int>? usedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (rewardId != null) 'reward_id': rewardId,
      if (at != null) 'at': at,
      if (usedAt != null) 'used_at': usedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchasesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? rewardId,
    Value<int>? at,
    Value<int?>? usedAt,
    Value<int>? rowid,
  }) {
    return PurchasesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      rewardId: rewardId ?? this.rewardId,
      at: at ?? this.at,
      usedAt: usedAt ?? this.usedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (rewardId.present) {
      map['reward_id'] = Variable<String>(rewardId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<int>(usedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('rewardId: $rewardId, ')
          ..write('at: $at, ')
          ..write('usedAt: $usedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profileMeta = const VerificationMeta(
    'profile',
  );
  @override
  late final GeneratedColumn<String> profile = GeneratedColumn<String>(
    'profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _activitiesMeta = const VerificationMeta(
    'activities',
  );
  @override
  late final GeneratedColumn<String> activities = GeneratedColumn<String>(
    'activities',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GoalCount, String> counts =
      GeneratedColumn<String>(
        'counts',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('value'),
      ).withConverter<GoalCount>($GoalsTable.$convertercounts);
  static const VerificationMeta _metricIdMeta = const VerificationMeta(
    'metricId',
  );
  @override
  late final GeneratedColumn<String> metricId = GeneratedColumn<String>(
    'metric_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mostMeta = const VerificationMeta('most');
  @override
  late final GeneratedColumn<double> most = GeneratedColumn<double>(
    'most',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Period, String> period =
      GeneratedColumn<String>(
        'period',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('week'),
      ).withConverter<Period>($GoalsTable.$converterperiod);
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<double> xp = GeneratedColumn<double>(
    'xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rewardFromMeta = const VerificationMeta(
    'rewardFrom',
  );
  @override
  late final GeneratedColumn<String> rewardFrom = GeneratedColumn<String>(
    'reward_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profile,
    name,
    activityId,
    activities,
    folderId,
    tagId,
    counts,
    metricId,
    value,
    most,
    period,
    xp,
    rewardFrom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('activities')) {
      context.handle(
        _activitiesMeta,
        activities.isAcceptableOrUnknown(data['activities']!, _activitiesMeta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    if (data.containsKey('metric_id')) {
      context.handle(
        _metricIdMeta,
        metricId.isAcceptableOrUnknown(data['metric_id']!, _metricIdMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('most')) {
      context.handle(
        _mostMeta,
        most.isAcceptableOrUnknown(data['most']!, _mostMeta),
      );
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    }
    if (data.containsKey('reward_from')) {
      context.handle(
        _rewardFromMeta,
        rewardFrom.isAcceptableOrUnknown(data['reward_from']!, _rewardFromMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      activities: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activities'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      ),
      counts: $GoalsTable.$convertercounts.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}counts'],
        )!,
      ),
      metricId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      most: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}most'],
      ),
      period: $GoalsTable.$converterperiod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}period'],
        )!,
      ),
      xp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}xp'],
      )!,
      rewardFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_from'],
      ),
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GoalCount, String, String> $convertercounts =
      const EnumNameConverter<GoalCount>(GoalCount.values);
  static JsonTypeConverter2<Period, String, String> $converterperiod =
      const EnumNameConverter<Period>(Period.values);
}

class Goal extends DataClass implements Insertable<Goal> {
  final String id;
  final bool deleted;
  final String meta;
  final String profile;
  final String name;
  final String activityId;

  /// Ids, separated by spaces.
  final String activities;
  final String? folderId;
  final String? tagId;
  final GoalCount counts;

  /// Empty unless [counts] is an amount.
  final String metricId;
  final double value;
  final double? most;
  final Period period;
  final double xp;

  /// Periods before the one with this day were settled under other terms.
  final String? rewardFrom;
  const Goal({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profile,
    required this.name,
    required this.activityId,
    required this.activities,
    this.folderId,
    this.tagId,
    required this.counts,
    required this.metricId,
    required this.value,
    this.most,
    required this.period,
    required this.xp,
    this.rewardFrom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profile'] = Variable<String>(profile);
    map['name'] = Variable<String>(name);
    map['activity_id'] = Variable<String>(activityId);
    map['activities'] = Variable<String>(activities);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    if (!nullToAbsent || tagId != null) {
      map['tag_id'] = Variable<String>(tagId);
    }
    {
      map['counts'] = Variable<String>(
        $GoalsTable.$convertercounts.toSql(counts),
      );
    }
    map['metric_id'] = Variable<String>(metricId);
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || most != null) {
      map['most'] = Variable<double>(most);
    }
    {
      map['period'] = Variable<String>(
        $GoalsTable.$converterperiod.toSql(period),
      );
    }
    map['xp'] = Variable<double>(xp);
    if (!nullToAbsent || rewardFrom != null) {
      map['reward_from'] = Variable<String>(rewardFrom);
    }
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profile: Value(profile),
      name: Value(name),
      activityId: Value(activityId),
      activities: Value(activities),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      tagId: tagId == null && nullToAbsent
          ? const Value.absent()
          : Value(tagId),
      counts: Value(counts),
      metricId: Value(metricId),
      value: Value(value),
      most: most == null && nullToAbsent ? const Value.absent() : Value(most),
      period: Value(period),
      xp: Value(xp),
      rewardFrom: rewardFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(rewardFrom),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profile: serializer.fromJson<String>(json['profile']),
      name: serializer.fromJson<String>(json['name']),
      activityId: serializer.fromJson<String>(json['activityId']),
      activities: serializer.fromJson<String>(json['activities']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      tagId: serializer.fromJson<String?>(json['tagId']),
      counts: $GoalsTable.$convertercounts.fromJson(
        serializer.fromJson<String>(json['counts']),
      ),
      metricId: serializer.fromJson<String>(json['metricId']),
      value: serializer.fromJson<double>(json['value']),
      most: serializer.fromJson<double?>(json['most']),
      period: $GoalsTable.$converterperiod.fromJson(
        serializer.fromJson<String>(json['period']),
      ),
      xp: serializer.fromJson<double>(json['xp']),
      rewardFrom: serializer.fromJson<String?>(json['rewardFrom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profile': serializer.toJson<String>(profile),
      'name': serializer.toJson<String>(name),
      'activityId': serializer.toJson<String>(activityId),
      'activities': serializer.toJson<String>(activities),
      'folderId': serializer.toJson<String?>(folderId),
      'tagId': serializer.toJson<String?>(tagId),
      'counts': serializer.toJson<String>(
        $GoalsTable.$convertercounts.toJson(counts),
      ),
      'metricId': serializer.toJson<String>(metricId),
      'value': serializer.toJson<double>(value),
      'most': serializer.toJson<double?>(most),
      'period': serializer.toJson<String>(
        $GoalsTable.$converterperiod.toJson(period),
      ),
      'xp': serializer.toJson<double>(xp),
      'rewardFrom': serializer.toJson<String?>(rewardFrom),
    };
  }

  Goal copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profile,
    String? name,
    String? activityId,
    String? activities,
    Value<String?> folderId = const Value.absent(),
    Value<String?> tagId = const Value.absent(),
    GoalCount? counts,
    String? metricId,
    double? value,
    Value<double?> most = const Value.absent(),
    Period? period,
    double? xp,
    Value<String?> rewardFrom = const Value.absent(),
  }) => Goal(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profile: profile ?? this.profile,
    name: name ?? this.name,
    activityId: activityId ?? this.activityId,
    activities: activities ?? this.activities,
    folderId: folderId.present ? folderId.value : this.folderId,
    tagId: tagId.present ? tagId.value : this.tagId,
    counts: counts ?? this.counts,
    metricId: metricId ?? this.metricId,
    value: value ?? this.value,
    most: most.present ? most.value : this.most,
    period: period ?? this.period,
    xp: xp ?? this.xp,
    rewardFrom: rewardFrom.present ? rewardFrom.value : this.rewardFrom,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profile: data.profile.present ? data.profile.value : this.profile,
      name: data.name.present ? data.name.value : this.name,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      activities: data.activities.present
          ? data.activities.value
          : this.activities,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      counts: data.counts.present ? data.counts.value : this.counts,
      metricId: data.metricId.present ? data.metricId.value : this.metricId,
      value: data.value.present ? data.value.value : this.value,
      most: data.most.present ? data.most.value : this.most,
      period: data.period.present ? data.period.value : this.period,
      xp: data.xp.present ? data.xp.value : this.xp,
      rewardFrom: data.rewardFrom.present
          ? data.rewardFrom.value
          : this.rewardFrom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('name: $name, ')
          ..write('activityId: $activityId, ')
          ..write('activities: $activities, ')
          ..write('folderId: $folderId, ')
          ..write('tagId: $tagId, ')
          ..write('counts: $counts, ')
          ..write('metricId: $metricId, ')
          ..write('value: $value, ')
          ..write('most: $most, ')
          ..write('period: $period, ')
          ..write('xp: $xp, ')
          ..write('rewardFrom: $rewardFrom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    profile,
    name,
    activityId,
    activities,
    folderId,
    tagId,
    counts,
    metricId,
    value,
    most,
    period,
    xp,
    rewardFrom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profile == this.profile &&
          other.name == this.name &&
          other.activityId == this.activityId &&
          other.activities == this.activities &&
          other.folderId == this.folderId &&
          other.tagId == this.tagId &&
          other.counts == this.counts &&
          other.metricId == this.metricId &&
          other.value == this.value &&
          other.most == this.most &&
          other.period == this.period &&
          other.xp == this.xp &&
          other.rewardFrom == this.rewardFrom);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profile;
  final Value<String> name;
  final Value<String> activityId;
  final Value<String> activities;
  final Value<String?> folderId;
  final Value<String?> tagId;
  final Value<GoalCount> counts;
  final Value<String> metricId;
  final Value<double> value;
  final Value<double?> most;
  final Value<Period> period;
  final Value<double> xp;
  final Value<String?> rewardFrom;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.name = const Value.absent(),
    this.activityId = const Value.absent(),
    this.activities = const Value.absent(),
    this.folderId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.counts = const Value.absent(),
    this.metricId = const Value.absent(),
    this.value = const Value.absent(),
    this.most = const Value.absent(),
    this.period = const Value.absent(),
    this.xp = const Value.absent(),
    this.rewardFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profile = const Value.absent(),
    this.name = const Value.absent(),
    this.activityId = const Value.absent(),
    this.activities = const Value.absent(),
    this.folderId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.counts = const Value.absent(),
    this.metricId = const Value.absent(),
    this.value = const Value.absent(),
    this.most = const Value.absent(),
    this.period = const Value.absent(),
    this.xp = const Value.absent(),
    this.rewardFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Goal> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profile,
    Expression<String>? name,
    Expression<String>? activityId,
    Expression<String>? activities,
    Expression<String>? folderId,
    Expression<String>? tagId,
    Expression<String>? counts,
    Expression<String>? metricId,
    Expression<double>? value,
    Expression<double>? most,
    Expression<String>? period,
    Expression<double>? xp,
    Expression<String>? rewardFrom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profile != null) 'profile': profile,
      if (name != null) 'name': name,
      if (activityId != null) 'activity_id': activityId,
      if (activities != null) 'activities': activities,
      if (folderId != null) 'folder_id': folderId,
      if (tagId != null) 'tag_id': tagId,
      if (counts != null) 'counts': counts,
      if (metricId != null) 'metric_id': metricId,
      if (value != null) 'value': value,
      if (most != null) 'most': most,
      if (period != null) 'period': period,
      if (xp != null) 'xp': xp,
      if (rewardFrom != null) 'reward_from': rewardFrom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profile,
    Value<String>? name,
    Value<String>? activityId,
    Value<String>? activities,
    Value<String?>? folderId,
    Value<String?>? tagId,
    Value<GoalCount>? counts,
    Value<String>? metricId,
    Value<double>? value,
    Value<double?>? most,
    Value<Period>? period,
    Value<double>? xp,
    Value<String?>? rewardFrom,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profile: profile ?? this.profile,
      name: name ?? this.name,
      activityId: activityId ?? this.activityId,
      activities: activities ?? this.activities,
      folderId: folderId ?? this.folderId,
      tagId: tagId ?? this.tagId,
      counts: counts ?? this.counts,
      metricId: metricId ?? this.metricId,
      value: value ?? this.value,
      most: most ?? this.most,
      period: period ?? this.period,
      xp: xp ?? this.xp,
      rewardFrom: rewardFrom ?? this.rewardFrom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (activities.present) {
      map['activities'] = Variable<String>(activities.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (counts.present) {
      map['counts'] = Variable<String>(
        $GoalsTable.$convertercounts.toSql(counts.value),
      );
    }
    if (metricId.present) {
      map['metric_id'] = Variable<String>(metricId.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (most.present) {
      map['most'] = Variable<double>(most.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(
        $GoalsTable.$converterperiod.toSql(period.value),
      );
    }
    if (xp.present) {
      map['xp'] = Variable<double>(xp.value);
    }
    if (rewardFrom.present) {
      map['reward_from'] = Variable<String>(rewardFrom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profile: $profile, ')
          ..write('name: $name, ')
          ..write('activityId: $activityId, ')
          ..write('activities: $activities, ')
          ..write('folderId: $folderId, ')
          ..write('tagId: $tagId, ')
          ..write('counts: $counts, ')
          ..write('metricId: $metricId, ')
          ..write('value: $value, ')
          ..write('most: $most, ')
          ..write('period: $period, ')
          ..write('xp: $xp, ')
          ..write('rewardFrom: $rewardFrom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BreaksTable extends Breaks with TableInfo<$BreaksTable, Break> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BreaksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profilesMeta = const VerificationMeta(
    'profiles',
  );
  @override
  late final GeneratedColumn<String> profiles = GeneratedColumn<String>(
    'profiles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _firstDayMeta = const VerificationMeta(
    'firstDay',
  );
  @override
  late final GeneratedColumn<String> firstDay = GeneratedColumn<String>(
    'first_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastDayMeta = const VerificationMeta(
    'lastDay',
  );
  @override
  late final GeneratedColumn<String> lastDay = GeneratedColumn<String>(
    'last_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profiles,
    name,
    firstDay,
    lastDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'breaks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Break> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profiles')) {
      context.handle(
        _profilesMeta,
        profiles.isAcceptableOrUnknown(data['profiles']!, _profilesMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('first_day')) {
      context.handle(
        _firstDayMeta,
        firstDay.isAcceptableOrUnknown(data['first_day']!, _firstDayMeta),
      );
    }
    if (data.containsKey('last_day')) {
      context.handle(
        _lastDayMeta,
        lastDay.isAcceptableOrUnknown(data['last_day']!, _lastDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Break map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Break(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profiles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profiles'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      firstDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_day'],
      )!,
      lastDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_day'],
      )!,
    );
  }

  @override
  $BreaksTable createAlias(String alias) {
    return $BreaksTable(attachedDatabase, alias);
  }
}

class Break extends DataClass implements Insertable<Break> {
  final String id;
  final bool deleted;
  final String meta;
  final String profiles;
  final String name;
  final String firstDay;
  final String lastDay;
  const Break({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profiles,
    required this.name,
    required this.firstDay,
    required this.lastDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profiles'] = Variable<String>(profiles);
    map['name'] = Variable<String>(name);
    map['first_day'] = Variable<String>(firstDay);
    map['last_day'] = Variable<String>(lastDay);
    return map;
  }

  BreaksCompanion toCompanion(bool nullToAbsent) {
    return BreaksCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profiles: Value(profiles),
      name: Value(name),
      firstDay: Value(firstDay),
      lastDay: Value(lastDay),
    );
  }

  factory Break.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Break(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profiles: serializer.fromJson<String>(json['profiles']),
      name: serializer.fromJson<String>(json['name']),
      firstDay: serializer.fromJson<String>(json['firstDay']),
      lastDay: serializer.fromJson<String>(json['lastDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profiles': serializer.toJson<String>(profiles),
      'name': serializer.toJson<String>(name),
      'firstDay': serializer.toJson<String>(firstDay),
      'lastDay': serializer.toJson<String>(lastDay),
    };
  }

  Break copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profiles,
    String? name,
    String? firstDay,
    String? lastDay,
  }) => Break(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profiles: profiles ?? this.profiles,
    name: name ?? this.name,
    firstDay: firstDay ?? this.firstDay,
    lastDay: lastDay ?? this.lastDay,
  );
  Break copyWithCompanion(BreaksCompanion data) {
    return Break(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profiles: data.profiles.present ? data.profiles.value : this.profiles,
      name: data.name.present ? data.name.value : this.name,
      firstDay: data.firstDay.present ? data.firstDay.value : this.firstDay,
      lastDay: data.lastDay.present ? data.lastDay.value : this.lastDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Break(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('name: $name, ')
          ..write('firstDay: $firstDay, ')
          ..write('lastDay: $lastDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, profiles, name, firstDay, lastDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Break &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profiles == this.profiles &&
          other.name == this.name &&
          other.firstDay == this.firstDay &&
          other.lastDay == this.lastDay);
}

class BreaksCompanion extends UpdateCompanion<Break> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profiles;
  final Value<String> name;
  final Value<String> firstDay;
  final Value<String> lastDay;
  final Value<int> rowid;
  const BreaksCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.name = const Value.absent(),
    this.firstDay = const Value.absent(),
    this.lastDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BreaksCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.name = const Value.absent(),
    this.firstDay = const Value.absent(),
    this.lastDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Break> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profiles,
    Expression<String>? name,
    Expression<String>? firstDay,
    Expression<String>? lastDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profiles != null) 'profiles': profiles,
      if (name != null) 'name': name,
      if (firstDay != null) 'first_day': firstDay,
      if (lastDay != null) 'last_day': lastDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BreaksCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profiles,
    Value<String>? name,
    Value<String>? firstDay,
    Value<String>? lastDay,
    Value<int>? rowid,
  }) {
    return BreaksCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profiles: profiles ?? this.profiles,
      name: name ?? this.name,
      firstDay: firstDay ?? this.firstDay,
      lastDay: lastDay ?? this.lastDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profiles.present) {
      map['profiles'] = Variable<String>(profiles.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (firstDay.present) {
      map['first_day'] = Variable<String>(firstDay.value);
    }
    if (lastDay.present) {
      map['last_day'] = Variable<String>(lastDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BreaksCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('name: $name, ')
          ..write('firstDay: $firstDay, ')
          ..write('lastDay: $lastDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskParentsTable extends TaskParents
    with TableInfo<$TaskParentsTable, TaskParent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskParentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, deleted, meta, taskId, parentId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_parents';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskParent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskParent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskParent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      )!,
    );
  }

  @override
  $TaskParentsTable createAlias(String alias) {
    return $TaskParentsTable(attachedDatabase, alias);
  }
}

class TaskParent extends DataClass implements Insertable<TaskParent> {
  final String id;
  final bool deleted;
  final String meta;
  final String taskId;
  final String parentId;
  const TaskParent({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.taskId,
    required this.parentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['task_id'] = Variable<String>(taskId);
    map['parent_id'] = Variable<String>(parentId);
    return map;
  }

  TaskParentsCompanion toCompanion(bool nullToAbsent) {
    return TaskParentsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      taskId: Value(taskId),
      parentId: Value(parentId),
    );
  }

  factory TaskParent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskParent(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      taskId: serializer.fromJson<String>(json['taskId']),
      parentId: serializer.fromJson<String>(json['parentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'taskId': serializer.toJson<String>(taskId),
      'parentId': serializer.toJson<String>(parentId),
    };
  }

  TaskParent copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? taskId,
    String? parentId,
  }) => TaskParent(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    taskId: taskId ?? this.taskId,
    parentId: parentId ?? this.parentId,
  );
  TaskParent copyWithCompanion(TaskParentsCompanion data) {
    return TaskParent(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskParent(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, taskId, parentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskParent &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.taskId == this.taskId &&
          other.parentId == this.parentId);
}

class TaskParentsCompanion extends UpdateCompanion<TaskParent> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> taskId;
  final Value<String> parentId;
  final Value<int> rowid;
  const TaskParentsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskParentsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.taskId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<TaskParent> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? taskId,
    Expression<String>? parentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (taskId != null) 'task_id': taskId,
      if (parentId != null) 'parent_id': parentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskParentsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? taskId,
    Value<String>? parentId,
    Value<int>? rowid,
  }) {
    return TaskParentsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      taskId: taskId ?? this.taskId,
      parentId: parentId ?? this.parentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskParentsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('taskId: $taskId, ')
          ..write('parentId: $parentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CodesTable extends Codes with TableInfo<$CodesTable, Code> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, deleted, meta, target];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'codes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Code> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Code map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Code(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
    );
  }

  @override
  $CodesTable createAlias(String alias) {
    return $CodesTable(attachedDatabase, alias);
  }
}

class Code extends DataClass implements Insertable<Code> {
  final String id;
  final bool deleted;
  final String meta;
  final String target;
  const Code({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.target,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['target'] = Variable<String>(target);
    return map;
  }

  CodesCompanion toCompanion(bool nullToAbsent) {
    return CodesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      target: Value(target),
    );
  }

  factory Code.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Code(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      target: serializer.fromJson<String>(json['target']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'target': serializer.toJson<String>(target),
    };
  }

  Code copyWith({String? id, bool? deleted, String? meta, String? target}) =>
      Code(
        id: id ?? this.id,
        deleted: deleted ?? this.deleted,
        meta: meta ?? this.meta,
        target: target ?? this.target,
      );
  Code copyWithCompanion(CodesCompanion data) {
    return Code(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      target: data.target.present ? data.target.value : this.target,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Code(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('target: $target')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, target);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Code &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.target == this.target);
}

class CodesCompanion extends UpdateCompanion<Code> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> target;
  final Value<int> rowid;
  const CodesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.target = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CodesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.target = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Code> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? target,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (target != null) 'target': target,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CodesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? target,
    Value<int>? rowid,
  }) {
    return CodesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      target: target ?? this.target,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CodesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('target: $target, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PromptsTable extends Prompts with TableInfo<$PromptsTable, Prompt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PromptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _metricIdMeta = const VerificationMeta(
    'metricId',
  );
  @override
  late final GeneratedColumn<String> metricId = GeneratedColumn<String>(
    'metric_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _timesMeta = const VerificationMeta('times');
  @override
  late final GeneratedColumn<String> times = GeneratedColumn<String>(
    'times',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('21:00'),
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<String> weekdays = GeneratedColumn<String>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    activityId,
    metricId,
    times,
    weekdays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prompts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Prompt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('metric_id')) {
      context.handle(
        _metricIdMeta,
        metricId.isAcceptableOrUnknown(data['metric_id']!, _metricIdMeta),
      );
    }
    if (data.containsKey('times')) {
      context.handle(
        _timesMeta,
        times.isAcceptableOrUnknown(data['times']!, _timesMeta),
      );
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Prompt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Prompt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      metricId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_id'],
      )!,
      times: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}times'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekdays'],
      )!,
    );
  }

  @override
  $PromptsTable createAlias(String alias) {
    return $PromptsTable(attachedDatabase, alias);
  }
}

class Prompt extends DataClass implements Insertable<Prompt> {
  final String id;
  final bool deleted;
  final String meta;
  final String activityId;
  final String metricId;

  /// Such as "08:00 21:00".
  final String times;

  /// 1 for Monday to 7, separated by spaces. Empty for every day.
  final String weekdays;
  const Prompt({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.activityId,
    required this.metricId,
    required this.times,
    required this.weekdays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['activity_id'] = Variable<String>(activityId);
    map['metric_id'] = Variable<String>(metricId);
    map['times'] = Variable<String>(times);
    map['weekdays'] = Variable<String>(weekdays);
    return map;
  }

  PromptsCompanion toCompanion(bool nullToAbsent) {
    return PromptsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      activityId: Value(activityId),
      metricId: Value(metricId),
      times: Value(times),
      weekdays: Value(weekdays),
    );
  }

  factory Prompt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Prompt(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      activityId: serializer.fromJson<String>(json['activityId']),
      metricId: serializer.fromJson<String>(json['metricId']),
      times: serializer.fromJson<String>(json['times']),
      weekdays: serializer.fromJson<String>(json['weekdays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'activityId': serializer.toJson<String>(activityId),
      'metricId': serializer.toJson<String>(metricId),
      'times': serializer.toJson<String>(times),
      'weekdays': serializer.toJson<String>(weekdays),
    };
  }

  Prompt copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? activityId,
    String? metricId,
    String? times,
    String? weekdays,
  }) => Prompt(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    activityId: activityId ?? this.activityId,
    metricId: metricId ?? this.metricId,
    times: times ?? this.times,
    weekdays: weekdays ?? this.weekdays,
  );
  Prompt copyWithCompanion(PromptsCompanion data) {
    return Prompt(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      metricId: data.metricId.present ? data.metricId.value : this.metricId,
      times: data.times.present ? data.times.value : this.times,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Prompt(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId, ')
          ..write('times: $times, ')
          ..write('weekdays: $weekdays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, activityId, metricId, times, weekdays);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Prompt &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.activityId == this.activityId &&
          other.metricId == this.metricId &&
          other.times == this.times &&
          other.weekdays == this.weekdays);
}

class PromptsCompanion extends UpdateCompanion<Prompt> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> activityId;
  final Value<String> metricId;
  final Value<String> times;
  final Value<String> weekdays;
  final Value<int> rowid;
  const PromptsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.times = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PromptsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.times = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Prompt> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? activityId,
    Expression<String>? metricId,
    Expression<String>? times,
    Expression<String>? weekdays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (activityId != null) 'activity_id': activityId,
      if (metricId != null) 'metric_id': metricId,
      if (times != null) 'times': times,
      if (weekdays != null) 'weekdays': weekdays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PromptsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? activityId,
    Value<String>? metricId,
    Value<String>? times,
    Value<String>? weekdays,
    Value<int>? rowid,
  }) {
    return PromptsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      activityId: activityId ?? this.activityId,
      metricId: metricId ?? this.metricId,
      times: times ?? this.times,
      weekdays: weekdays ?? this.weekdays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (metricId.present) {
      map['metric_id'] = Variable<String>(metricId.value);
    }
    if (times.present) {
      map['times'] = Variable<String>(times.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<String>(weekdays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PromptsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId, ')
          ..write('times: $times, ')
          ..write('weekdays: $weekdays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTable extends Routines with TableInfo<$RoutinesTable, Routine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profilesMeta = const VerificationMeta(
    'profiles',
  );
  @override
  late final GeneratedColumn<String> profiles = GeneratedColumn<String>(
    'profiles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fire'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFFEA580C),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _roundsMeta = const VerificationMeta('rounds');
  @override
  late final GeneratedColumn<int> rounds = GeneratedColumn<int>(
    'rounds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _leadMeta = const VerificationMeta('lead');
  @override
  late final GeneratedColumn<int> lead = GeneratedColumn<int>(
    'lead',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _roundRestMeta = const VerificationMeta(
    'roundRest',
  );
  @override
  late final GeneratedColumn<int> roundRest = GeneratedColumn<int>(
    'round_rest',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profiles,
    name,
    icon,
    color,
    sort,
    rounds,
    lead,
    roundRest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<Routine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profiles')) {
      context.handle(
        _profilesMeta,
        profiles.isAcceptableOrUnknown(data['profiles']!, _profilesMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('rounds')) {
      context.handle(
        _roundsMeta,
        rounds.isAcceptableOrUnknown(data['rounds']!, _roundsMeta),
      );
    }
    if (data.containsKey('lead')) {
      context.handle(
        _leadMeta,
        lead.isAcceptableOrUnknown(data['lead']!, _leadMeta),
      );
    }
    if (data.containsKey('round_rest')) {
      context.handle(
        _roundRestMeta,
        roundRest.isAcceptableOrUnknown(data['round_rest']!, _roundRestMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Routine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Routine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profiles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profiles'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      rounds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rounds'],
      )!,
      lead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead'],
      )!,
      roundRest: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round_rest'],
      ),
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }
}

class Routine extends DataClass implements Insertable<Routine> {
  final String id;
  final bool deleted;
  final String meta;
  final String profiles;
  final String name;
  final String icon;
  final int color;
  final double sort;
  final int rounds;

  /// Seconds before the first step, and between two rounds. Without the latter
  /// the last step rests as usual.
  final int lead;
  final int? roundRest;
  const Routine({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profiles,
    required this.name,
    required this.icon,
    required this.color,
    required this.sort,
    required this.rounds,
    required this.lead,
    this.roundRest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profiles'] = Variable<String>(profiles);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['sort'] = Variable<double>(sort);
    map['rounds'] = Variable<int>(rounds);
    map['lead'] = Variable<int>(lead);
    if (!nullToAbsent || roundRest != null) {
      map['round_rest'] = Variable<int>(roundRest);
    }
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profiles: Value(profiles),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      sort: Value(sort),
      rounds: Value(rounds),
      lead: Value(lead),
      roundRest: roundRest == null && nullToAbsent
          ? const Value.absent()
          : Value(roundRest),
    );
  }

  factory Routine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Routine(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profiles: serializer.fromJson<String>(json['profiles']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      sort: serializer.fromJson<double>(json['sort']),
      rounds: serializer.fromJson<int>(json['rounds']),
      lead: serializer.fromJson<int>(json['lead']),
      roundRest: serializer.fromJson<int?>(json['roundRest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profiles': serializer.toJson<String>(profiles),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'sort': serializer.toJson<double>(sort),
      'rounds': serializer.toJson<int>(rounds),
      'lead': serializer.toJson<int>(lead),
      'roundRest': serializer.toJson<int?>(roundRest),
    };
  }

  Routine copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profiles,
    String? name,
    String? icon,
    int? color,
    double? sort,
    int? rounds,
    int? lead,
    Value<int?> roundRest = const Value.absent(),
  }) => Routine(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profiles: profiles ?? this.profiles,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    sort: sort ?? this.sort,
    rounds: rounds ?? this.rounds,
    lead: lead ?? this.lead,
    roundRest: roundRest.present ? roundRest.value : this.roundRest,
  );
  Routine copyWithCompanion(RoutinesCompanion data) {
    return Routine(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profiles: data.profiles.present ? data.profiles.value : this.profiles,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      sort: data.sort.present ? data.sort.value : this.sort,
      rounds: data.rounds.present ? data.rounds.value : this.rounds,
      lead: data.lead.present ? data.lead.value : this.lead,
      roundRest: data.roundRest.present ? data.roundRest.value : this.roundRest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Routine(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('rounds: $rounds, ')
          ..write('lead: $lead, ')
          ..write('roundRest: $roundRest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    profiles,
    name,
    icon,
    color,
    sort,
    rounds,
    lead,
    roundRest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Routine &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profiles == this.profiles &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.sort == this.sort &&
          other.rounds == this.rounds &&
          other.lead == this.lead &&
          other.roundRest == this.roundRest);
}

class RoutinesCompanion extends UpdateCompanion<Routine> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profiles;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<double> sort;
  final Value<int> rounds;
  final Value<int> lead;
  final Value<int?> roundRest;
  final Value<int> rowid;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.rounds = const Value.absent(),
    this.lead = const Value.absent(),
    this.roundRest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.rounds = const Value.absent(),
    this.lead = const Value.absent(),
    this.roundRest = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Routine> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profiles,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<double>? sort,
    Expression<int>? rounds,
    Expression<int>? lead,
    Expression<int>? roundRest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profiles != null) 'profiles': profiles,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (sort != null) 'sort': sort,
      if (rounds != null) 'rounds': rounds,
      if (lead != null) 'lead': lead,
      if (roundRest != null) 'round_rest': roundRest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profiles,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<double>? sort,
    Value<int>? rounds,
    Value<int>? lead,
    Value<int?>? roundRest,
    Value<int>? rowid,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profiles: profiles ?? this.profiles,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sort: sort ?? this.sort,
      rounds: rounds ?? this.rounds,
      lead: lead ?? this.lead,
      roundRest: roundRest ?? this.roundRest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profiles.present) {
      map['profiles'] = Variable<String>(profiles.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (rounds.present) {
      map['rounds'] = Variable<int>(rounds.value);
    }
    if (lead.present) {
      map['lead'] = Variable<int>(lead.value);
    }
    if (roundRest.present) {
      map['round_rest'] = Variable<int>(roundRest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('rounds: $rounds, ')
          ..write('lead: $lead, ')
          ..write('roundRest: $roundRest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineStepsTable extends RoutineSteps
    with TableInfo<$RoutineStepsTable, RoutineStep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineStepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restMeta = const VerificationMeta('rest');
  @override
  late final GeneratedColumn<int> rest = GeneratedColumn<int>(
    'rest',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    routineId,
    activityId,
    sort,
    sets,
    seconds,
    rest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineStep> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('rest')) {
      context.handle(
        _restMeta,
        rest.isAcceptableOrUnknown(data['rest']!, _restMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineStep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineStep(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      rest: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest'],
      )!,
    );
  }

  @override
  $RoutineStepsTable createAlias(String alias) {
    return $RoutineStepsTable(attachedDatabase, alias);
  }
}

class RoutineStep extends DataClass implements Insertable<RoutineStep> {
  final String id;
  final bool deleted;
  final String meta;
  final String routineId;
  final String? activityId;
  final double sort;

  /// How often it is repeated before the next step.
  final int sets;

  /// Seconds of work, null until somebody goes on by hand.
  final int? seconds;

  /// Seconds afterwards.
  final int rest;
  const RoutineStep({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.routineId,
    this.activityId,
    required this.sort,
    required this.sets,
    this.seconds,
    required this.rest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['routine_id'] = Variable<String>(routineId);
    if (!nullToAbsent || activityId != null) {
      map['activity_id'] = Variable<String>(activityId);
    }
    map['sort'] = Variable<double>(sort);
    map['sets'] = Variable<int>(sets);
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    map['rest'] = Variable<int>(rest);
    return map;
  }

  RoutineStepsCompanion toCompanion(bool nullToAbsent) {
    return RoutineStepsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      routineId: Value(routineId),
      activityId: activityId == null && nullToAbsent
          ? const Value.absent()
          : Value(activityId),
      sort: Value(sort),
      sets: Value(sets),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      rest: Value(rest),
    );
  }

  factory RoutineStep.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineStep(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      routineId: serializer.fromJson<String>(json['routineId']),
      activityId: serializer.fromJson<String?>(json['activityId']),
      sort: serializer.fromJson<double>(json['sort']),
      sets: serializer.fromJson<int>(json['sets']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      rest: serializer.fromJson<int>(json['rest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'routineId': serializer.toJson<String>(routineId),
      'activityId': serializer.toJson<String?>(activityId),
      'sort': serializer.toJson<double>(sort),
      'sets': serializer.toJson<int>(sets),
      'seconds': serializer.toJson<int?>(seconds),
      'rest': serializer.toJson<int>(rest),
    };
  }

  RoutineStep copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? routineId,
    Value<String?> activityId = const Value.absent(),
    double? sort,
    int? sets,
    Value<int?> seconds = const Value.absent(),
    int? rest,
  }) => RoutineStep(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    routineId: routineId ?? this.routineId,
    activityId: activityId.present ? activityId.value : this.activityId,
    sort: sort ?? this.sort,
    sets: sets ?? this.sets,
    seconds: seconds.present ? seconds.value : this.seconds,
    rest: rest ?? this.rest,
  );
  RoutineStep copyWithCompanion(RoutineStepsCompanion data) {
    return RoutineStep(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      sort: data.sort.present ? data.sort.value : this.sort,
      sets: data.sets.present ? data.sets.value : this.sets,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      rest: data.rest.present ? data.rest.value : this.rest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineStep(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('routineId: $routineId, ')
          ..write('activityId: $activityId, ')
          ..write('sort: $sort, ')
          ..write('sets: $sets, ')
          ..write('seconds: $seconds, ')
          ..write('rest: $rest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    routineId,
    activityId,
    sort,
    sets,
    seconds,
    rest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineStep &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.routineId == this.routineId &&
          other.activityId == this.activityId &&
          other.sort == this.sort &&
          other.sets == this.sets &&
          other.seconds == this.seconds &&
          other.rest == this.rest);
}

class RoutineStepsCompanion extends UpdateCompanion<RoutineStep> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> routineId;
  final Value<String?> activityId;
  final Value<double> sort;
  final Value<int> sets;
  final Value<int?> seconds;
  final Value<int> rest;
  final Value<int> rowid;
  const RoutineStepsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.routineId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.sort = const Value.absent(),
    this.sets = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineStepsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.routineId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.sort = const Value.absent(),
    this.sets = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rest = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<RoutineStep> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? routineId,
    Expression<String>? activityId,
    Expression<double>? sort,
    Expression<int>? sets,
    Expression<int>? seconds,
    Expression<int>? rest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (routineId != null) 'routine_id': routineId,
      if (activityId != null) 'activity_id': activityId,
      if (sort != null) 'sort': sort,
      if (sets != null) 'sets': sets,
      if (seconds != null) 'seconds': seconds,
      if (rest != null) 'rest': rest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineStepsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? routineId,
    Value<String?>? activityId,
    Value<double>? sort,
    Value<int>? sets,
    Value<int?>? seconds,
    Value<int>? rest,
    Value<int>? rowid,
  }) {
    return RoutineStepsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      routineId: routineId ?? this.routineId,
      activityId: activityId ?? this.activityId,
      sort: sort ?? this.sort,
      sets: sets ?? this.sets,
      seconds: seconds ?? this.seconds,
      rest: rest ?? this.rest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rest.present) {
      map['rest'] = Variable<int>(rest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineStepsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('routineId: $routineId, ')
          ..write('activityId: $activityId, ')
          ..write('sort: $sort, ')
          ..write('sets: $sets, ')
          ..write('seconds: $seconds, ')
          ..write('rest: $rest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlacesTable extends Places with TableInfo<$PlacesTable, Place> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _radiusMeta = const VerificationMeta('radius');
  @override
  late final GeneratedColumn<double> radius = GeneratedColumn<double>(
    'radius',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(150),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    name,
    latitude,
    longitude,
    radius,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<Place> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('radius')) {
      context.handle(
        _radiusMeta,
        radius.isAcceptableOrUnknown(data['radius']!, _radiusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Place map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Place(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      radius: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}radius'],
      )!,
    );
  }

  @override
  $PlacesTable createAlias(String alias) {
    return $PlacesTable(attachedDatabase, alias);
  }
}

class Place extends DataClass implements Insertable<Place> {
  final String id;
  final bool deleted;
  final String meta;
  final String name;
  final double latitude;
  final double longitude;

  /// Metres.
  final double radius;
  const Place({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['name'] = Variable<String>(name);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['radius'] = Variable<double>(radius);
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      name: Value(name),
      latitude: Value(latitude),
      longitude: Value(longitude),
      radius: Value(radius),
    );
  }

  factory Place.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Place(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      radius: serializer.fromJson<double>(json['radius']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'radius': serializer.toJson<double>(radius),
    };
  }

  Place copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? name,
    double? latitude,
    double? longitude,
    double? radius,
  }) => Place(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    radius: radius ?? this.radius,
  );
  Place copyWithCompanion(PlacesCompanion data) {
    return Place(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      radius: data.radius.present ? data.radius.value : this.radius,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Place(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radius: $radius')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, name, latitude, longitude, radius);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Place &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.radius == this.radius);
}

class PlacesCompanion extends UpdateCompanion<Place> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> name;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> radius;
  final Value<int> rowid;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.radius = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlacesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.radius = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Place> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? radius,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlacesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? name,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? radius,
    Value<int>? rowid,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (radius.present) {
      map['radius'] = Variable<double>(radius.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radius: $radius, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaceTriggersTable extends PlaceTriggers
    with TableInfo<$PlaceTriggersTable, PlaceTrigger> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaceTriggersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Crossing, String> event =
      GeneratedColumn<String>(
        'event',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('enter'),
      ).withConverter<Crossing>($PlaceTriggersTable.$converterevent);
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _passOnMeta = const VerificationMeta('passOn');
  @override
  late final GeneratedColumn<bool> passOn = GeneratedColumn<bool>(
    'pass_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pass_on" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    templateId,
    placeId,
    event,
    minutes,
    passOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'place_triggers';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaceTrigger> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('pass_on')) {
      context.handle(
        _passOnMeta,
        passOn.isAcceptableOrUnknown(data['pass_on']!, _passOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaceTrigger map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceTrigger(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      )!,
      event: $PlaceTriggersTable.$converterevent.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}event'],
        )!,
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      passOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pass_on'],
      )!,
    );
  }

  @override
  $PlaceTriggersTable createAlias(String alias) {
    return $PlaceTriggersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Crossing, String, String> $converterevent =
      const EnumNameConverter<Crossing>(Crossing.values);
}

class PlaceTrigger extends DataClass implements Insertable<PlaceTrigger> {
  final String id;
  final bool deleted;
  final String meta;
  final String templateId;
  final String placeId;
  final Crossing event;
  final int minutes;
  final bool passOn;
  const PlaceTrigger({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.templateId,
    required this.placeId,
    required this.event,
    required this.minutes,
    required this.passOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['template_id'] = Variable<String>(templateId);
    map['place_id'] = Variable<String>(placeId);
    {
      map['event'] = Variable<String>(
        $PlaceTriggersTable.$converterevent.toSql(event),
      );
    }
    map['minutes'] = Variable<int>(minutes);
    map['pass_on'] = Variable<bool>(passOn);
    return map;
  }

  PlaceTriggersCompanion toCompanion(bool nullToAbsent) {
    return PlaceTriggersCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      templateId: Value(templateId),
      placeId: Value(placeId),
      event: Value(event),
      minutes: Value(minutes),
      passOn: Value(passOn),
    );
  }

  factory PlaceTrigger.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceTrigger(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      templateId: serializer.fromJson<String>(json['templateId']),
      placeId: serializer.fromJson<String>(json['placeId']),
      event: $PlaceTriggersTable.$converterevent.fromJson(
        serializer.fromJson<String>(json['event']),
      ),
      minutes: serializer.fromJson<int>(json['minutes']),
      passOn: serializer.fromJson<bool>(json['passOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'templateId': serializer.toJson<String>(templateId),
      'placeId': serializer.toJson<String>(placeId),
      'event': serializer.toJson<String>(
        $PlaceTriggersTable.$converterevent.toJson(event),
      ),
      'minutes': serializer.toJson<int>(minutes),
      'passOn': serializer.toJson<bool>(passOn),
    };
  }

  PlaceTrigger copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? templateId,
    String? placeId,
    Crossing? event,
    int? minutes,
    bool? passOn,
  }) => PlaceTrigger(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    templateId: templateId ?? this.templateId,
    placeId: placeId ?? this.placeId,
    event: event ?? this.event,
    minutes: minutes ?? this.minutes,
    passOn: passOn ?? this.passOn,
  );
  PlaceTrigger copyWithCompanion(PlaceTriggersCompanion data) {
    return PlaceTrigger(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      event: data.event.present ? data.event.value : this.event,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      passOn: data.passOn.present ? data.passOn.value : this.passOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceTrigger(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('templateId: $templateId, ')
          ..write('placeId: $placeId, ')
          ..write('event: $event, ')
          ..write('minutes: $minutes, ')
          ..write('passOn: $passOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    templateId,
    placeId,
    event,
    minutes,
    passOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceTrigger &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.templateId == this.templateId &&
          other.placeId == this.placeId &&
          other.event == this.event &&
          other.minutes == this.minutes &&
          other.passOn == this.passOn);
}

class PlaceTriggersCompanion extends UpdateCompanion<PlaceTrigger> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> templateId;
  final Value<String> placeId;
  final Value<Crossing> event;
  final Value<int> minutes;
  final Value<bool> passOn;
  final Value<int> rowid;
  const PlaceTriggersCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.templateId = const Value.absent(),
    this.placeId = const Value.absent(),
    this.event = const Value.absent(),
    this.minutes = const Value.absent(),
    this.passOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaceTriggersCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.templateId = const Value.absent(),
    this.placeId = const Value.absent(),
    this.event = const Value.absent(),
    this.minutes = const Value.absent(),
    this.passOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<PlaceTrigger> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? templateId,
    Expression<String>? placeId,
    Expression<String>? event,
    Expression<int>? minutes,
    Expression<bool>? passOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (templateId != null) 'template_id': templateId,
      if (placeId != null) 'place_id': placeId,
      if (event != null) 'event': event,
      if (minutes != null) 'minutes': minutes,
      if (passOn != null) 'pass_on': passOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaceTriggersCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? templateId,
    Value<String>? placeId,
    Value<Crossing>? event,
    Value<int>? minutes,
    Value<bool>? passOn,
    Value<int>? rowid,
  }) {
    return PlaceTriggersCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      templateId: templateId ?? this.templateId,
      placeId: placeId ?? this.placeId,
      event: event ?? this.event,
      minutes: minutes ?? this.minutes,
      passOn: passOn ?? this.passOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(
        $PlaceTriggersTable.$converterevent.toSql(event.value),
      );
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (passOn.present) {
      map['pass_on'] = Variable<bool>(passOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaceTriggersCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('templateId: $templateId, ')
          ..write('placeId: $placeId, ')
          ..write('event: $event, ')
          ..write('minutes: $minutes, ')
          ..write('passOn: $passOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('people'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF4F46E5),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    name,
    icon,
    color,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final String id;
  final bool deleted;
  final String meta;
  final String name;
  final String icon;
  final int color;
  final double sort;
  const Profile({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.name,
    required this.icon,
    required this.color,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['sort'] = Variable<double>(sort);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      sort: Value(sort),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      sort: serializer.fromJson<double>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'sort': serializer.toJson<double>(sort),
    };
  }

  Profile copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? name,
    String? icon,
    int? color,
    double? sort,
  }) => Profile(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    sort: sort ?? this.sort,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, name, icon, color, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.sort == this.sort);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<double> sort;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Profile> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<double>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<double>? sort,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LinksTable extends Links with TableInfo<$LinksTable, Link> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _metricIdMeta = const VerificationMeta(
    'metricId',
  );
  @override
  late final GeneratedColumn<String> metricId = GeneratedColumn<String>(
    'metric_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    activityId,
    metricId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'links';
  @override
  VerificationContext validateIntegrity(
    Insertable<Link> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('metric_id')) {
      context.handle(
        _metricIdMeta,
        metricId.isAcceptableOrUnknown(data['metric_id']!, _metricIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Link map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Link(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      metricId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_id'],
      )!,
    );
  }

  @override
  $LinksTable createAlias(String alias) {
    return $LinksTable(attachedDatabase, alias);
  }
}

class Link extends DataClass implements Insertable<Link> {
  final String id;
  final bool deleted;
  final String meta;
  final String activityId;
  final String metricId;
  const Link({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.activityId,
    required this.metricId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['activity_id'] = Variable<String>(activityId);
    map['metric_id'] = Variable<String>(metricId);
    return map;
  }

  LinksCompanion toCompanion(bool nullToAbsent) {
    return LinksCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      activityId: Value(activityId),
      metricId: Value(metricId),
    );
  }

  factory Link.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Link(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      activityId: serializer.fromJson<String>(json['activityId']),
      metricId: serializer.fromJson<String>(json['metricId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'activityId': serializer.toJson<String>(activityId),
      'metricId': serializer.toJson<String>(metricId),
    };
  }

  Link copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? activityId,
    String? metricId,
  }) => Link(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    activityId: activityId ?? this.activityId,
    metricId: metricId ?? this.metricId,
  );
  Link copyWithCompanion(LinksCompanion data) {
    return Link(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      metricId: data.metricId.present ? data.metricId.value : this.metricId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Link(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, activityId, metricId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Link &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.activityId == this.activityId &&
          other.metricId == this.metricId);
}

class LinksCompanion extends UpdateCompanion<Link> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> activityId;
  final Value<String> metricId;
  final Value<int> rowid;
  const LinksCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LinksCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.activityId = const Value.absent(),
    this.metricId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Link> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? activityId,
    Expression<String>? metricId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (activityId != null) 'activity_id': activityId,
      if (metricId != null) 'metric_id': metricId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LinksCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? activityId,
    Value<String>? metricId,
    Value<int>? rowid,
  }) {
    return LinksCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      activityId: activityId ?? this.activityId,
      metricId: metricId ?? this.metricId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (metricId.present) {
      map['metric_id'] = Variable<String>(metricId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LinksCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('activityId: $activityId, ')
          ..write('metricId: $metricId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF64748B),
  );
  @override
  List<GeneratedColumn> get $columns => [id, deleted, meta, name, color];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final bool deleted;
  final String meta;
  final String name;
  final int color;
  const Tag({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.name,
    required this.color,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      name: Value(name),
      color: Value(color),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
    };
  }

  Tag copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? name,
    int? color,
  }) => Tag(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    name: name ?? this.name,
    color: color ?? this.color,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, name, color);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.name == this.name &&
          other.color == this.color);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> name;
  final Value<int> color;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? name,
    Value<int>? color,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      name: name ?? this.name,
      color: color ?? this.color,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaggingsTable extends Taggings with TableInfo<$TaggingsTable, Tagging> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaggingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, deleted, meta, owner, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taggings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tagging> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tagging map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tagging(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $TaggingsTable createAlias(String alias) {
    return $TaggingsTable(attachedDatabase, alias);
  }
}

class Tagging extends DataClass implements Insertable<Tagging> {
  final String id;
  final bool deleted;
  final String meta;
  final String owner;
  final String tagId;
  const Tagging({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.owner,
    required this.tagId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['owner'] = Variable<String>(owner);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  TaggingsCompanion toCompanion(bool nullToAbsent) {
    return TaggingsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      owner: Value(owner),
      tagId: Value(tagId),
    );
  }

  factory Tagging.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tagging(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      owner: serializer.fromJson<String>(json['owner']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'owner': serializer.toJson<String>(owner),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  Tagging copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? owner,
    String? tagId,
  }) => Tagging(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    owner: owner ?? this.owner,
    tagId: tagId ?? this.tagId,
  );
  Tagging copyWithCompanion(TaggingsCompanion data) {
    return Tagging(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      owner: data.owner.present ? data.owner.value : this.owner,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tagging(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('owner: $owner, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deleted, meta, owner, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tagging &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.owner == this.owner &&
          other.tagId == this.tagId);
}

class TaggingsCompanion extends UpdateCompanion<Tagging> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> owner;
  final Value<String> tagId;
  final Value<int> rowid;
  const TaggingsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.owner = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaggingsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.owner = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Tagging> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? owner,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (owner != null) 'owner': owner,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaggingsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? owner,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return TaggingsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      owner: owner ?? this.owner,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaggingsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('owner: $owner, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoldersTable extends Folders with TableInfo<$FoldersTable, ItemFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _profilesMeta = const VerificationMeta(
    'profiles',
  );
  @override
  late final GeneratedColumn<String> profiles = GeneratedColumn<String>(
    'profiles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(mainProfile),
  );
  @override
  late final GeneratedColumnWithTypeConverter<FolderKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('lists'),
      ).withConverter<FolderKind>($FoldersTable.$converterkind);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('folder'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF64748B),
  );
  static const VerificationMeta _collapsedMeta = const VerificationMeta(
    'collapsed',
  );
  @override
  late final GeneratedColumn<bool> collapsed = GeneratedColumn<bool>(
    'collapsed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("collapsed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<double> sort = GeneratedColumn<double>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    profiles,
    kind,
    name,
    icon,
    color,
    collapsed,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('profiles')) {
      context.handle(
        _profilesMeta,
        profiles.isAcceptableOrUnknown(data['profiles']!, _profilesMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('collapsed')) {
      context.handle(
        _collapsedMeta,
        collapsed.isAcceptableOrUnknown(data['collapsed']!, _collapsedMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      )!,
      profiles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profiles'],
      )!,
      kind: $FoldersTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      collapsed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}collapsed'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $FoldersTable createAlias(String alias) {
    return $FoldersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FolderKind, String, String> $converterkind =
      const EnumNameConverter<FolderKind>(FolderKind.values);
}

class ItemFolder extends DataClass implements Insertable<ItemFolder> {
  final String id;
  final bool deleted;
  final String meta;
  final String profiles;
  final FolderKind kind;
  final String name;
  final String icon;
  final int color;
  final bool collapsed;
  final double sort;
  const ItemFolder({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.profiles,
    required this.kind,
    required this.name,
    required this.icon,
    required this.color,
    required this.collapsed,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['profiles'] = Variable<String>(profiles);
    {
      map['kind'] = Variable<String>($FoldersTable.$converterkind.toSql(kind));
    }
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['collapsed'] = Variable<bool>(collapsed);
    map['sort'] = Variable<double>(sort);
    return map;
  }

  FoldersCompanion toCompanion(bool nullToAbsent) {
    return FoldersCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      profiles: Value(profiles),
      kind: Value(kind),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      collapsed: Value(collapsed),
      sort: Value(sort),
    );
  }

  factory ItemFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemFolder(
      id: serializer.fromJson<String>(json['id']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      meta: serializer.fromJson<String>(json['meta']),
      profiles: serializer.fromJson<String>(json['profiles']),
      kind: $FoldersTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      collapsed: serializer.fromJson<bool>(json['collapsed']),
      sort: serializer.fromJson<double>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deleted': serializer.toJson<bool>(deleted),
      'meta': serializer.toJson<String>(meta),
      'profiles': serializer.toJson<String>(profiles),
      'kind': serializer.toJson<String>(
        $FoldersTable.$converterkind.toJson(kind),
      ),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'collapsed': serializer.toJson<bool>(collapsed),
      'sort': serializer.toJson<double>(sort),
    };
  }

  ItemFolder copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? profiles,
    FolderKind? kind,
    String? name,
    String? icon,
    int? color,
    bool? collapsed,
    double? sort,
  }) => ItemFolder(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    profiles: profiles ?? this.profiles,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    collapsed: collapsed ?? this.collapsed,
    sort: sort ?? this.sort,
  );
  ItemFolder copyWithCompanion(FoldersCompanion data) {
    return ItemFolder(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      profiles: data.profiles.present ? data.profiles.value : this.profiles,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      collapsed: data.collapsed.present ? data.collapsed.value : this.collapsed,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemFolder(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('collapsed: $collapsed, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deleted,
    meta,
    profiles,
    kind,
    name,
    icon,
    color,
    collapsed,
    sort,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemFolder &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.profiles == this.profiles &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.collapsed == this.collapsed &&
          other.sort == this.sort);
}

class FoldersCompanion extends UpdateCompanion<ItemFolder> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> profiles;
  final Value<FolderKind> kind;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<bool> collapsed;
  final Value<double> sort;
  final Value<int> rowid;
  const FoldersCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.collapsed = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoldersCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.profiles = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.collapsed = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<ItemFolder> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? profiles,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<bool>? collapsed,
    Expression<double>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (profiles != null) 'profiles': profiles,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (collapsed != null) 'collapsed': collapsed,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoldersCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? profiles,
    Value<FolderKind>? kind,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<bool>? collapsed,
    Value<double>? sort,
    Value<int>? rowid,
  }) {
    return FoldersCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      profiles: profiles ?? this.profiles,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      collapsed: collapsed ?? this.collapsed,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (profiles.present) {
      map['profiles'] = Variable<String>(profiles.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $FoldersTable.$converterkind.toSql(kind.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (collapsed.present) {
      map['collapsed'] = Variable<bool>(collapsed.value);
    }
    if (sort.present) {
      map['sort'] = Variable<double>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoldersCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('profiles: $profiles, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('collapsed: $collapsed, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalsTable extends Locals with TableInfo<$LocalsTable, Local> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'locals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Local> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Local map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Local(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $LocalsTable createAlias(String alias) {
    return $LocalsTable(attachedDatabase, alias);
  }
}

class Local extends DataClass implements Insertable<Local> {
  final String key;
  final String value;
  const Local({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalsCompanion toCompanion(bool nullToAbsent) {
    return LocalsCompanion(key: Value(key), value: Value(value));
  }

  factory Local.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Local(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Local copyWith({String? key, String? value}) =>
      Local(key: key ?? this.key, value: value ?? this.value);
  Local copyWithCompanion(LocalsCompanion data) {
    return Local(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Local(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Local && other.key == this.key && other.value == this.value);
}

class LocalsCompanion extends UpdateCompanion<Local> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Local> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  @override
  late final GeneratedColumn<String> line = GeneratedColumn<String>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [seq, line];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int seq;
  final String line;
  const OutboxData({required this.seq, required this.line});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['line'] = Variable<String>(line);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(seq: Value(seq), line: Value(line));
  }

  factory OutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      seq: serializer.fromJson<int>(json['seq']),
      line: serializer.fromJson<String>(json['line']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'line': serializer.toJson<String>(line),
    };
  }

  OutboxData copyWith({int? seq, String? line}) =>
      OutboxData(seq: seq ?? this.seq, line: line ?? this.line);
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      seq: data.seq.present ? data.seq.value : this.seq,
      line: data.line.present ? data.line.value : this.line,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('seq: $seq, ')
          ..write('line: $line')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, line);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData && other.seq == this.seq && other.line == this.line);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> seq;
  final Value<String> line;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.line = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String line,
  }) : line = Value(line);
  static Insertable<OutboxData> custom({
    Expression<int>? seq,
    Expression<String>? line,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (line != null) 'line': line,
    });
  }

  OutboxCompanion copyWith({Value<int>? seq, Value<String>? line}) {
    return OutboxCompanion(seq: seq ?? this.seq, line: line ?? this.line);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (line.present) {
      map['line'] = Variable<String>(line.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('line: $line')
          ..write(')'))
        .toString();
  }
}

class $ImportedTable extends Imported
    with TableInfo<$ImportedTable, ImportedData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [device, file];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'imported';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportedData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceMeta);
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    } else if (isInserting) {
      context.missing(_fileMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {device, file};
  @override
  ImportedData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportedData(
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      )!,
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
    );
  }

  @override
  $ImportedTable createAlias(String alias) {
    return $ImportedTable(attachedDatabase, alias);
  }
}

class ImportedData extends DataClass implements Insertable<ImportedData> {
  final String device;
  final String file;
  const ImportedData({required this.device, required this.file});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device'] = Variable<String>(device);
    map['file'] = Variable<String>(file);
    return map;
  }

  ImportedCompanion toCompanion(bool nullToAbsent) {
    return ImportedCompanion(device: Value(device), file: Value(file));
  }

  factory ImportedData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportedData(
      device: serializer.fromJson<String>(json['device']),
      file: serializer.fromJson<String>(json['file']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'device': serializer.toJson<String>(device),
      'file': serializer.toJson<String>(file),
    };
  }

  ImportedData copyWith({String? device, String? file}) =>
      ImportedData(device: device ?? this.device, file: file ?? this.file);
  ImportedData copyWithCompanion(ImportedCompanion data) {
    return ImportedData(
      device: data.device.present ? data.device.value : this.device,
      file: data.file.present ? data.file.value : this.file,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportedData(')
          ..write('device: $device, ')
          ..write('file: $file')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(device, file);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportedData &&
          other.device == this.device &&
          other.file == this.file);
}

class ImportedCompanion extends UpdateCompanion<ImportedData> {
  final Value<String> device;
  final Value<String> file;
  final Value<int> rowid;
  const ImportedCompanion({
    this.device = const Value.absent(),
    this.file = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportedCompanion.insert({
    required String device,
    required String file,
    this.rowid = const Value.absent(),
  }) : device = Value(device),
       file = Value(file);
  static Insertable<ImportedData> custom({
    Expression<String>? device,
    Expression<String>? file,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (device != null) 'device': device,
      if (file != null) 'file': file,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportedCompanion copyWith({
    Value<String>? device,
    Value<String>? file,
    Value<int>? rowid,
  }) {
    return ImportedCompanion(
      device: device ?? this.device,
      file: file ?? this.file,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportedCompanion(')
          ..write('device: $device, ')
          ..write('file: $file, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VersionsTable extends Versions with TableInfo<$VersionsTable, Version> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  @override
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
    'field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stampMeta = const VerificationMeta('stamp');
  @override
  late final GeneratedColumn<String> stamp = GeneratedColumn<String>(
    'stamp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, item, field, stamp, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Version> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('field')) {
      context.handle(
        _fieldMeta,
        field.isAcceptableOrUnknown(data['field']!, _fieldMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('stamp')) {
      context.handle(
        _stampMeta,
        stamp.isAcceptableOrUnknown(data['stamp']!, _stampMeta),
      );
    } else if (isInserting) {
      context.missing(_stampMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {item, kind, field, stamp};
  @override
  Version map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Version(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      field: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field'],
      )!,
      stamp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stamp'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $VersionsTable createAlias(String alias) {
    return $VersionsTable(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
}

class Version extends DataClass implements Insertable<Version> {
  final String kind;
  final String item;
  final String field;

  /// Clock stamp of the value.
  final String stamp;

  /// As JSON.
  final String value;
  const Version({
    required this.kind,
    required this.item,
    required this.field,
    required this.stamp,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['item'] = Variable<String>(item);
    map['field'] = Variable<String>(field);
    map['stamp'] = Variable<String>(stamp);
    map['value'] = Variable<String>(value);
    return map;
  }

  VersionsCompanion toCompanion(bool nullToAbsent) {
    return VersionsCompanion(
      kind: Value(kind),
      item: Value(item),
      field: Value(field),
      stamp: Value(stamp),
      value: Value(value),
    );
  }

  factory Version.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Version(
      kind: serializer.fromJson<String>(json['kind']),
      item: serializer.fromJson<String>(json['item']),
      field: serializer.fromJson<String>(json['field']),
      stamp: serializer.fromJson<String>(json['stamp']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'item': serializer.toJson<String>(item),
      'field': serializer.toJson<String>(field),
      'stamp': serializer.toJson<String>(stamp),
      'value': serializer.toJson<String>(value),
    };
  }

  Version copyWith({
    String? kind,
    String? item,
    String? field,
    String? stamp,
    String? value,
  }) => Version(
    kind: kind ?? this.kind,
    item: item ?? this.item,
    field: field ?? this.field,
    stamp: stamp ?? this.stamp,
    value: value ?? this.value,
  );
  Version copyWithCompanion(VersionsCompanion data) {
    return Version(
      kind: data.kind.present ? data.kind.value : this.kind,
      item: data.item.present ? data.item.value : this.item,
      field: data.field.present ? data.field.value : this.field,
      stamp: data.stamp.present ? data.stamp.value : this.stamp,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Version(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('field: $field, ')
          ..write('stamp: $stamp, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, item, field, stamp, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Version &&
          other.kind == this.kind &&
          other.item == this.item &&
          other.field == this.field &&
          other.stamp == this.stamp &&
          other.value == this.value);
}

class VersionsCompanion extends UpdateCompanion<Version> {
  final Value<String> kind;
  final Value<String> item;
  final Value<String> field;
  final Value<String> stamp;
  final Value<String> value;
  const VersionsCompanion({
    this.kind = const Value.absent(),
    this.item = const Value.absent(),
    this.field = const Value.absent(),
    this.stamp = const Value.absent(),
    this.value = const Value.absent(),
  });
  VersionsCompanion.insert({
    required String kind,
    required String item,
    required String field,
    required String stamp,
    required String value,
  }) : kind = Value(kind),
       item = Value(item),
       field = Value(field),
       stamp = Value(stamp),
       value = Value(value);
  static Insertable<Version> custom({
    Expression<String>? kind,
    Expression<String>? item,
    Expression<String>? field,
    Expression<String>? stamp,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (item != null) 'item': item,
      if (field != null) 'field': field,
      if (stamp != null) 'stamp': stamp,
      if (value != null) 'value': value,
    });
  }

  VersionsCompanion copyWith({
    Value<String>? kind,
    Value<String>? item,
    Value<String>? field,
    Value<String>? stamp,
    Value<String>? value,
  }) {
    return VersionsCompanion(
      kind: kind ?? this.kind,
      item: item ?? this.item,
      field: field ?? this.field,
      stamp: stamp ?? this.stamp,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (stamp.present) {
      map['stamp'] = Variable<String>(stamp.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VersionsCompanion(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('field: $field, ')
          ..write('stamp: $stamp, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $LogsTable extends Logs with TableInfo<$LogsTable, Log> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [seq, at, message];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Log> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  Log map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Log(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
    );
  }

  @override
  $LogsTable createAlias(String alias) {
    return $LogsTable(attachedDatabase, alias);
  }
}

class Log extends DataClass implements Insertable<Log> {
  final int seq;
  final int at;
  final String message;
  const Log({required this.seq, required this.at, required this.message});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['at'] = Variable<int>(at);
    map['message'] = Variable<String>(message);
    return map;
  }

  LogsCompanion toCompanion(bool nullToAbsent) {
    return LogsCompanion(
      seq: Value(seq),
      at: Value(at),
      message: Value(message),
    );
  }

  factory Log.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Log(
      seq: serializer.fromJson<int>(json['seq']),
      at: serializer.fromJson<int>(json['at']),
      message: serializer.fromJson<String>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'at': serializer.toJson<int>(at),
      'message': serializer.toJson<String>(message),
    };
  }

  Log copyWith({int? seq, int? at, String? message}) => Log(
    seq: seq ?? this.seq,
    at: at ?? this.at,
    message: message ?? this.message,
  );
  Log copyWithCompanion(LogsCompanion data) {
    return Log(
      seq: data.seq.present ? data.seq.value : this.seq,
      at: data.at.present ? data.at.value : this.at,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Log(')
          ..write('seq: $seq, ')
          ..write('at: $at, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, at, message);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Log &&
          other.seq == this.seq &&
          other.at == this.at &&
          other.message == this.message);
}

class LogsCompanion extends UpdateCompanion<Log> {
  final Value<int> seq;
  final Value<int> at;
  final Value<String> message;
  const LogsCompanion({
    this.seq = const Value.absent(),
    this.at = const Value.absent(),
    this.message = const Value.absent(),
  });
  LogsCompanion.insert({
    this.seq = const Value.absent(),
    required int at,
    required String message,
  }) : at = Value(at),
       message = Value(message);
  static Insertable<Log> custom({
    Expression<int>? seq,
    Expression<int>? at,
    Expression<String>? message,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (at != null) 'at': at,
      if (message != null) 'message': message,
    });
  }

  LogsCompanion copyWith({
    Value<int>? seq,
    Value<int>? at,
    Value<String>? message,
  }) {
    return LogsCompanion(
      seq: seq ?? this.seq,
      at: at ?? this.at,
      message: message ?? this.message,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogsCompanion(')
          ..write('seq: $seq, ')
          ..write('at: $at, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }
}

abstract class _$Db extends GeneratedDatabase {
  _$Db(QueryExecutor e) : super(e);
  $DbManager get managers => $DbManager(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $TaskListsTable taskLists = $TaskListsTable(this);
  late final $ListEntriesTable listEntries = $ListEntriesTable(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $MetricsTable metrics = $MetricsTable(this);
  late final $ActivityMetricsTable activityMetrics = $ActivityMetricsTable(
    this,
  );
  late final $TargetsTable targets = $TargetsTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $EntryValuesTable entryValues = $EntryValuesTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $ViewsTable views = $ViewsTable(this);
  late final $TriggersTable triggers = $TriggersTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $YieldsTable yields = $YieldsTable(this);
  late final $BookingsTable bookings = $BookingsTable(this);
  late final $RewardsTable rewards = $RewardsTable(this);
  late final $PricesTable prices = $PricesTable(this);
  late final $PurchasesTable purchases = $PurchasesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $BreaksTable breaks = $BreaksTable(this);
  late final $TaskParentsTable taskParents = $TaskParentsTable(this);
  late final $CodesTable codes = $CodesTable(this);
  late final $PromptsTable prompts = $PromptsTable(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $RoutineStepsTable routineSteps = $RoutineStepsTable(this);
  late final $PlacesTable places = $PlacesTable(this);
  late final $PlaceTriggersTable placeTriggers = $PlaceTriggersTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $LinksTable links = $LinksTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $TaggingsTable taggings = $TaggingsTable(this);
  late final $FoldersTable folders = $FoldersTable(this);
  late final $LocalsTable locals = $LocalsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $ImportedTable imported = $ImportedTable(this);
  late final $VersionsTable versions = $VersionsTable(this);
  late final $LogsTable logs = $LogsTable(this);
  late final Index tasksParent = Index(
    'tasks_parent',
    'CREATE INDEX tasks_parent ON tasks (parent_id)',
  );
  late final Index tasksTemplate = Index(
    'tasks_template',
    'CREATE INDEX tasks_template ON tasks (template_id)',
  );
  late final Index listEntriesTask = Index(
    'list_entries_task',
    'CREATE INDEX list_entries_task ON list_entries (task_id)',
  );
  late final Index targetsTask = Index(
    'targets_task',
    'CREATE INDEX targets_task ON targets (task_id)',
  );
  late final Index entriesActivity = Index(
    'entries_activity',
    'CREATE INDEX entries_activity ON entries (activity_id, started_at)',
  );
  late final Index entriesTask = Index(
    'entries_task',
    'CREATE INDEX entries_task ON entries (task_id)',
  );
  late final Index entriesSource = Index(
    'entries_source',
    'CREATE INDEX entries_source ON entries (source)',
  );
  late final Index entriesDay = Index(
    'entries_day',
    'CREATE INDEX entries_day ON entries (day)',
  );
  late final Index entriesMerged = Index(
    'entries_merged',
    'CREATE INDEX entries_merged ON entries (merged_into)',
  );
  late final Index entryValuesEntry = Index(
    'entry_values_entry',
    'CREATE INDEX entry_values_entry ON entry_values (entry_id)',
  );
  late final Index remindersTask = Index(
    'reminders_task',
    'CREATE INDEX reminders_task ON reminders (task_id)',
  );
  late final Index triggersTemplate = Index(
    'triggers_template',
    'CREATE INDEX triggers_template ON triggers (template_id)',
  );
  late final Index yieldsOwner = Index(
    'yields_owner',
    'CREATE INDEX yields_owner ON yields (owner)',
  );
  late final Index bookingsAccount = Index(
    'bookings_account',
    'CREATE INDEX bookings_account ON bookings (account)',
  );
  late final Index bookingsSource = Index(
    'bookings_source',
    'CREATE INDEX bookings_source ON bookings (source)',
  );
  late final Index goalsActivity = Index(
    'goals_activity',
    'CREATE INDEX goals_activity ON goals (activity_id)',
  );
  late final Index taskParentsParent = Index(
    'task_parents_parent',
    'CREATE INDEX task_parents_parent ON task_parents (parent_id)',
  );
  late final Index promptsActivity = Index(
    'prompts_activity',
    'CREATE INDEX prompts_activity ON prompts (activity_id)',
  );
  late final Index routineStepsRoutine = Index(
    'routine_steps_routine',
    'CREATE INDEX routine_steps_routine ON routine_steps (routine_id)',
  );
  late final Index taggingsOwner = Index(
    'taggings_owner',
    'CREATE INDEX taggings_owner ON taggings (owner)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tasks,
    taskLists,
    listEntries,
    activities,
    metrics,
    activityMetrics,
    targets,
    entries,
    entryValues,
    sessions,
    settings,
    reminders,
    views,
    triggers,
    accounts,
    yields,
    bookings,
    rewards,
    prices,
    purchases,
    goals,
    breaks,
    taskParents,
    codes,
    prompts,
    routines,
    routineSteps,
    places,
    placeTriggers,
    profiles,
    links,
    tags,
    taggings,
    folders,
    locals,
    outbox,
    imported,
    versions,
    logs,
    tasksParent,
    tasksTemplate,
    listEntriesTask,
    targetsTask,
    entriesActivity,
    entriesTask,
    entriesSource,
    entriesDay,
    entriesMerged,
    entryValuesEntry,
    remindersTask,
    triggersTemplate,
    yieldsOwner,
    bookingsAccount,
    bookingsSource,
    goalsActivity,
    taskParentsParent,
    promptsActivity,
    routineStepsRoutine,
    taggingsOwner,
  ];
}

typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String> title,
  Value<String> notes,
  Value<String?> parentId,
  Value<double> sort,
  Value<int> priority,
  Value<Status> status,
  Value<int?> closedAt,
  Value<int> since,
  Value<String?> start,
  Value<String?> plannedStart,
  Value<String?> plannedEnd,
  Value<String?> due,
  Value<bool> inToday,
  Value<bool> autoComplete,
  Value<bool> countExternal,
  Value<int?> estimate,
  Value<int> xp,
  Value<double> xpPart,
  Value<bool> listed,
  Value<bool> isTemplate,
  Value<String?> rrule,
  Value<String?> repeatFrom,
  Value<bool> afterDone,
  Value<Backlog> backlog,
  Value<String?> pausedUntil,
  Value<bool> restless,
  Value<String> label,
  Value<String?> templateId,
  Value<String?> occurrence,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String> title,
  Value<String> notes,
  Value<String?> parentId,
  Value<double> sort,
  Value<int> priority,
  Value<Status> status,
  Value<int?> closedAt,
  Value<int> since,
  Value<String?> start,
  Value<String?> plannedStart,
  Value<String?> plannedEnd,
  Value<String?> due,
  Value<bool> inToday,
  Value<bool> autoComplete,
  Value<bool> countExternal,
  Value<int?> estimate,
  Value<int> xp,
  Value<double> xpPart,
  Value<bool> listed,
  Value<bool> isTemplate,
  Value<String?> rrule,
  Value<String?> repeatFrom,
  Value<bool> afterDone,
  Value<Backlog> backlog,
  Value<String?> pausedUntil,
  Value<bool> restless,
  Value<String> label,
  Value<String?> templateId,
  Value<String?> occurrence,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$Db, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Status, Status, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plannedStart => $composableBuilder(
    column: $table.plannedStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plannedEnd => $composableBuilder(
    column: $table.plannedEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inToday => $composableBuilder(
    column: $table.inToday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoComplete => $composableBuilder(
    column: $table.autoComplete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get countExternal => $composableBuilder(
    column: $table.countExternal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimate => $composableBuilder(
    column: $table.estimate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get xpPart => $composableBuilder(
    column: $table.xpPart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get listed => $composableBuilder(
    column: $table.listed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTemplate => $composableBuilder(
    column: $table.isTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatFrom => $composableBuilder(
    column: $table.repeatFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get afterDone => $composableBuilder(
    column: $table.afterDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Backlog, Backlog, String> get backlog =>
      $composableBuilder(
        column: $table.backlog,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get restless => $composableBuilder(
    column: $table.restless,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrence => $composableBuilder(
    column: $table.occurrence,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer extends Composer<_$Db, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedStart => $composableBuilder(
    column: $table.plannedStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedEnd => $composableBuilder(
    column: $table.plannedEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inToday => $composableBuilder(
    column: $table.inToday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoComplete => $composableBuilder(
    column: $table.autoComplete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get countExternal => $composableBuilder(
    column: $table.countExternal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimate => $composableBuilder(
    column: $table.estimate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get xpPart => $composableBuilder(
    column: $table.xpPart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get listed => $composableBuilder(
    column: $table.listed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTemplate => $composableBuilder(
    column: $table.isTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rrule => $composableBuilder(
    column: $table.rrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatFrom => $composableBuilder(
    column: $table.repeatFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get afterDone => $composableBuilder(
    column: $table.afterDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backlog => $composableBuilder(
    column: $table.backlog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get restless => $composableBuilder(
    column: $table.restless,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrence => $composableBuilder(
    column: $table.occurrence,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer extends Composer<_$Db, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Status, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<int> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);

  GeneratedColumn<String> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<String> get plannedStart => $composableBuilder(
    column: $table.plannedStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plannedEnd => $composableBuilder(
    column: $table.plannedEnd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<bool> get inToday =>
      $composableBuilder(column: $table.inToday, builder: (column) => column);

  GeneratedColumn<bool> get autoComplete => $composableBuilder(
    column: $table.autoComplete,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get countExternal => $composableBuilder(
    column: $table.countExternal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimate =>
      $composableBuilder(column: $table.estimate, builder: (column) => column);

  GeneratedColumn<int> get xp =>
      $composableBuilder(column: $table.xp, builder: (column) => column);

  GeneratedColumn<double> get xpPart =>
      $composableBuilder(column: $table.xpPart, builder: (column) => column);

  GeneratedColumn<bool> get listed =>
      $composableBuilder(column: $table.listed, builder: (column) => column);

  GeneratedColumn<bool> get isTemplate => $composableBuilder(
    column: $table.isTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rrule =>
      $composableBuilder(column: $table.rrule, builder: (column) => column);

  GeneratedColumn<String> get repeatFrom => $composableBuilder(
    column: $table.repeatFrom,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get afterDone =>
      $composableBuilder(column: $table.afterDone, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Backlog, String> get backlog =>
      $composableBuilder(column: $table.backlog, builder: (column) => column);

  GeneratedColumn<String> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get restless =>
      $composableBuilder(column: $table.restless, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurrence => $composableBuilder(
    column: $table.occurrence,
    builder: (column) => column,
  );
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TasksTable,
          Task,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (Task, BaseReferences<_$Db, $TasksTable, Task>),
          Task,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$Db db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<Status> status = const Value.absent(),
                Value<int?> closedAt = const Value.absent(),
                Value<int> since = const Value.absent(),
                Value<String?> start = const Value.absent(),
                Value<String?> plannedStart = const Value.absent(),
                Value<String?> plannedEnd = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<bool> inToday = const Value.absent(),
                Value<bool> autoComplete = const Value.absent(),
                Value<bool> countExternal = const Value.absent(),
                Value<int?> estimate = const Value.absent(),
                Value<int> xp = const Value.absent(),
                Value<double> xpPart = const Value.absent(),
                Value<bool> listed = const Value.absent(),
                Value<bool> isTemplate = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String?> repeatFrom = const Value.absent(),
                Value<bool> afterDone = const Value.absent(),
                Value<Backlog> backlog = const Value.absent(),
                Value<String?> pausedUntil = const Value.absent(),
                Value<bool> restless = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> occurrence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                title: title,
                notes: notes,
                parentId: parentId,
                sort: sort,
                priority: priority,
                status: status,
                closedAt: closedAt,
                since: since,
                start: start,
                plannedStart: plannedStart,
                plannedEnd: plannedEnd,
                due: due,
                inToday: inToday,
                autoComplete: autoComplete,
                countExternal: countExternal,
                estimate: estimate,
                xp: xp,
                xpPart: xpPart,
                listed: listed,
                isTemplate: isTemplate,
                rrule: rrule,
                repeatFrom: repeatFrom,
                afterDone: afterDone,
                backlog: backlog,
                pausedUntil: pausedUntil,
                restless: restless,
                label: label,
                templateId: templateId,
                occurrence: occurrence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<Status> status = const Value.absent(),
                Value<int?> closedAt = const Value.absent(),
                Value<int> since = const Value.absent(),
                Value<String?> start = const Value.absent(),
                Value<String?> plannedStart = const Value.absent(),
                Value<String?> plannedEnd = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<bool> inToday = const Value.absent(),
                Value<bool> autoComplete = const Value.absent(),
                Value<bool> countExternal = const Value.absent(),
                Value<int?> estimate = const Value.absent(),
                Value<int> xp = const Value.absent(),
                Value<double> xpPart = const Value.absent(),
                Value<bool> listed = const Value.absent(),
                Value<bool> isTemplate = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String?> repeatFrom = const Value.absent(),
                Value<bool> afterDone = const Value.absent(),
                Value<Backlog> backlog = const Value.absent(),
                Value<String?> pausedUntil = const Value.absent(),
                Value<bool> restless = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> occurrence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                title: title,
                notes: notes,
                parentId: parentId,
                sort: sort,
                priority: priority,
                status: status,
                closedAt: closedAt,
                since: since,
                start: start,
                plannedStart: plannedStart,
                plannedEnd: plannedEnd,
                due: due,
                inToday: inToday,
                autoComplete: autoComplete,
                countExternal: countExternal,
                estimate: estimate,
                xp: xp,
                xpPart: xpPart,
                listed: listed,
                isTemplate: isTemplate,
                rrule: rrule,
                repeatFrom: repeatFrom,
                afterDone: afterDone,
                backlog: backlog,
                pausedUntil: pausedUntil,
                restless: restless,
                label: label,
                templateId: templateId,
                occurrence: occurrence,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, Task>(table),
                  BaseReferences<_$Db, $TasksTable, Task>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TasksTable,
      Task,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (Task, BaseReferences<_$Db, $TasksTable, Task>),
      Task,
      PrefetchHooks Function()
    >;
typedef $$TaskListsTableCreateCompanionBuilder = TaskListsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String?> folderId,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<String?> parentId,
  Value<double> sort,
  Value<String?> defaultsId,
  Value<int> rowid,
});
typedef $$TaskListsTableUpdateCompanionBuilder = TaskListsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String?> folderId,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<String?> parentId,
  Value<double> sort,
  Value<String?> defaultsId,
  Value<int> rowid,
});

class $$TaskListsTableFilterComposer extends Composer<_$Db, $TaskListsTable> {
  $$TaskListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultsId => $composableBuilder(
    column: $table.defaultsId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaskListsTableOrderingComposer extends Composer<_$Db, $TaskListsTable> {
  $$TaskListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultsId => $composableBuilder(
    column: $table.defaultsId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskListsTableAnnotationComposer
    extends Composer<_$Db, $TaskListsTable> {
  $$TaskListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<String> get defaultsId => $composableBuilder(
    column: $table.defaultsId,
    builder: (column) => column,
  );
}

class $$TaskListsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TaskListsTable,
          TaskList,
          $$TaskListsTableFilterComposer,
          $$TaskListsTableOrderingComposer,
          $$TaskListsTableAnnotationComposer,
          $$TaskListsTableCreateCompanionBuilder,
          $$TaskListsTableUpdateCompanionBuilder,
          (TaskList, BaseReferences<_$Db, $TaskListsTable, TaskList>),
          TaskList,
          PrefetchHooks Function()
        > {
  $$TaskListsTableTableManager(_$Db db, $TaskListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<String?> defaultsId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                folderId: folderId,
                name: name,
                icon: icon,
                color: color,
                parentId: parentId,
                sort: sort,
                defaultsId: defaultsId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<String?> defaultsId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                folderId: folderId,
                name: name,
                icon: icon,
                color: color,
                parentId: parentId,
                sort: sort,
                defaultsId: defaultsId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskListsTable, TaskList>(table),
                  BaseReferences<_$Db, $TaskListsTable, TaskList>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaskListsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TaskListsTable,
      TaskList,
      $$TaskListsTableFilterComposer,
      $$TaskListsTableOrderingComposer,
      $$TaskListsTableAnnotationComposer,
      $$TaskListsTableCreateCompanionBuilder,
      $$TaskListsTableUpdateCompanionBuilder,
      (TaskList, BaseReferences<_$Db, $TaskListsTable, TaskList>),
      TaskList,
      PrefetchHooks Function()
    >;
typedef $$ListEntriesTableCreateCompanionBuilder =
    ListEntriesCompanion Function({
      required String id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> taskId,
      Value<String> listId,
      Value<double> sort,
      Value<int> rowid,
    });
typedef $$ListEntriesTableUpdateCompanionBuilder =
    ListEntriesCompanion Function({
      Value<String> id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> taskId,
      Value<String> listId,
      Value<double> sort,
      Value<int> rowid,
    });

class $$ListEntriesTableFilterComposer
    extends Composer<_$Db, $ListEntriesTable> {
  $$ListEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListEntriesTableOrderingComposer
    extends Composer<_$Db, $ListEntriesTable> {
  $$ListEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListEntriesTableAnnotationComposer
    extends Composer<_$Db, $ListEntriesTable> {
  $$ListEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get listId =>
      $composableBuilder(column: $table.listId, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$ListEntriesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $ListEntriesTable,
          ListEntry,
          $$ListEntriesTableFilterComposer,
          $$ListEntriesTableOrderingComposer,
          $$ListEntriesTableAnnotationComposer,
          $$ListEntriesTableCreateCompanionBuilder,
          $$ListEntriesTableUpdateCompanionBuilder,
          (ListEntry, BaseReferences<_$Db, $ListEntriesTable, ListEntry>),
          ListEntry,
          PrefetchHooks Function()
        > {
  $$ListEntriesTableTableManager(_$Db db, $ListEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> listId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListEntriesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                listId: listId,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> listId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListEntriesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                listId: listId,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListEntriesTable, ListEntry>(table),
                  BaseReferences<_$Db, $ListEntriesTable, ListEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $ListEntriesTable,
      ListEntry,
      $$ListEntriesTableFilterComposer,
      $$ListEntriesTableOrderingComposer,
      $$ListEntriesTableAnnotationComposer,
      $$ListEntriesTableCreateCompanionBuilder,
      $$ListEntriesTableUpdateCompanionBuilder,
      (ListEntry, BaseReferences<_$Db, $ListEntriesTable, ListEntry>),
      ListEntry,
      PrefetchHooks Function()
    >;
typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String?> folderId,
  Value<String> name,
  Value<String> notes,
  Value<String> icon,
  Value<int> color,
  Value<bool> archived,
  Value<bool?> useSets,
  Value<int?> rest,
  Value<String?> derived,
  Value<double> sort,
  Value<int> rowid,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String?> folderId,
  Value<String> name,
  Value<String> notes,
  Value<String> icon,
  Value<int> color,
  Value<bool> archived,
  Value<bool?> useSets,
  Value<int?> rest,
  Value<String?> derived,
  Value<double> sort,
  Value<int> rowid,
});

class $$ActivitiesTableFilterComposer extends Composer<_$Db, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get useSets => $composableBuilder(
    column: $table.useSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get derived => $composableBuilder(
    column: $table.derived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$Db, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get useSets => $composableBuilder(
    column: $table.useSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get derived => $composableBuilder(
    column: $table.derived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$Db, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profiles =>
      $composableBuilder(column: $table.profiles, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<bool> get useSets =>
      $composableBuilder(column: $table.useSets, builder: (column) => column);

  GeneratedColumn<int> get rest =>
      $composableBuilder(column: $table.rest, builder: (column) => column);

  GeneratedColumn<String> get derived =>
      $composableBuilder(column: $table.derived, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $ActivitiesTable,
          Activity,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (Activity, BaseReferences<_$Db, $ActivitiesTable, Activity>),
          Activity,
          PrefetchHooks Function()
        > {
  $$ActivitiesTableTableManager(_$Db db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool?> useSets = const Value.absent(),
                Value<int?> rest = const Value.absent(),
                Value<String?> derived = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                folderId: folderId,
                name: name,
                notes: notes,
                icon: icon,
                color: color,
                archived: archived,
                useSets: useSets,
                rest: rest,
                derived: derived,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool?> useSets = const Value.absent(),
                Value<int?> rest = const Value.absent(),
                Value<String?> derived = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                folderId: folderId,
                name: name,
                notes: notes,
                icon: icon,
                color: color,
                archived: archived,
                useSets: useSets,
                rest: rest,
                derived: derived,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, Activity>(table),
                  BaseReferences<_$Db, $ActivitiesTable, Activity>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $ActivitiesTable,
      Activity,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (Activity, BaseReferences<_$Db, $ActivitiesTable, Activity>),
      Activity,
      PrefetchHooks Function()
    >;
typedef $$MetricsTableCreateCompanionBuilder = MetricsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<Dimension> dimension,
  Value<String> unit,
  Value<Aggregation> aggregation,
  Value<double> sort,
  Value<MetricKind> kind,
  Value<String> answers,
  Value<bool> endDay,
  Value<int> rowid,
});
typedef $$MetricsTableUpdateCompanionBuilder = MetricsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<Dimension> dimension,
  Value<String> unit,
  Value<Aggregation> aggregation,
  Value<double> sort,
  Value<MetricKind> kind,
  Value<String> answers,
  Value<bool> endDay,
  Value<int> rowid,
});

class $$MetricsTableFilterComposer extends Composer<_$Db, $MetricsTable> {
  $$MetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Dimension, Dimension, String> get dimension =>
      $composableBuilder(
        column: $table.dimension,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Aggregation, Aggregation, String>
  get aggregation => $composableBuilder(
    column: $table.aggregation,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MetricKind, MetricKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetricsTableOrderingComposer extends Composer<_$Db, $MetricsTable> {
  $$MetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregation => $composableBuilder(
    column: $table.aggregation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetricsTableAnnotationComposer extends Composer<_$Db, $MetricsTable> {
  $$MetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dimension, String> get dimension =>
      $composableBuilder(column: $table.dimension, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Aggregation, String> get aggregation =>
      $composableBuilder(
        column: $table.aggregation,
        builder: (column) => column,
      );

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MetricKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get answers =>
      $composableBuilder(column: $table.answers, builder: (column) => column);

  GeneratedColumn<bool> get endDay =>
      $composableBuilder(column: $table.endDay, builder: (column) => column);
}

class $$MetricsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $MetricsTable,
          Metric,
          $$MetricsTableFilterComposer,
          $$MetricsTableOrderingComposer,
          $$MetricsTableAnnotationComposer,
          $$MetricsTableCreateCompanionBuilder,
          $$MetricsTableUpdateCompanionBuilder,
          (Metric, BaseReferences<_$Db, $MetricsTable, Metric>),
          Metric,
          PrefetchHooks Function()
        > {
  $$MetricsTableTableManager(_$Db db, $MetricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Dimension> dimension = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<Aggregation> aggregation = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<MetricKind> kind = const Value.absent(),
                Value<String> answers = const Value.absent(),
                Value<bool> endDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetricsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                dimension: dimension,
                unit: unit,
                aggregation: aggregation,
                sort: sort,
                kind: kind,
                answers: answers,
                endDay: endDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Dimension> dimension = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<Aggregation> aggregation = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<MetricKind> kind = const Value.absent(),
                Value<String> answers = const Value.absent(),
                Value<bool> endDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetricsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                dimension: dimension,
                unit: unit,
                aggregation: aggregation,
                sort: sort,
                kind: kind,
                answers: answers,
                endDay: endDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetricsTable, Metric>(table),
                  BaseReferences<_$Db, $MetricsTable, Metric>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $MetricsTable,
      Metric,
      $$MetricsTableFilterComposer,
      $$MetricsTableOrderingComposer,
      $$MetricsTableAnnotationComposer,
      $$MetricsTableCreateCompanionBuilder,
      $$MetricsTableUpdateCompanionBuilder,
      (Metric, BaseReferences<_$Db, $MetricsTable, Metric>),
      Metric,
      PrefetchHooks Function()
    >;
typedef $$ActivityMetricsTableCreateCompanionBuilder =
    ActivityMetricsCompanion Function({
      required String id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> activityId,
      Value<String> metricId,
      Value<TimeMode> mode,
      Value<String?> unit,
      Value<String> steps,
      Value<bool> overflow,
      Value<double> sort,
      Value<double?> raise,
      Value<int> raiseSets,
      Value<double> raiseAt,
      Value<int> rowid,
    });
typedef $$ActivityMetricsTableUpdateCompanionBuilder =
    ActivityMetricsCompanion Function({
      Value<String> id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> activityId,
      Value<String> metricId,
      Value<TimeMode> mode,
      Value<String?> unit,
      Value<String> steps,
      Value<bool> overflow,
      Value<double> sort,
      Value<double?> raise,
      Value<int> raiseSets,
      Value<double> raiseAt,
      Value<int> rowid,
    });

class $$ActivityMetricsTableFilterComposer
    extends Composer<_$Db, $ActivityMetricsTable> {
  $$ActivityMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TimeMode, TimeMode, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get overflow => $composableBuilder(
    column: $table.overflow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get raise => $composableBuilder(
    column: $table.raise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get raiseSets => $composableBuilder(
    column: $table.raiseSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get raiseAt => $composableBuilder(
    column: $table.raiseAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivityMetricsTableOrderingComposer
    extends Composer<_$Db, $ActivityMetricsTable> {
  $$ActivityMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get overflow => $composableBuilder(
    column: $table.overflow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get raise => $composableBuilder(
    column: $table.raise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get raiseSets => $composableBuilder(
    column: $table.raiseSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get raiseAt => $composableBuilder(
    column: $table.raiseAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivityMetricsTableAnnotationComposer
    extends Composer<_$Db, $ActivityMetricsTable> {
  $$ActivityMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metricId =>
      $composableBuilder(column: $table.metricId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TimeMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<bool> get overflow =>
      $composableBuilder(column: $table.overflow, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<double> get raise =>
      $composableBuilder(column: $table.raise, builder: (column) => column);

  GeneratedColumn<int> get raiseSets =>
      $composableBuilder(column: $table.raiseSets, builder: (column) => column);

  GeneratedColumn<double> get raiseAt =>
      $composableBuilder(column: $table.raiseAt, builder: (column) => column);
}

class $$ActivityMetricsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $ActivityMetricsTable,
          ActivityMetric,
          $$ActivityMetricsTableFilterComposer,
          $$ActivityMetricsTableOrderingComposer,
          $$ActivityMetricsTableAnnotationComposer,
          $$ActivityMetricsTableCreateCompanionBuilder,
          $$ActivityMetricsTableUpdateCompanionBuilder,
          (
            ActivityMetric,
            BaseReferences<_$Db, $ActivityMetricsTable, ActivityMetric>,
          ),
          ActivityMetric,
          PrefetchHooks Function()
        > {
  $$ActivityMetricsTableTableManager(_$Db db, $ActivityMetricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityMetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityMetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityMetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<TimeMode> mode = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String> steps = const Value.absent(),
                Value<bool> overflow = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<double?> raise = const Value.absent(),
                Value<int> raiseSets = const Value.absent(),
                Value<double> raiseAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityMetricsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                metricId: metricId,
                mode: mode,
                unit: unit,
                steps: steps,
                overflow: overflow,
                sort: sort,
                raise: raise,
                raiseSets: raiseSets,
                raiseAt: raiseAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<TimeMode> mode = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String> steps = const Value.absent(),
                Value<bool> overflow = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<double?> raise = const Value.absent(),
                Value<int> raiseSets = const Value.absent(),
                Value<double> raiseAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityMetricsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                metricId: metricId,
                mode: mode,
                unit: unit,
                steps: steps,
                overflow: overflow,
                sort: sort,
                raise: raise,
                raiseSets: raiseSets,
                raiseAt: raiseAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityMetricsTable, ActivityMetric>(table),
                  BaseReferences<_$Db, $ActivityMetricsTable, ActivityMetric>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivityMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $ActivityMetricsTable,
      ActivityMetric,
      $$ActivityMetricsTableFilterComposer,
      $$ActivityMetricsTableOrderingComposer,
      $$ActivityMetricsTableAnnotationComposer,
      $$ActivityMetricsTableCreateCompanionBuilder,
      $$ActivityMetricsTableUpdateCompanionBuilder,
      (
        ActivityMetric,
        BaseReferences<_$Db, $ActivityMetricsTable, ActivityMetric>,
      ),
      ActivityMetric,
      PrefetchHooks Function()
    >;
typedef $$TargetsTableCreateCompanionBuilder = TargetsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> taskId,
  Value<String> activityId,
  Value<String> metricId,
  Value<double> value,
  Value<int> rowid,
});
typedef $$TargetsTableUpdateCompanionBuilder = TargetsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> taskId,
  Value<String> activityId,
  Value<String> metricId,
  Value<double> value,
  Value<int> rowid,
});

class $$TargetsTableFilterComposer extends Composer<_$Db, $TargetsTable> {
  $$TargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TargetsTableOrderingComposer extends Composer<_$Db, $TargetsTable> {
  $$TargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TargetsTableAnnotationComposer extends Composer<_$Db, $TargetsTable> {
  $$TargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metricId =>
      $composableBuilder(column: $table.metricId, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$TargetsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TargetsTable,
          Target,
          $$TargetsTableFilterComposer,
          $$TargetsTableOrderingComposer,
          $$TargetsTableAnnotationComposer,
          $$TargetsTableCreateCompanionBuilder,
          $$TargetsTableUpdateCompanionBuilder,
          (Target, BaseReferences<_$Db, $TargetsTable, Target>),
          Target,
          PrefetchHooks Function()
        > {
  $$TargetsTableTableManager(_$Db db, $TargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                activityId: activityId,
                metricId: metricId,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                activityId: activityId,
                metricId: metricId,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TargetsTable, Target>(table),
                  BaseReferences<_$Db, $TargetsTable, Target>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TargetsTable,
      Target,
      $$TargetsTableFilterComposer,
      $$TargetsTableOrderingComposer,
      $$TargetsTableAnnotationComposer,
      $$TargetsTableCreateCompanionBuilder,
      $$TargetsTableUpdateCompanionBuilder,
      (Target, BaseReferences<_$Db, $TargetsTable, Target>),
      Target,
      PrefetchHooks Function()
    >;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String?> activityId,
  Value<String?> taskId,
  Value<int> startedAt,
  Value<int> endedAt,
  Value<String> day,
  Value<String> note,
  Value<String> source,
  Value<String?> mergedInto,
  Value<int> rowid,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String?> activityId,
  Value<String?> taskId,
  Value<int> startedAt,
  Value<int> endedAt,
  Value<String> day,
  Value<String> note,
  Value<String> source,
  Value<String?> mergedInto,
  Value<int> rowid,
});

class $$EntriesTableFilterComposer extends Composer<_$Db, $EntriesTable> {
  $$EntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mergedInto => $composableBuilder(
    column: $table.mergedInto,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntriesTableOrderingComposer extends Composer<_$Db, $EntriesTable> {
  $$EntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mergedInto => $composableBuilder(
    column: $table.mergedInto,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntriesTableAnnotationComposer extends Composer<_$Db, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get mergedInto => $composableBuilder(
    column: $table.mergedInto,
    builder: (column) => column,
  );
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $EntriesTable,
          Entry,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (Entry, BaseReferences<_$Db, $EntriesTable, Entry>),
          Entry,
          PrefetchHooks Function()
        > {
  $$EntriesTableTableManager(_$Db db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int> endedAt = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> mergedInto = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                taskId: taskId,
                startedAt: startedAt,
                endedAt: endedAt,
                day: day,
                note: note,
                source: source,
                mergedInto: mergedInto,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int> endedAt = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> mergedInto = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                taskId: taskId,
                startedAt: startedAt,
                endedAt: endedAt,
                day: day,
                note: note,
                source: source,
                mergedInto: mergedInto,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, Entry>(table),
                  BaseReferences<_$Db, $EntriesTable, Entry>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $EntriesTable,
      Entry,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (Entry, BaseReferences<_$Db, $EntriesTable, Entry>),
      Entry,
      PrefetchHooks Function()
    >;
typedef $$EntryValuesTableCreateCompanionBuilder =
    EntryValuesCompanion Function({
      required String id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> entryId,
      Value<String> metricId,
      Value<int> setIndex,
      Value<double> value,
      Value<int> rowid,
    });
typedef $$EntryValuesTableUpdateCompanionBuilder =
    EntryValuesCompanion Function({
      Value<String> id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> entryId,
      Value<String> metricId,
      Value<int> setIndex,
      Value<double> value,
      Value<int> rowid,
    });

class $$EntryValuesTableFilterComposer
    extends Composer<_$Db, $EntryValuesTable> {
  $$EntryValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntryValuesTableOrderingComposer
    extends Composer<_$Db, $EntryValuesTable> {
  $$EntryValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntryValuesTableAnnotationComposer
    extends Composer<_$Db, $EntryValuesTable> {
  $$EntryValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get metricId =>
      $composableBuilder(column: $table.metricId, builder: (column) => column);

  GeneratedColumn<int> get setIndex =>
      $composableBuilder(column: $table.setIndex, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$EntryValuesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $EntryValuesTable,
          EntryValue,
          $$EntryValuesTableFilterComposer,
          $$EntryValuesTableOrderingComposer,
          $$EntryValuesTableAnnotationComposer,
          $$EntryValuesTableCreateCompanionBuilder,
          $$EntryValuesTableUpdateCompanionBuilder,
          (EntryValue, BaseReferences<_$Db, $EntryValuesTable, EntryValue>),
          EntryValue,
          PrefetchHooks Function()
        > {
  $$EntryValuesTableTableManager(_$Db db, $EntryValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntryValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntryValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntryValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<int> setIndex = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntryValuesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                entryId: entryId,
                metricId: metricId,
                setIndex: setIndex,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<int> setIndex = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntryValuesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                entryId: entryId,
                metricId: metricId,
                setIndex: setIndex,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntryValuesTable, EntryValue>(table),
                  BaseReferences<_$Db, $EntryValuesTable, EntryValue>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntryValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $EntryValuesTable,
      EntryValue,
      $$EntryValuesTableFilterComposer,
      $$EntryValuesTableOrderingComposer,
      $$EntryValuesTableAnnotationComposer,
      $$EntryValuesTableCreateCompanionBuilder,
      $$EntryValuesTableUpdateCompanionBuilder,
      (EntryValue, BaseReferences<_$Db, $EntryValuesTable, EntryValue>),
      EntryValue,
      PrefetchHooks Function()
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String?> activityId,
  Value<String?> taskId,
  Value<int> createdAt,
  Value<int?> runningSince,
  Value<int> collected,
  Value<TimeMode> mode,
  Value<double?> target,
  Value<bool> overflow,
  Value<String> draft,
  Value<String> sets,
  Value<int?> restUntil,
  Value<String?> routineId,
  Value<String> plan,
  Value<int> phase,
  Value<String> log,
  Value<String?> rewardId,
  Value<int> rowid,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String?> activityId,
  Value<String?> taskId,
  Value<int> createdAt,
  Value<int?> runningSince,
  Value<int> collected,
  Value<TimeMode> mode,
  Value<double?> target,
  Value<bool> overflow,
  Value<String> draft,
  Value<String> sets,
  Value<int?> restUntil,
  Value<String?> routineId,
  Value<String> plan,
  Value<int> phase,
  Value<String> log,
  Value<String?> rewardId,
  Value<int> rowid,
});

class $$SessionsTableFilterComposer extends Composer<_$Db, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runningSince => $composableBuilder(
    column: $table.runningSince,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get collected => $composableBuilder(
    column: $table.collected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TimeMode, TimeMode, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get overflow => $composableBuilder(
    column: $table.overflow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draft => $composableBuilder(
    column: $table.draft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restUntil => $composableBuilder(
    column: $table.restUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plan => $composableBuilder(
    column: $table.plan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get log => $composableBuilder(
    column: $table.log,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardId => $composableBuilder(
    column: $table.rewardId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionsTableOrderingComposer extends Composer<_$Db, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runningSince => $composableBuilder(
    column: $table.runningSince,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get collected => $composableBuilder(
    column: $table.collected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get overflow => $composableBuilder(
    column: $table.overflow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draft => $composableBuilder(
    column: $table.draft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restUntil => $composableBuilder(
    column: $table.restUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plan => $composableBuilder(
    column: $table.plan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get log => $composableBuilder(
    column: $table.log,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardId => $composableBuilder(
    column: $table.rewardId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer extends Composer<_$Db, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get runningSince => $composableBuilder(
    column: $table.runningSince,
    builder: (column) => column,
  );

  GeneratedColumn<int> get collected =>
      $composableBuilder(column: $table.collected, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TimeMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<double> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<bool> get overflow =>
      $composableBuilder(column: $table.overflow, builder: (column) => column);

  GeneratedColumn<String> get draft =>
      $composableBuilder(column: $table.draft, builder: (column) => column);

  GeneratedColumn<String> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);

  GeneratedColumn<int> get restUntil =>
      $composableBuilder(column: $table.restUntil, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get plan =>
      $composableBuilder(column: $table.plan, builder: (column) => column);

  GeneratedColumn<int> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<String> get log =>
      $composableBuilder(column: $table.log, builder: (column) => column);

  GeneratedColumn<String> get rewardId =>
      $composableBuilder(column: $table.rewardId, builder: (column) => column);
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, BaseReferences<_$Db, $SessionsTable, Session>),
          Session,
          PrefetchHooks Function()
        > {
  $$SessionsTableTableManager(_$Db db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> runningSince = const Value.absent(),
                Value<int> collected = const Value.absent(),
                Value<TimeMode> mode = const Value.absent(),
                Value<double?> target = const Value.absent(),
                Value<bool> overflow = const Value.absent(),
                Value<String> draft = const Value.absent(),
                Value<String> sets = const Value.absent(),
                Value<int?> restUntil = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String> plan = const Value.absent(),
                Value<int> phase = const Value.absent(),
                Value<String> log = const Value.absent(),
                Value<String?> rewardId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                taskId: taskId,
                createdAt: createdAt,
                runningSince: runningSince,
                collected: collected,
                mode: mode,
                target: target,
                overflow: overflow,
                draft: draft,
                sets: sets,
                restUntil: restUntil,
                routineId: routineId,
                plan: plan,
                phase: phase,
                log: log,
                rewardId: rewardId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> runningSince = const Value.absent(),
                Value<int> collected = const Value.absent(),
                Value<TimeMode> mode = const Value.absent(),
                Value<double?> target = const Value.absent(),
                Value<bool> overflow = const Value.absent(),
                Value<String> draft = const Value.absent(),
                Value<String> sets = const Value.absent(),
                Value<int?> restUntil = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<String> plan = const Value.absent(),
                Value<int> phase = const Value.absent(),
                Value<String> log = const Value.absent(),
                Value<String?> rewardId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                taskId: taskId,
                createdAt: createdAt,
                runningSince: runningSince,
                collected: collected,
                mode: mode,
                target: target,
                overflow: overflow,
                draft: draft,
                sets: sets,
                restUntil: restUntil,
                routineId: routineId,
                plan: plan,
                phase: phase,
                log: log,
                rewardId: rewardId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  BaseReferences<_$Db, $SessionsTable, Session>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, BaseReferences<_$Db, $SessionsTable, Session>),
      Session,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$Db, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer extends Composer<_$Db, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer extends Composer<_$Db, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$Db, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$Db db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$Db, $SettingsTable, Setting>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$Db, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> taskId,
  Value<String?> at,
  Value<Anchor?> anchor,
  Value<int> minutes,
  Value<int?> snoozed,
  Value<int?> every,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> taskId,
  Value<String?> at,
  Value<Anchor?> anchor,
  Value<int> minutes,
  Value<int?> snoozed,
  Value<int?> every,
  Value<int> rowid,
});

class $$RemindersTableFilterComposer extends Composer<_$Db, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Anchor?, Anchor, String> get anchor =>
      $composableBuilder(
        column: $table.anchor,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozed => $composableBuilder(
    column: $table.snoozed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer extends Composer<_$Db, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchor => $composableBuilder(
    column: $table.anchor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozed => $composableBuilder(
    column: $table.snoozed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$Db, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Anchor?, String> get anchor =>
      $composableBuilder(column: $table.anchor, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get snoozed =>
      $composableBuilder(column: $table.snoozed, builder: (column) => column);

  GeneratedColumn<int> get every =>
      $composableBuilder(column: $table.every, builder: (column) => column);
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$Db,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, BaseReferences<_$Db, $RemindersTable, Reminder>),
          Reminder,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$Db db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String?> at = const Value.absent(),
                Value<Anchor?> anchor = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int?> snoozed = const Value.absent(),
                Value<int?> every = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                at: at,
                anchor: anchor,
                minutes: minutes,
                snoozed: snoozed,
                every: every,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String?> at = const Value.absent(),
                Value<Anchor?> anchor = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int?> snoozed = const Value.absent(),
                Value<int?> every = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                at: at,
                anchor: anchor,
                minutes: minutes,
                snoozed: snoozed,
                every: every,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  BaseReferences<_$Db, $RemindersTable, Reminder>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, BaseReferences<_$Db, $RemindersTable, Reminder>),
      Reminder,
      PrefetchHooks Function()
    >;
typedef $$ViewsTableCreateCompanionBuilder = ViewsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<String> filter,
  Value<double> sort,
  Value<int> rowid,
});
typedef $$ViewsTableUpdateCompanionBuilder = ViewsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<String> filter,
  Value<double> sort,
  Value<int> rowid,
});

class $$ViewsTableFilterComposer extends Composer<_$Db, $ViewsTable> {
  $$ViewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filter => $composableBuilder(
    column: $table.filter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ViewsTableOrderingComposer extends Composer<_$Db, $ViewsTable> {
  $$ViewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filter => $composableBuilder(
    column: $table.filter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ViewsTableAnnotationComposer extends Composer<_$Db, $ViewsTable> {
  $$ViewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get filter =>
      $composableBuilder(column: $table.filter, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$ViewsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $ViewsTable,
          SavedView,
          $$ViewsTableFilterComposer,
          $$ViewsTableOrderingComposer,
          $$ViewsTableAnnotationComposer,
          $$ViewsTableCreateCompanionBuilder,
          $$ViewsTableUpdateCompanionBuilder,
          (SavedView, BaseReferences<_$Db, $ViewsTable, SavedView>),
          SavedView,
          PrefetchHooks Function()
        > {
  $$ViewsTableTableManager(_$Db db, $ViewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ViewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ViewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ViewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String> filter = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ViewsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                name: name,
                icon: icon,
                color: color,
                filter: filter,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String> filter = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ViewsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                name: name,
                icon: icon,
                color: color,
                filter: filter,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ViewsTable, SavedView>(table),
                  BaseReferences<_$Db, $ViewsTable, SavedView>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ViewsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $ViewsTable,
      SavedView,
      $$ViewsTableFilterComposer,
      $$ViewsTableOrderingComposer,
      $$ViewsTableAnnotationComposer,
      $$ViewsTableCreateCompanionBuilder,
      $$ViewsTableUpdateCompanionBuilder,
      (SavedView, BaseReferences<_$Db, $ViewsTable, SavedView>),
      SavedView,
      PrefetchHooks Function()
    >;
typedef $$TriggersTableCreateCompanionBuilder = TriggersCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> templateId,
  Value<String> taskId,
  Value<int> at,
  Value<Source> source,
  Value<String> device,
  Value<int> rowid,
});
typedef $$TriggersTableUpdateCompanionBuilder = TriggersCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> templateId,
  Value<String> taskId,
  Value<int> at,
  Value<Source> source,
  Value<String> device,
  Value<int> rowid,
});

class $$TriggersTableFilterComposer extends Composer<_$Db, $TriggersTable> {
  $$TriggersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Source, Source, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TriggersTableOrderingComposer extends Composer<_$Db, $TriggersTable> {
  $$TriggersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TriggersTableAnnotationComposer extends Composer<_$Db, $TriggersTable> {
  $$TriggersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Source, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);
}

class $$TriggersTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TriggersTable,
          TriggerLog,
          $$TriggersTableFilterComposer,
          $$TriggersTableOrderingComposer,
          $$TriggersTableAnnotationComposer,
          $$TriggersTableCreateCompanionBuilder,
          $$TriggersTableUpdateCompanionBuilder,
          (TriggerLog, BaseReferences<_$Db, $TriggersTable, TriggerLog>),
          TriggerLog,
          PrefetchHooks Function()
        > {
  $$TriggersTableTableManager(_$Db db, $TriggersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TriggersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TriggersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TriggersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<Source> source = const Value.absent(),
                Value<String> device = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TriggersCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                templateId: templateId,
                taskId: taskId,
                at: at,
                source: source,
                device: device,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<Source> source = const Value.absent(),
                Value<String> device = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TriggersCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                templateId: templateId,
                taskId: taskId,
                at: at,
                source: source,
                device: device,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TriggersTable, TriggerLog>(table),
                  BaseReferences<_$Db, $TriggersTable, TriggerLog>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TriggersTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TriggersTable,
      TriggerLog,
      $$TriggersTableFilterComposer,
      $$TriggersTableOrderingComposer,
      $$TriggersTableAnnotationComposer,
      $$TriggersTableCreateCompanionBuilder,
      $$TriggersTableUpdateCompanionBuilder,
      (TriggerLog, BaseReferences<_$Db, $TriggersTable, TriggerLog>),
      TriggerLog,
      PrefetchHooks Function()
    >;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String?> folderId,
  Value<AccountKind> kind,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<double> credit,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String?> folderId,
  Value<AccountKind> kind,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<double> credit,
  Value<int> rowid,
});

class $$AccountsTableFilterComposer extends Composer<_$Db, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AccountKind, AccountKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get credit => $composableBuilder(
    column: $table.credit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer extends Composer<_$Db, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get credit => $composableBuilder(
    column: $table.credit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer extends Composer<_$Db, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profiles =>
      $composableBuilder(column: $table.profiles, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AccountKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<double> get credit =>
      $composableBuilder(column: $table.credit, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$Db, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$Db db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<AccountKind> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<double> credit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                folderId: folderId,
                kind: kind,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                credit: credit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<AccountKind> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<double> credit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                folderId: folderId,
                kind: kind,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                credit: credit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  BaseReferences<_$Db, $AccountsTable, Account>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$Db, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$YieldsTableCreateCompanionBuilder = YieldsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> owner,
  Value<String> account,
  Value<double> amount,
  Value<String?> metricId,
  Value<String> unit,
  Value<double> exponent,
  Value<int> rowid,
});
typedef $$YieldsTableUpdateCompanionBuilder = YieldsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> owner,
  Value<String> account,
  Value<double> amount,
  Value<String?> metricId,
  Value<String> unit,
  Value<double> exponent,
  Value<int> rowid,
});

class $$YieldsTableFilterComposer extends Composer<_$Db, $YieldsTable> {
  $$YieldsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get exponent => $composableBuilder(
    column: $table.exponent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$YieldsTableOrderingComposer extends Composer<_$Db, $YieldsTable> {
  $$YieldsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get exponent => $composableBuilder(
    column: $table.exponent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$YieldsTableAnnotationComposer extends Composer<_$Db, $YieldsTable> {
  $$YieldsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get metricId =>
      $composableBuilder(column: $table.metricId, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get exponent =>
      $composableBuilder(column: $table.exponent, builder: (column) => column);
}

class $$YieldsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $YieldsTable,
          Yield,
          $$YieldsTableFilterComposer,
          $$YieldsTableOrderingComposer,
          $$YieldsTableAnnotationComposer,
          $$YieldsTableCreateCompanionBuilder,
          $$YieldsTableUpdateCompanionBuilder,
          (Yield, BaseReferences<_$Db, $YieldsTable, Yield>),
          Yield,
          PrefetchHooks Function()
        > {
  $$YieldsTableTableManager(_$Db db, $YieldsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$YieldsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$YieldsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$YieldsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> metricId = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> exponent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => YieldsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                owner: owner,
                account: account,
                amount: amount,
                metricId: metricId,
                unit: unit,
                exponent: exponent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> metricId = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> exponent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => YieldsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                owner: owner,
                account: account,
                amount: amount,
                metricId: metricId,
                unit: unit,
                exponent: exponent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$YieldsTable, Yield>(table),
                  BaseReferences<_$Db, $YieldsTable, Yield>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$YieldsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $YieldsTable,
      Yield,
      $$YieldsTableFilterComposer,
      $$YieldsTableOrderingComposer,
      $$YieldsTableAnnotationComposer,
      $$YieldsTableCreateCompanionBuilder,
      $$YieldsTableUpdateCompanionBuilder,
      (Yield, BaseReferences<_$Db, $YieldsTable, Yield>),
      Yield,
      PrefetchHooks Function()
    >;
typedef $$BookingsTableCreateCompanionBuilder = BookingsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> account,
  Value<double> amount,
  Value<int> at,
  Value<String> source,
  Value<String> note,
  Value<int> rowid,
});
typedef $$BookingsTableUpdateCompanionBuilder = BookingsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> account,
  Value<double> amount,
  Value<int> at,
  Value<String> source,
  Value<String> note,
  Value<int> rowid,
});

class $$BookingsTableFilterComposer extends Composer<_$Db, $BookingsTable> {
  $$BookingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookingsTableOrderingComposer extends Composer<_$Db, $BookingsTable> {
  $$BookingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookingsTableAnnotationComposer extends Composer<_$Db, $BookingsTable> {
  $$BookingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$BookingsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $BookingsTable,
          Booking,
          $$BookingsTableFilterComposer,
          $$BookingsTableOrderingComposer,
          $$BookingsTableAnnotationComposer,
          $$BookingsTableCreateCompanionBuilder,
          $$BookingsTableUpdateCompanionBuilder,
          (Booking, BaseReferences<_$Db, $BookingsTable, Booking>),
          Booking,
          PrefetchHooks Function()
        > {
  $$BookingsTableTableManager(_$Db db, $BookingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookingsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                account: account,
                amount: amount,
                at: at,
                source: source,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookingsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                account: account,
                amount: amount,
                at: at,
                source: source,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookingsTable, Booking>(table),
                  BaseReferences<_$Db, $BookingsTable, Booking>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookingsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $BookingsTable,
      Booking,
      $$BookingsTableFilterComposer,
      $$BookingsTableOrderingComposer,
      $$BookingsTableAnnotationComposer,
      $$BookingsTableCreateCompanionBuilder,
      $$BookingsTableUpdateCompanionBuilder,
      (Booking, BaseReferences<_$Db, $BookingsTable, Booking>),
      Booking,
      PrefetchHooks Function()
    >;
typedef $$RewardsTableCreateCompanionBuilder = RewardsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String?> folderId,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<double> factor,
  Value<double> surcharge,
  Value<double?> coolDays,
  Value<int?> stock,
  Value<int?> seconds,
  Value<String?> activityId,
  Value<int> rowid,
});
typedef $$RewardsTableUpdateCompanionBuilder = RewardsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String?> folderId,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<double> factor,
  Value<double> surcharge,
  Value<double?> coolDays,
  Value<int?> stock,
  Value<int?> seconds,
  Value<String?> activityId,
  Value<int> rowid,
});

class $$RewardsTableFilterComposer extends Composer<_$Db, $RewardsTable> {
  $$RewardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get surcharge => $composableBuilder(
    column: $table.surcharge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coolDays => $composableBuilder(
    column: $table.coolDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RewardsTableOrderingComposer extends Composer<_$Db, $RewardsTable> {
  $$RewardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get surcharge => $composableBuilder(
    column: $table.surcharge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coolDays => $composableBuilder(
    column: $table.coolDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RewardsTableAnnotationComposer extends Composer<_$Db, $RewardsTable> {
  $$RewardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profiles =>
      $composableBuilder(column: $table.profiles, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<double> get factor =>
      $composableBuilder(column: $table.factor, builder: (column) => column);

  GeneratedColumn<double> get surcharge =>
      $composableBuilder(column: $table.surcharge, builder: (column) => column);

  GeneratedColumn<double> get coolDays =>
      $composableBuilder(column: $table.coolDays, builder: (column) => column);

  GeneratedColumn<int> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );
}

class $$RewardsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $RewardsTable,
          Reward,
          $$RewardsTableFilterComposer,
          $$RewardsTableOrderingComposer,
          $$RewardsTableAnnotationComposer,
          $$RewardsTableCreateCompanionBuilder,
          $$RewardsTableUpdateCompanionBuilder,
          (Reward, BaseReferences<_$Db, $RewardsTable, Reward>),
          Reward,
          PrefetchHooks Function()
        > {
  $$RewardsTableTableManager(_$Db db, $RewardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RewardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RewardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RewardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<double> factor = const Value.absent(),
                Value<double> surcharge = const Value.absent(),
                Value<double?> coolDays = const Value.absent(),
                Value<int?> stock = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RewardsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                folderId: folderId,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                factor: factor,
                surcharge: surcharge,
                coolDays: coolDays,
                stock: stock,
                seconds: seconds,
                activityId: activityId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<double> factor = const Value.absent(),
                Value<double> surcharge = const Value.absent(),
                Value<double?> coolDays = const Value.absent(),
                Value<int?> stock = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RewardsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                folderId: folderId,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                factor: factor,
                surcharge: surcharge,
                coolDays: coolDays,
                stock: stock,
                seconds: seconds,
                activityId: activityId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RewardsTable, Reward>(table),
                  BaseReferences<_$Db, $RewardsTable, Reward>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RewardsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $RewardsTable,
      Reward,
      $$RewardsTableFilterComposer,
      $$RewardsTableOrderingComposer,
      $$RewardsTableAnnotationComposer,
      $$RewardsTableCreateCompanionBuilder,
      $$RewardsTableUpdateCompanionBuilder,
      (Reward, BaseReferences<_$Db, $RewardsTable, Reward>),
      Reward,
      PrefetchHooks Function()
    >;
typedef $$PricesTableCreateCompanionBuilder = PricesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> rewardId,
  Value<String> account,
  Value<double> amount,
  Value<double?> factor,
  Value<double> surcharge,
  Value<double?> coolDays,
  Value<int> rowid,
});
typedef $$PricesTableUpdateCompanionBuilder = PricesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> rewardId,
  Value<String> account,
  Value<double> amount,
  Value<double?> factor,
  Value<double> surcharge,
  Value<double?> coolDays,
  Value<int> rowid,
});

class $$PricesTableFilterComposer extends Composer<_$Db, $PricesTable> {
  $$PricesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardId => $composableBuilder(
    column: $table.rewardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get surcharge => $composableBuilder(
    column: $table.surcharge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coolDays => $composableBuilder(
    column: $table.coolDays,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PricesTableOrderingComposer extends Composer<_$Db, $PricesTable> {
  $$PricesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardId => $composableBuilder(
    column: $table.rewardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get surcharge => $composableBuilder(
    column: $table.surcharge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coolDays => $composableBuilder(
    column: $table.coolDays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PricesTableAnnotationComposer extends Composer<_$Db, $PricesTable> {
  $$PricesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get rewardId =>
      $composableBuilder(column: $table.rewardId, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get factor =>
      $composableBuilder(column: $table.factor, builder: (column) => column);

  GeneratedColumn<double> get surcharge =>
      $composableBuilder(column: $table.surcharge, builder: (column) => column);

  GeneratedColumn<double> get coolDays =>
      $composableBuilder(column: $table.coolDays, builder: (column) => column);
}

class $$PricesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $PricesTable,
          Price,
          $$PricesTableFilterComposer,
          $$PricesTableOrderingComposer,
          $$PricesTableAnnotationComposer,
          $$PricesTableCreateCompanionBuilder,
          $$PricesTableUpdateCompanionBuilder,
          (Price, BaseReferences<_$Db, $PricesTable, Price>),
          Price,
          PrefetchHooks Function()
        > {
  $$PricesTableTableManager(_$Db db, $PricesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PricesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PricesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PricesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> rewardId = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double?> factor = const Value.absent(),
                Value<double> surcharge = const Value.absent(),
                Value<double?> coolDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PricesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                rewardId: rewardId,
                account: account,
                amount: amount,
                factor: factor,
                surcharge: surcharge,
                coolDays: coolDays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> rewardId = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double?> factor = const Value.absent(),
                Value<double> surcharge = const Value.absent(),
                Value<double?> coolDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PricesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                rewardId: rewardId,
                account: account,
                amount: amount,
                factor: factor,
                surcharge: surcharge,
                coolDays: coolDays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PricesTable, Price>(table),
                  BaseReferences<_$Db, $PricesTable, Price>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PricesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $PricesTable,
      Price,
      $$PricesTableFilterComposer,
      $$PricesTableOrderingComposer,
      $$PricesTableAnnotationComposer,
      $$PricesTableCreateCompanionBuilder,
      $$PricesTableUpdateCompanionBuilder,
      (Price, BaseReferences<_$Db, $PricesTable, Price>),
      Price,
      PrefetchHooks Function()
    >;
typedef $$PurchasesTableCreateCompanionBuilder = PurchasesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> rewardId,
  Value<int> at,
  Value<int?> usedAt,
  Value<int> rowid,
});
typedef $$PurchasesTableUpdateCompanionBuilder = PurchasesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> rewardId,
  Value<int> at,
  Value<int?> usedAt,
  Value<int> rowid,
});

class $$PurchasesTableFilterComposer extends Composer<_$Db, $PurchasesTable> {
  $$PurchasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardId => $composableBuilder(
    column: $table.rewardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PurchasesTableOrderingComposer extends Composer<_$Db, $PurchasesTable> {
  $$PurchasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardId => $composableBuilder(
    column: $table.rewardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchasesTableAnnotationComposer
    extends Composer<_$Db, $PurchasesTable> {
  $$PurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get rewardId =>
      $composableBuilder(column: $table.rewardId, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);
}

class $$PurchasesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $PurchasesTable,
          Purchase,
          $$PurchasesTableFilterComposer,
          $$PurchasesTableOrderingComposer,
          $$PurchasesTableAnnotationComposer,
          $$PurchasesTableCreateCompanionBuilder,
          $$PurchasesTableUpdateCompanionBuilder,
          (Purchase, BaseReferences<_$Db, $PurchasesTable, Purchase>),
          Purchase,
          PrefetchHooks Function()
        > {
  $$PurchasesTableTableManager(_$Db db, $PurchasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> rewardId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int?> usedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                rewardId: rewardId,
                at: at,
                usedAt: usedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> rewardId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int?> usedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                rewardId: rewardId,
                at: at,
                usedAt: usedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasesTable, Purchase>(table),
                  BaseReferences<_$Db, $PurchasesTable, Purchase>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $PurchasesTable,
      Purchase,
      $$PurchasesTableFilterComposer,
      $$PurchasesTableOrderingComposer,
      $$PurchasesTableAnnotationComposer,
      $$PurchasesTableCreateCompanionBuilder,
      $$PurchasesTableUpdateCompanionBuilder,
      (Purchase, BaseReferences<_$Db, $PurchasesTable, Purchase>),
      Purchase,
      PrefetchHooks Function()
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String> name,
  Value<String> activityId,
  Value<String> activities,
  Value<String?> folderId,
  Value<String?> tagId,
  Value<GoalCount> counts,
  Value<String> metricId,
  Value<double> value,
  Value<double?> most,
  Value<Period> period,
  Value<double> xp,
  Value<String?> rewardFrom,
  Value<int> rowid,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profile,
  Value<String> name,
  Value<String> activityId,
  Value<String> activities,
  Value<String?> folderId,
  Value<String?> tagId,
  Value<GoalCount> counts,
  Value<String> metricId,
  Value<double> value,
  Value<double?> most,
  Value<Period> period,
  Value<double> xp,
  Value<String?> rewardFrom,
  Value<int> rowid,
});

class $$GoalsTableFilterComposer extends Composer<_$Db, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activities => $composableBuilder(
    column: $table.activities,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GoalCount, GoalCount, String> get counts =>
      $composableBuilder(
        column: $table.counts,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get most => $composableBuilder(
    column: $table.most,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Period, Period, String> get period =>
      $composableBuilder(
        column: $table.period,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardFrom => $composableBuilder(
    column: $table.rewardFrom,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalsTableOrderingComposer extends Composer<_$Db, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activities => $composableBuilder(
    column: $table.activities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counts => $composableBuilder(
    column: $table.counts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get most => $composableBuilder(
    column: $table.most,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardFrom => $composableBuilder(
    column: $table.rewardFrom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer extends Composer<_$Db, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activities => $composableBuilder(
    column: $table.activities,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalCount, String> get counts =>
      $composableBuilder(column: $table.counts, builder: (column) => column);

  GeneratedColumn<String> get metricId =>
      $composableBuilder(column: $table.metricId, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<double> get most =>
      $composableBuilder(column: $table.most, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Period, String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<double> get xp =>
      $composableBuilder(column: $table.xp, builder: (column) => column);

  GeneratedColumn<String> get rewardFrom => $composableBuilder(
    column: $table.rewardFrom,
    builder: (column) => column,
  );
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, BaseReferences<_$Db, $GoalsTable, Goal>),
          Goal,
          PrefetchHooks Function()
        > {
  $$GoalsTableTableManager(_$Db db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> activities = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                Value<GoalCount> counts = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<double?> most = const Value.absent(),
                Value<Period> period = const Value.absent(),
                Value<double> xp = const Value.absent(),
                Value<String?> rewardFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                name: name,
                activityId: activityId,
                activities: activities,
                folderId: folderId,
                tagId: tagId,
                counts: counts,
                metricId: metricId,
                value: value,
                most: most,
                period: period,
                xp: xp,
                rewardFrom: rewardFrom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> activities = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                Value<GoalCount> counts = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<double?> most = const Value.absent(),
                Value<Period> period = const Value.absent(),
                Value<double> xp = const Value.absent(),
                Value<String?> rewardFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profile: profile,
                name: name,
                activityId: activityId,
                activities: activities,
                folderId: folderId,
                tagId: tagId,
                counts: counts,
                metricId: metricId,
                value: value,
                most: most,
                period: period,
                xp: xp,
                rewardFrom: rewardFrom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, Goal>(table),
                  BaseReferences<_$Db, $GoalsTable, Goal>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, BaseReferences<_$Db, $GoalsTable, Goal>),
      Goal,
      PrefetchHooks Function()
    >;
typedef $$BreaksTableCreateCompanionBuilder = BreaksCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String> name,
  Value<String> firstDay,
  Value<String> lastDay,
  Value<int> rowid,
});
typedef $$BreaksTableUpdateCompanionBuilder = BreaksCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String> name,
  Value<String> firstDay,
  Value<String> lastDay,
  Value<int> rowid,
});

class $$BreaksTableFilterComposer extends Composer<_$Db, $BreaksTable> {
  $$BreaksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstDay => $composableBuilder(
    column: $table.firstDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastDay => $composableBuilder(
    column: $table.lastDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BreaksTableOrderingComposer extends Composer<_$Db, $BreaksTable> {
  $$BreaksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstDay => $composableBuilder(
    column: $table.firstDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastDay => $composableBuilder(
    column: $table.lastDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BreaksTableAnnotationComposer extends Composer<_$Db, $BreaksTable> {
  $$BreaksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profiles =>
      $composableBuilder(column: $table.profiles, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get firstDay =>
      $composableBuilder(column: $table.firstDay, builder: (column) => column);

  GeneratedColumn<String> get lastDay =>
      $composableBuilder(column: $table.lastDay, builder: (column) => column);
}

class $$BreaksTableTableManager
    extends
        RootTableManager<
          _$Db,
          $BreaksTable,
          Break,
          $$BreaksTableFilterComposer,
          $$BreaksTableOrderingComposer,
          $$BreaksTableAnnotationComposer,
          $$BreaksTableCreateCompanionBuilder,
          $$BreaksTableUpdateCompanionBuilder,
          (Break, BaseReferences<_$Db, $BreaksTable, Break>),
          Break,
          PrefetchHooks Function()
        > {
  $$BreaksTableTableManager(_$Db db, $BreaksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BreaksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BreaksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BreaksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> firstDay = const Value.absent(),
                Value<String> lastDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BreaksCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                name: name,
                firstDay: firstDay,
                lastDay: lastDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> firstDay = const Value.absent(),
                Value<String> lastDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BreaksCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                name: name,
                firstDay: firstDay,
                lastDay: lastDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BreaksTable, Break>(table),
                  BaseReferences<_$Db, $BreaksTable, Break>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BreaksTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $BreaksTable,
      Break,
      $$BreaksTableFilterComposer,
      $$BreaksTableOrderingComposer,
      $$BreaksTableAnnotationComposer,
      $$BreaksTableCreateCompanionBuilder,
      $$BreaksTableUpdateCompanionBuilder,
      (Break, BaseReferences<_$Db, $BreaksTable, Break>),
      Break,
      PrefetchHooks Function()
    >;
typedef $$TaskParentsTableCreateCompanionBuilder =
    TaskParentsCompanion Function({
      required String id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> taskId,
      Value<String> parentId,
      Value<int> rowid,
    });
typedef $$TaskParentsTableUpdateCompanionBuilder =
    TaskParentsCompanion Function({
      Value<String> id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> taskId,
      Value<String> parentId,
      Value<int> rowid,
    });

class $$TaskParentsTableFilterComposer
    extends Composer<_$Db, $TaskParentsTable> {
  $$TaskParentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaskParentsTableOrderingComposer
    extends Composer<_$Db, $TaskParentsTable> {
  $$TaskParentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskParentsTableAnnotationComposer
    extends Composer<_$Db, $TaskParentsTable> {
  $$TaskParentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);
}

class $$TaskParentsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TaskParentsTable,
          TaskParent,
          $$TaskParentsTableFilterComposer,
          $$TaskParentsTableOrderingComposer,
          $$TaskParentsTableAnnotationComposer,
          $$TaskParentsTableCreateCompanionBuilder,
          $$TaskParentsTableUpdateCompanionBuilder,
          (TaskParent, BaseReferences<_$Db, $TaskParentsTable, TaskParent>),
          TaskParent,
          PrefetchHooks Function()
        > {
  $$TaskParentsTableTableManager(_$Db db, $TaskParentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskParentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskParentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskParentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> parentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskParentsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                parentId: parentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> parentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskParentsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                taskId: taskId,
                parentId: parentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskParentsTable, TaskParent>(table),
                  BaseReferences<_$Db, $TaskParentsTable, TaskParent>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaskParentsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TaskParentsTable,
      TaskParent,
      $$TaskParentsTableFilterComposer,
      $$TaskParentsTableOrderingComposer,
      $$TaskParentsTableAnnotationComposer,
      $$TaskParentsTableCreateCompanionBuilder,
      $$TaskParentsTableUpdateCompanionBuilder,
      (TaskParent, BaseReferences<_$Db, $TaskParentsTable, TaskParent>),
      TaskParent,
      PrefetchHooks Function()
    >;
typedef $$CodesTableCreateCompanionBuilder = CodesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> target,
  Value<int> rowid,
});
typedef $$CodesTableUpdateCompanionBuilder = CodesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> target,
  Value<int> rowid,
});

class $$CodesTableFilterComposer extends Composer<_$Db, $CodesTable> {
  $$CodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CodesTableOrderingComposer extends Composer<_$Db, $CodesTable> {
  $$CodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CodesTableAnnotationComposer extends Composer<_$Db, $CodesTable> {
  $$CodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);
}

class $$CodesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $CodesTable,
          Code,
          $$CodesTableFilterComposer,
          $$CodesTableOrderingComposer,
          $$CodesTableAnnotationComposer,
          $$CodesTableCreateCompanionBuilder,
          $$CodesTableUpdateCompanionBuilder,
          (Code, BaseReferences<_$Db, $CodesTable, Code>),
          Code,
          PrefetchHooks Function()
        > {
  $$CodesTableTableManager(_$Db db, $CodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CodesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                target: target,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CodesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                target: target,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CodesTable, Code>(table),
                  BaseReferences<_$Db, $CodesTable, Code>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CodesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $CodesTable,
      Code,
      $$CodesTableFilterComposer,
      $$CodesTableOrderingComposer,
      $$CodesTableAnnotationComposer,
      $$CodesTableCreateCompanionBuilder,
      $$CodesTableUpdateCompanionBuilder,
      (Code, BaseReferences<_$Db, $CodesTable, Code>),
      Code,
      PrefetchHooks Function()
    >;
typedef $$PromptsTableCreateCompanionBuilder = PromptsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> activityId,
  Value<String> metricId,
  Value<String> times,
  Value<String> weekdays,
  Value<int> rowid,
});
typedef $$PromptsTableUpdateCompanionBuilder = PromptsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> activityId,
  Value<String> metricId,
  Value<String> times,
  Value<String> weekdays,
  Value<int> rowid,
});

class $$PromptsTableFilterComposer extends Composer<_$Db, $PromptsTable> {
  $$PromptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PromptsTableOrderingComposer extends Composer<_$Db, $PromptsTable> {
  $$PromptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PromptsTableAnnotationComposer extends Composer<_$Db, $PromptsTable> {
  $$PromptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metricId =>
      $composableBuilder(column: $table.metricId, builder: (column) => column);

  GeneratedColumn<String> get times =>
      $composableBuilder(column: $table.times, builder: (column) => column);

  GeneratedColumn<String> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);
}

class $$PromptsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $PromptsTable,
          Prompt,
          $$PromptsTableFilterComposer,
          $$PromptsTableOrderingComposer,
          $$PromptsTableAnnotationComposer,
          $$PromptsTableCreateCompanionBuilder,
          $$PromptsTableUpdateCompanionBuilder,
          (Prompt, BaseReferences<_$Db, $PromptsTable, Prompt>),
          Prompt,
          PrefetchHooks Function()
        > {
  $$PromptsTableTableManager(_$Db db, $PromptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PromptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PromptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PromptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<String> times = const Value.absent(),
                Value<String> weekdays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromptsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                metricId: metricId,
                times: times,
                weekdays: weekdays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<String> times = const Value.absent(),
                Value<String> weekdays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromptsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                metricId: metricId,
                times: times,
                weekdays: weekdays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PromptsTable, Prompt>(table),
                  BaseReferences<_$Db, $PromptsTable, Prompt>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PromptsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $PromptsTable,
      Prompt,
      $$PromptsTableFilterComposer,
      $$PromptsTableOrderingComposer,
      $$PromptsTableAnnotationComposer,
      $$PromptsTableCreateCompanionBuilder,
      $$PromptsTableUpdateCompanionBuilder,
      (Prompt, BaseReferences<_$Db, $PromptsTable, Prompt>),
      Prompt,
      PrefetchHooks Function()
    >;
typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<int> rounds,
  Value<int> lead,
  Value<int?> roundRest,
  Value<int> rowid,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<int> rounds,
  Value<int> lead,
  Value<int?> roundRest,
  Value<int> rowid,
});

class $$RoutinesTableFilterComposer extends Composer<_$Db, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundRest => $composableBuilder(
    column: $table.roundRest,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutinesTableOrderingComposer extends Composer<_$Db, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lead => $composableBuilder(
    column: $table.lead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundRest => $composableBuilder(
    column: $table.roundRest,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutinesTableAnnotationComposer extends Composer<_$Db, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profiles =>
      $composableBuilder(column: $table.profiles, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<int> get rounds =>
      $composableBuilder(column: $table.rounds, builder: (column) => column);

  GeneratedColumn<int> get lead =>
      $composableBuilder(column: $table.lead, builder: (column) => column);

  GeneratedColumn<int> get roundRest =>
      $composableBuilder(column: $table.roundRest, builder: (column) => column);
}

class $$RoutinesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $RoutinesTable,
          Routine,
          $$RoutinesTableFilterComposer,
          $$RoutinesTableOrderingComposer,
          $$RoutinesTableAnnotationComposer,
          $$RoutinesTableCreateCompanionBuilder,
          $$RoutinesTableUpdateCompanionBuilder,
          (Routine, BaseReferences<_$Db, $RoutinesTable, Routine>),
          Routine,
          PrefetchHooks Function()
        > {
  $$RoutinesTableTableManager(_$Db db, $RoutinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rounds = const Value.absent(),
                Value<int> lead = const Value.absent(),
                Value<int?> roundRest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                rounds: rounds,
                lead: lead,
                roundRest: roundRest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rounds = const Value.absent(),
                Value<int> lead = const Value.absent(),
                Value<int?> roundRest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                rounds: rounds,
                lead: lead,
                roundRest: roundRest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTable, Routine>(table),
                  BaseReferences<_$Db, $RoutinesTable, Routine>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $RoutinesTable,
      Routine,
      $$RoutinesTableFilterComposer,
      $$RoutinesTableOrderingComposer,
      $$RoutinesTableAnnotationComposer,
      $$RoutinesTableCreateCompanionBuilder,
      $$RoutinesTableUpdateCompanionBuilder,
      (Routine, BaseReferences<_$Db, $RoutinesTable, Routine>),
      Routine,
      PrefetchHooks Function()
    >;
typedef $$RoutineStepsTableCreateCompanionBuilder =
    RoutineStepsCompanion Function({
      required String id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> routineId,
      Value<String?> activityId,
      Value<double> sort,
      Value<int> sets,
      Value<int?> seconds,
      Value<int> rest,
      Value<int> rowid,
    });
typedef $$RoutineStepsTableUpdateCompanionBuilder =
    RoutineStepsCompanion Function({
      Value<String> id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> routineId,
      Value<String?> activityId,
      Value<double> sort,
      Value<int> sets,
      Value<int?> seconds,
      Value<int> rest,
      Value<int> rowid,
    });

class $$RoutineStepsTableFilterComposer
    extends Composer<_$Db, $RoutineStepsTable> {
  $$RoutineStepsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutineStepsTableOrderingComposer
    extends Composer<_$Db, $RoutineStepsTable> {
  $$RoutineStepsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutineStepsTableAnnotationComposer
    extends Composer<_$Db, $RoutineStepsTable> {
  $$RoutineStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<int> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get rest =>
      $composableBuilder(column: $table.rest, builder: (column) => column);
}

class $$RoutineStepsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $RoutineStepsTable,
          RoutineStep,
          $$RoutineStepsTableFilterComposer,
          $$RoutineStepsTableOrderingComposer,
          $$RoutineStepsTableAnnotationComposer,
          $$RoutineStepsTableCreateCompanionBuilder,
          $$RoutineStepsTableUpdateCompanionBuilder,
          (RoutineStep, BaseReferences<_$Db, $RoutineStepsTable, RoutineStep>),
          RoutineStep,
          PrefetchHooks Function()
        > {
  $$RoutineStepsTableTableManager(_$Db db, $RoutineStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> sets = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int> rest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineStepsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                routineId: routineId,
                activityId: activityId,
                sort: sort,
                sets: sets,
                seconds: seconds,
                rest: rest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> sets = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int> rest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineStepsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                routineId: routineId,
                activityId: activityId,
                sort: sort,
                sets: sets,
                seconds: seconds,
                rest: rest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineStepsTable, RoutineStep>(table),
                  BaseReferences<_$Db, $RoutineStepsTable, RoutineStep>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $RoutineStepsTable,
      RoutineStep,
      $$RoutineStepsTableFilterComposer,
      $$RoutineStepsTableOrderingComposer,
      $$RoutineStepsTableAnnotationComposer,
      $$RoutineStepsTableCreateCompanionBuilder,
      $$RoutineStepsTableUpdateCompanionBuilder,
      (RoutineStep, BaseReferences<_$Db, $RoutineStepsTable, RoutineStep>),
      RoutineStep,
      PrefetchHooks Function()
    >;
typedef $$PlacesTableCreateCompanionBuilder = PlacesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<double> latitude,
  Value<double> longitude,
  Value<double> radius,
  Value<int> rowid,
});
typedef $$PlacesTableUpdateCompanionBuilder = PlacesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<double> latitude,
  Value<double> longitude,
  Value<double> radius,
  Value<int> rowid,
});

class $$PlacesTableFilterComposer extends Composer<_$Db, $PlacesTable> {
  $$PlacesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get radius => $composableBuilder(
    column: $table.radius,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlacesTableOrderingComposer extends Composer<_$Db, $PlacesTable> {
  $$PlacesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get radius => $composableBuilder(
    column: $table.radius,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableAnnotationComposer extends Composer<_$Db, $PlacesTable> {
  $$PlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get radius =>
      $composableBuilder(column: $table.radius, builder: (column) => column);
}

class $$PlacesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $PlacesTable,
          Place,
          $$PlacesTableFilterComposer,
          $$PlacesTableOrderingComposer,
          $$PlacesTableAnnotationComposer,
          $$PlacesTableCreateCompanionBuilder,
          $$PlacesTableUpdateCompanionBuilder,
          (Place, BaseReferences<_$Db, $PlacesTable, Place>),
          Place,
          PrefetchHooks Function()
        > {
  $$PlacesTableTableManager(_$Db db, $PlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> radius = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                latitude: latitude,
                longitude: longitude,
                radius: radius,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> radius = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                latitude: latitude,
                longitude: longitude,
                radius: radius,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlacesTable, Place>(table),
                  BaseReferences<_$Db, $PlacesTable, Place>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $PlacesTable,
      Place,
      $$PlacesTableFilterComposer,
      $$PlacesTableOrderingComposer,
      $$PlacesTableAnnotationComposer,
      $$PlacesTableCreateCompanionBuilder,
      $$PlacesTableUpdateCompanionBuilder,
      (Place, BaseReferences<_$Db, $PlacesTable, Place>),
      Place,
      PrefetchHooks Function()
    >;
typedef $$PlaceTriggersTableCreateCompanionBuilder =
    PlaceTriggersCompanion Function({
      required String id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> templateId,
      Value<String> placeId,
      Value<Crossing> event,
      Value<int> minutes,
      Value<bool> passOn,
      Value<int> rowid,
    });
typedef $$PlaceTriggersTableUpdateCompanionBuilder =
    PlaceTriggersCompanion Function({
      Value<String> id,
      Value<bool> deleted,
      Value<String> meta,
      Value<String> templateId,
      Value<String> placeId,
      Value<Crossing> event,
      Value<int> minutes,
      Value<bool> passOn,
      Value<int> rowid,
    });

class $$PlaceTriggersTableFilterComposer
    extends Composer<_$Db, $PlaceTriggersTable> {
  $$PlaceTriggersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Crossing, Crossing, String> get event =>
      $composableBuilder(
        column: $table.event,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get passOn => $composableBuilder(
    column: $table.passOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaceTriggersTableOrderingComposer
    extends Composer<_$Db, $PlaceTriggersTable> {
  $$PlaceTriggersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get passOn => $composableBuilder(
    column: $table.passOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaceTriggersTableAnnotationComposer
    extends Composer<_$Db, $PlaceTriggersTable> {
  $$PlaceTriggersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Crossing, String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<bool> get passOn =>
      $composableBuilder(column: $table.passOn, builder: (column) => column);
}

class $$PlaceTriggersTableTableManager
    extends
        RootTableManager<
          _$Db,
          $PlaceTriggersTable,
          PlaceTrigger,
          $$PlaceTriggersTableFilterComposer,
          $$PlaceTriggersTableOrderingComposer,
          $$PlaceTriggersTableAnnotationComposer,
          $$PlaceTriggersTableCreateCompanionBuilder,
          $$PlaceTriggersTableUpdateCompanionBuilder,
          (
            PlaceTrigger,
            BaseReferences<_$Db, $PlaceTriggersTable, PlaceTrigger>,
          ),
          PlaceTrigger,
          PrefetchHooks Function()
        > {
  $$PlaceTriggersTableTableManager(_$Db db, $PlaceTriggersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaceTriggersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaceTriggersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaceTriggersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> placeId = const Value.absent(),
                Value<Crossing> event = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<bool> passOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaceTriggersCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                templateId: templateId,
                placeId: placeId,
                event: event,
                minutes: minutes,
                passOn: passOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> placeId = const Value.absent(),
                Value<Crossing> event = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<bool> passOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaceTriggersCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                templateId: templateId,
                placeId: placeId,
                event: event,
                minutes: minutes,
                passOn: passOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaceTriggersTable, PlaceTrigger>(table),
                  BaseReferences<_$Db, $PlaceTriggersTable, PlaceTrigger>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaceTriggersTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $PlaceTriggersTable,
      PlaceTrigger,
      $$PlaceTriggersTableFilterComposer,
      $$PlaceTriggersTableOrderingComposer,
      $$PlaceTriggersTableAnnotationComposer,
      $$PlaceTriggersTableCreateCompanionBuilder,
      $$PlaceTriggersTableUpdateCompanionBuilder,
      (PlaceTrigger, BaseReferences<_$Db, $PlaceTriggersTable, PlaceTrigger>),
      PlaceTrigger,
      PrefetchHooks Function()
    >;
typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<double> sort,
  Value<int> rowid,
});

class $$ProfilesTableFilterComposer extends Composer<_$Db, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer extends Composer<_$Db, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer extends Composer<_$Db, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$Db,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, BaseReferences<_$Db, $ProfilesTable, Profile>),
          Profile,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$Db db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                icon: icon,
                color: color,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  BaseReferences<_$Db, $ProfilesTable, Profile>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, BaseReferences<_$Db, $ProfilesTable, Profile>),
      Profile,
      PrefetchHooks Function()
    >;
typedef $$LinksTableCreateCompanionBuilder = LinksCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> activityId,
  Value<String> metricId,
  Value<int> rowid,
});
typedef $$LinksTableUpdateCompanionBuilder = LinksCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> activityId,
  Value<String> metricId,
  Value<int> rowid,
});

class $$LinksTableFilterComposer extends Composer<_$Db, $LinksTable> {
  $$LinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LinksTableOrderingComposer extends Composer<_$Db, $LinksTable> {
  $$LinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricId => $composableBuilder(
    column: $table.metricId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LinksTableAnnotationComposer extends Composer<_$Db, $LinksTable> {
  $$LinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metricId =>
      $composableBuilder(column: $table.metricId, builder: (column) => column);
}

class $$LinksTableTableManager
    extends
        RootTableManager<
          _$Db,
          $LinksTable,
          Link,
          $$LinksTableFilterComposer,
          $$LinksTableOrderingComposer,
          $$LinksTableAnnotationComposer,
          $$LinksTableCreateCompanionBuilder,
          $$LinksTableUpdateCompanionBuilder,
          (Link, BaseReferences<_$Db, $LinksTable, Link>),
          Link,
          PrefetchHooks Function()
        > {
  $$LinksTableTableManager(_$Db db, $LinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinksCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                metricId: metricId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> metricId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinksCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                activityId: activityId,
                metricId: metricId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LinksTable, Link>(table),
                  BaseReferences<_$Db, $LinksTable, Link>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LinksTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $LinksTable,
      Link,
      $$LinksTableFilterComposer,
      $$LinksTableOrderingComposer,
      $$LinksTableAnnotationComposer,
      $$LinksTableCreateCompanionBuilder,
      $$LinksTableUpdateCompanionBuilder,
      (Link, BaseReferences<_$Db, $LinksTable, Link>),
      Link,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<int> color,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<int> color,
  Value<int> rowid,
});

class $$TagsTableFilterComposer extends Composer<_$Db, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagsTableOrderingComposer extends Composer<_$Db, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer extends Composer<_$Db, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, BaseReferences<_$Db, $TagsTable, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $$TagsTableTableManager(_$Db db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                color: color,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                color: color,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  BaseReferences<_$Db, $TagsTable, Tag>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, BaseReferences<_$Db, $TagsTable, Tag>),
      Tag,
      PrefetchHooks Function()
    >;
typedef $$TaggingsTableCreateCompanionBuilder = TaggingsCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> owner,
  Value<String> tagId,
  Value<int> rowid,
});
typedef $$TaggingsTableUpdateCompanionBuilder = TaggingsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> owner,
  Value<String> tagId,
  Value<int> rowid,
});

class $$TaggingsTableFilterComposer extends Composer<_$Db, $TaggingsTable> {
  $$TaggingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaggingsTableOrderingComposer extends Composer<_$Db, $TaggingsTable> {
  $$TaggingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaggingsTableAnnotationComposer extends Composer<_$Db, $TaggingsTable> {
  $$TaggingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);
}

class $$TaggingsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TaggingsTable,
          Tagging,
          $$TaggingsTableFilterComposer,
          $$TaggingsTableOrderingComposer,
          $$TaggingsTableAnnotationComposer,
          $$TaggingsTableCreateCompanionBuilder,
          $$TaggingsTableUpdateCompanionBuilder,
          (Tagging, BaseReferences<_$Db, $TaggingsTable, Tagging>),
          Tagging,
          PrefetchHooks Function()
        > {
  $$TaggingsTableTableManager(_$Db db, $TaggingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaggingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaggingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaggingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaggingsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                owner: owner,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaggingsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                owner: owner,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaggingsTable, Tagging>(table),
                  BaseReferences<_$Db, $TaggingsTable, Tagging>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaggingsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TaggingsTable,
      Tagging,
      $$TaggingsTableFilterComposer,
      $$TaggingsTableOrderingComposer,
      $$TaggingsTableAnnotationComposer,
      $$TaggingsTableCreateCompanionBuilder,
      $$TaggingsTableUpdateCompanionBuilder,
      (Tagging, BaseReferences<_$Db, $TaggingsTable, Tagging>),
      Tagging,
      PrefetchHooks Function()
    >;
typedef $$FoldersTableCreateCompanionBuilder = FoldersCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<FolderKind> kind,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<bool> collapsed,
  Value<double> sort,
  Value<int> rowid,
});
typedef $$FoldersTableUpdateCompanionBuilder = FoldersCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> profiles,
  Value<FolderKind> kind,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<bool> collapsed,
  Value<double> sort,
  Value<int> rowid,
});

class $$FoldersTableFilterComposer extends Composer<_$Db, $FoldersTable> {
  $$FoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FolderKind, FolderKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get collapsed => $composableBuilder(
    column: $table.collapsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoldersTableOrderingComposer extends Composer<_$Db, $FoldersTable> {
  $$FoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profiles => $composableBuilder(
    column: $table.profiles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get collapsed => $composableBuilder(
    column: $table.collapsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoldersTableAnnotationComposer extends Composer<_$Db, $FoldersTable> {
  $$FoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<String> get profiles =>
      $composableBuilder(column: $table.profiles, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FolderKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get collapsed =>
      $composableBuilder(column: $table.collapsed, builder: (column) => column);

  GeneratedColumn<double> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$FoldersTableTableManager
    extends
        RootTableManager<
          _$Db,
          $FoldersTable,
          ItemFolder,
          $$FoldersTableFilterComposer,
          $$FoldersTableOrderingComposer,
          $$FoldersTableAnnotationComposer,
          $$FoldersTableCreateCompanionBuilder,
          $$FoldersTableUpdateCompanionBuilder,
          (ItemFolder, BaseReferences<_$Db, $FoldersTable, ItemFolder>),
          ItemFolder,
          PrefetchHooks Function()
        > {
  $$FoldersTableTableManager(_$Db db, $FoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<FolderKind> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> collapsed = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                kind: kind,
                name: name,
                icon: icon,
                color: color,
                collapsed: collapsed,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> profiles = const Value.absent(),
                Value<FolderKind> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> collapsed = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                profiles: profiles,
                kind: kind,
                name: name,
                icon: icon,
                color: color,
                collapsed: collapsed,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoldersTable, ItemFolder>(table),
                  BaseReferences<_$Db, $FoldersTable, ItemFolder>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $FoldersTable,
      ItemFolder,
      $$FoldersTableFilterComposer,
      $$FoldersTableOrderingComposer,
      $$FoldersTableAnnotationComposer,
      $$FoldersTableCreateCompanionBuilder,
      $$FoldersTableUpdateCompanionBuilder,
      (ItemFolder, BaseReferences<_$Db, $FoldersTable, ItemFolder>),
      ItemFolder,
      PrefetchHooks Function()
    >;
typedef $$LocalsTableCreateCompanionBuilder = LocalsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$LocalsTableUpdateCompanionBuilder = LocalsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$LocalsTableFilterComposer extends Composer<_$Db, $LocalsTable> {
  $$LocalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalsTableOrderingComposer extends Composer<_$Db, $LocalsTable> {
  $$LocalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalsTableAnnotationComposer extends Composer<_$Db, $LocalsTable> {
  $$LocalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$LocalsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $LocalsTable,
          Local,
          $$LocalsTableFilterComposer,
          $$LocalsTableOrderingComposer,
          $$LocalsTableAnnotationComposer,
          $$LocalsTableCreateCompanionBuilder,
          $$LocalsTableUpdateCompanionBuilder,
          (Local, BaseReferences<_$Db, $LocalsTable, Local>),
          Local,
          PrefetchHooks Function()
        > {
  $$LocalsTableTableManager(_$Db db, $LocalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => LocalsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalsTable, Local>(table),
                  BaseReferences<_$Db, $LocalsTable, Local>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $LocalsTable,
      Local,
      $$LocalsTableFilterComposer,
      $$LocalsTableOrderingComposer,
      $$LocalsTableAnnotationComposer,
      $$LocalsTableCreateCompanionBuilder,
      $$LocalsTableUpdateCompanionBuilder,
      (Local, BaseReferences<_$Db, $LocalsTable, Local>),
      Local,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String line,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> line,
});

class $$OutboxTableFilterComposer extends Composer<_$Db, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer extends Composer<_$Db, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer extends Composer<_$Db, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$Db,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxData, BaseReferences<_$Db, $OutboxTable, OutboxData>),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$Db db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            Value<String> line = const Value.absent(),
          }) => OutboxCompanion(seq: seq, line: line),
          createCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            required String line,
          }) => OutboxCompanion.insert(seq: seq, line: line),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxData>(table),
                  BaseReferences<_$Db, $OutboxTable, OutboxData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$Db, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;
typedef $$ImportedTableCreateCompanionBuilder = ImportedCompanion Function({
  required String device,
  required String file,
  Value<int> rowid,
});
typedef $$ImportedTableUpdateCompanionBuilder = ImportedCompanion Function({
  Value<String> device,
  Value<String> file,
  Value<int> rowid,
});

class $$ImportedTableFilterComposer extends Composer<_$Db, $ImportedTable> {
  $$ImportedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportedTableOrderingComposer extends Composer<_$Db, $ImportedTable> {
  $$ImportedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportedTableAnnotationComposer extends Composer<_$Db, $ImportedTable> {
  $$ImportedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);
}

class $$ImportedTableTableManager
    extends
        RootTableManager<
          _$Db,
          $ImportedTable,
          ImportedData,
          $$ImportedTableFilterComposer,
          $$ImportedTableOrderingComposer,
          $$ImportedTableAnnotationComposer,
          $$ImportedTableCreateCompanionBuilder,
          $$ImportedTableUpdateCompanionBuilder,
          (ImportedData, BaseReferences<_$Db, $ImportedTable, ImportedData>),
          ImportedData,
          PrefetchHooks Function()
        > {
  $$ImportedTableTableManager(_$Db db, $ImportedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> device = const Value.absent(),
            Value<String> file = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ImportedCompanion(device: device, file: file, rowid: rowid),
          createCompanionCallback:
              ({
                required String device,
                required String file,
                Value<int> rowid = const Value.absent(),
              }) => ImportedCompanion.insert(
                device: device,
                file: file,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportedTable, ImportedData>(table),
                  BaseReferences<_$Db, $ImportedTable, ImportedData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportedTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $ImportedTable,
      ImportedData,
      $$ImportedTableFilterComposer,
      $$ImportedTableOrderingComposer,
      $$ImportedTableAnnotationComposer,
      $$ImportedTableCreateCompanionBuilder,
      $$ImportedTableUpdateCompanionBuilder,
      (ImportedData, BaseReferences<_$Db, $ImportedTable, ImportedData>),
      ImportedData,
      PrefetchHooks Function()
    >;
typedef $$VersionsTableCreateCompanionBuilder = VersionsCompanion Function({
  required String kind,
  required String item,
  required String field,
  required String stamp,
  required String value,
});
typedef $$VersionsTableUpdateCompanionBuilder = VersionsCompanion Function({
  Value<String> kind,
  Value<String> item,
  Value<String> field,
  Value<String> stamp,
  Value<String> value,
});

class $$VersionsTableFilterComposer extends Composer<_$Db, $VersionsTable> {
  $$VersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VersionsTableOrderingComposer extends Composer<_$Db, $VersionsTable> {
  $$VersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stamp => $composableBuilder(
    column: $table.stamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VersionsTableAnnotationComposer extends Composer<_$Db, $VersionsTable> {
  $$VersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<String> get stamp =>
      $composableBuilder(column: $table.stamp, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$VersionsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $VersionsTable,
          Version,
          $$VersionsTableFilterComposer,
          $$VersionsTableOrderingComposer,
          $$VersionsTableAnnotationComposer,
          $$VersionsTableCreateCompanionBuilder,
          $$VersionsTableUpdateCompanionBuilder,
          (Version, BaseReferences<_$Db, $VersionsTable, Version>),
          Version,
          PrefetchHooks Function()
        > {
  $$VersionsTableTableManager(_$Db db, $VersionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<String> field = const Value.absent(),
                Value<String> stamp = const Value.absent(),
                Value<String> value = const Value.absent(),
              }) => VersionsCompanion(
                kind: kind,
                item: item,
                field: field,
                stamp: stamp,
                value: value,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String item,
                required String field,
                required String stamp,
                required String value,
              }) => VersionsCompanion.insert(
                kind: kind,
                item: item,
                field: field,
                stamp: stamp,
                value: value,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VersionsTable, Version>(table),
                  BaseReferences<_$Db, $VersionsTable, Version>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $VersionsTable,
      Version,
      $$VersionsTableFilterComposer,
      $$VersionsTableOrderingComposer,
      $$VersionsTableAnnotationComposer,
      $$VersionsTableCreateCompanionBuilder,
      $$VersionsTableUpdateCompanionBuilder,
      (Version, BaseReferences<_$Db, $VersionsTable, Version>),
      Version,
      PrefetchHooks Function()
    >;
typedef $$LogsTableCreateCompanionBuilder = LogsCompanion Function({
  Value<int> seq,
  required int at,
  required String message,
});
typedef $$LogsTableUpdateCompanionBuilder = LogsCompanion Function({
  Value<int> seq,
  Value<int> at,
  Value<String> message,
});

class $$LogsTableFilterComposer extends Composer<_$Db, $LogsTable> {
  $$LogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LogsTableOrderingComposer extends Composer<_$Db, $LogsTable> {
  $$LogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LogsTableAnnotationComposer extends Composer<_$Db, $LogsTable> {
  $$LogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$LogsTableTableManager
    extends
        RootTableManager<
          _$Db,
          $LogsTable,
          Log,
          $$LogsTableFilterComposer,
          $$LogsTableOrderingComposer,
          $$LogsTableAnnotationComposer,
          $$LogsTableCreateCompanionBuilder,
          $$LogsTableUpdateCompanionBuilder,
          (Log, BaseReferences<_$Db, $LogsTable, Log>),
          Log,
          PrefetchHooks Function()
        > {
  $$LogsTableTableManager(_$Db db, $LogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            Value<int> at = const Value.absent(),
            Value<String> message = const Value.absent(),
          }) => LogsCompanion(seq: seq, at: at, message: message),
          createCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            required int at,
            required String message,
          }) => LogsCompanion.insert(seq: seq, at: at, message: message),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogsTable, Log>(table),
                  BaseReferences<_$Db, $LogsTable, Log>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LogsTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $LogsTable,
      Log,
      $$LogsTableFilterComposer,
      $$LogsTableOrderingComposer,
      $$LogsTableAnnotationComposer,
      $$LogsTableCreateCompanionBuilder,
      $$LogsTableUpdateCompanionBuilder,
      (Log, BaseReferences<_$Db, $LogsTable, Log>),
      Log,
      PrefetchHooks Function()
    >;

class $DbManager {
  final _$Db _db;
  $DbManager(this._db);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$TaskListsTableTableManager get taskLists =>
      $$TaskListsTableTableManager(_db, _db.taskLists);
  $$ListEntriesTableTableManager get listEntries =>
      $$ListEntriesTableTableManager(_db, _db.listEntries);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$MetricsTableTableManager get metrics =>
      $$MetricsTableTableManager(_db, _db.metrics);
  $$ActivityMetricsTableTableManager get activityMetrics =>
      $$ActivityMetricsTableTableManager(_db, _db.activityMetrics);
  $$TargetsTableTableManager get targets =>
      $$TargetsTableTableManager(_db, _db.targets);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$EntryValuesTableTableManager get entryValues =>
      $$EntryValuesTableTableManager(_db, _db.entryValues);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$ViewsTableTableManager get views =>
      $$ViewsTableTableManager(_db, _db.views);
  $$TriggersTableTableManager get triggers =>
      $$TriggersTableTableManager(_db, _db.triggers);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$YieldsTableTableManager get yields =>
      $$YieldsTableTableManager(_db, _db.yields);
  $$BookingsTableTableManager get bookings =>
      $$BookingsTableTableManager(_db, _db.bookings);
  $$RewardsTableTableManager get rewards =>
      $$RewardsTableTableManager(_db, _db.rewards);
  $$PricesTableTableManager get prices =>
      $$PricesTableTableManager(_db, _db.prices);
  $$PurchasesTableTableManager get purchases =>
      $$PurchasesTableTableManager(_db, _db.purchases);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$BreaksTableTableManager get breaks =>
      $$BreaksTableTableManager(_db, _db.breaks);
  $$TaskParentsTableTableManager get taskParents =>
      $$TaskParentsTableTableManager(_db, _db.taskParents);
  $$CodesTableTableManager get codes =>
      $$CodesTableTableManager(_db, _db.codes);
  $$PromptsTableTableManager get prompts =>
      $$PromptsTableTableManager(_db, _db.prompts);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$RoutineStepsTableTableManager get routineSteps =>
      $$RoutineStepsTableTableManager(_db, _db.routineSteps);
  $$PlacesTableTableManager get places =>
      $$PlacesTableTableManager(_db, _db.places);
  $$PlaceTriggersTableTableManager get placeTriggers =>
      $$PlaceTriggersTableTableManager(_db, _db.placeTriggers);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$LinksTableTableManager get links =>
      $$LinksTableTableManager(_db, _db.links);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$TaggingsTableTableManager get taggings =>
      $$TaggingsTableTableManager(_db, _db.taggings);
  $$FoldersTableTableManager get folders =>
      $$FoldersTableTableManager(_db, _db.folders);
  $$LocalsTableTableManager get locals =>
      $$LocalsTableTableManager(_db, _db.locals);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$ImportedTableTableManager get imported =>
      $$ImportedTableTableManager(_db, _db.imported);
  $$VersionsTableTableManager get versions =>
      $$VersionsTableTableManager(_db, _db.versions);
  $$LogsTableTableManager get logs => $$LogsTableTableManager(_db, _db.logs);
}
