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
    autoComplete,
    countExternal,
    isTemplate,
    rrule,
    repeatFrom,
    afterDone,
    backlog,
    pausedUntil,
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
      autoComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_complete'],
      )!,
      countExternal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}count_external'],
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
  final bool autoComplete;
  final bool countExternal;
  final bool isTemplate;
  final String? rrule;
  final String? repeatFrom;
  final bool afterDone;
  final Backlog backlog;
  final String? pausedUntil;
  final String? templateId;
  final String? occurrence;
  const Task({
    required this.id,
    required this.deleted,
    required this.meta,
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
    required this.autoComplete,
    required this.countExternal,
    required this.isTemplate,
    this.rrule,
    this.repeatFrom,
    required this.afterDone,
    required this.backlog,
    this.pausedUntil,
    this.templateId,
    this.occurrence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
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
    map['auto_complete'] = Variable<bool>(autoComplete);
    map['count_external'] = Variable<bool>(countExternal);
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
      autoComplete: Value(autoComplete),
      countExternal: Value(countExternal),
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
      autoComplete: serializer.fromJson<bool>(json['autoComplete']),
      countExternal: serializer.fromJson<bool>(json['countExternal']),
      isTemplate: serializer.fromJson<bool>(json['isTemplate']),
      rrule: serializer.fromJson<String?>(json['rrule']),
      repeatFrom: serializer.fromJson<String?>(json['repeatFrom']),
      afterDone: serializer.fromJson<bool>(json['afterDone']),
      backlog: $TasksTable.$converterbacklog.fromJson(
        serializer.fromJson<String>(json['backlog']),
      ),
      pausedUntil: serializer.fromJson<String?>(json['pausedUntil']),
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
      'autoComplete': serializer.toJson<bool>(autoComplete),
      'countExternal': serializer.toJson<bool>(countExternal),
      'isTemplate': serializer.toJson<bool>(isTemplate),
      'rrule': serializer.toJson<String?>(rrule),
      'repeatFrom': serializer.toJson<String?>(repeatFrom),
      'afterDone': serializer.toJson<bool>(afterDone),
      'backlog': serializer.toJson<String>(
        $TasksTable.$converterbacklog.toJson(backlog),
      ),
      'pausedUntil': serializer.toJson<String?>(pausedUntil),
      'templateId': serializer.toJson<String?>(templateId),
      'occurrence': serializer.toJson<String?>(occurrence),
    };
  }

  Task copyWith({
    String? id,
    bool? deleted,
    String? meta,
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
    bool? autoComplete,
    bool? countExternal,
    bool? isTemplate,
    Value<String?> rrule = const Value.absent(),
    Value<String?> repeatFrom = const Value.absent(),
    bool? afterDone,
    Backlog? backlog,
    Value<String?> pausedUntil = const Value.absent(),
    Value<String?> templateId = const Value.absent(),
    Value<String?> occurrence = const Value.absent(),
  }) => Task(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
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
    autoComplete: autoComplete ?? this.autoComplete,
    countExternal: countExternal ?? this.countExternal,
    isTemplate: isTemplate ?? this.isTemplate,
    rrule: rrule.present ? rrule.value : this.rrule,
    repeatFrom: repeatFrom.present ? repeatFrom.value : this.repeatFrom,
    afterDone: afterDone ?? this.afterDone,
    backlog: backlog ?? this.backlog,
    pausedUntil: pausedUntil.present ? pausedUntil.value : this.pausedUntil,
    templateId: templateId.present ? templateId.value : this.templateId,
    occurrence: occurrence.present ? occurrence.value : this.occurrence,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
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
      autoComplete: data.autoComplete.present
          ? data.autoComplete.value
          : this.autoComplete,
      countExternal: data.countExternal.present
          ? data.countExternal.value
          : this.countExternal,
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
          ..write('autoComplete: $autoComplete, ')
          ..write('countExternal: $countExternal, ')
          ..write('isTemplate: $isTemplate, ')
          ..write('rrule: $rrule, ')
          ..write('repeatFrom: $repeatFrom, ')
          ..write('afterDone: $afterDone, ')
          ..write('backlog: $backlog, ')
          ..write('pausedUntil: $pausedUntil, ')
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
    autoComplete,
    countExternal,
    isTemplate,
    rrule,
    repeatFrom,
    afterDone,
    backlog,
    pausedUntil,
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
          other.autoComplete == this.autoComplete &&
          other.countExternal == this.countExternal &&
          other.isTemplate == this.isTemplate &&
          other.rrule == this.rrule &&
          other.repeatFrom == this.repeatFrom &&
          other.afterDone == this.afterDone &&
          other.backlog == this.backlog &&
          other.pausedUntil == this.pausedUntil &&
          other.templateId == this.templateId &&
          other.occurrence == this.occurrence);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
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
  final Value<bool> autoComplete;
  final Value<bool> countExternal;
  final Value<bool> isTemplate;
  final Value<String?> rrule;
  final Value<String?> repeatFrom;
  final Value<bool> afterDone;
  final Value<Backlog> backlog;
  final Value<String?> pausedUntil;
  final Value<String?> templateId;
  final Value<String?> occurrence;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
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
    this.autoComplete = const Value.absent(),
    this.countExternal = const Value.absent(),
    this.isTemplate = const Value.absent(),
    this.rrule = const Value.absent(),
    this.repeatFrom = const Value.absent(),
    this.afterDone = const Value.absent(),
    this.backlog = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.templateId = const Value.absent(),
    this.occurrence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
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
    this.autoComplete = const Value.absent(),
    this.countExternal = const Value.absent(),
    this.isTemplate = const Value.absent(),
    this.rrule = const Value.absent(),
    this.repeatFrom = const Value.absent(),
    this.afterDone = const Value.absent(),
    this.backlog = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.templateId = const Value.absent(),
    this.occurrence = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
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
    Expression<bool>? autoComplete,
    Expression<bool>? countExternal,
    Expression<bool>? isTemplate,
    Expression<String>? rrule,
    Expression<String>? repeatFrom,
    Expression<bool>? afterDone,
    Expression<String>? backlog,
    Expression<String>? pausedUntil,
    Expression<String>? templateId,
    Expression<String>? occurrence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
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
      if (autoComplete != null) 'auto_complete': autoComplete,
      if (countExternal != null) 'count_external': countExternal,
      if (isTemplate != null) 'is_template': isTemplate,
      if (rrule != null) 'rrule': rrule,
      if (repeatFrom != null) 'repeat_from': repeatFrom,
      if (afterDone != null) 'after_done': afterDone,
      if (backlog != null) 'backlog': backlog,
      if (pausedUntil != null) 'paused_until': pausedUntil,
      if (templateId != null) 'template_id': templateId,
      if (occurrence != null) 'occurrence': occurrence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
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
    Value<bool>? autoComplete,
    Value<bool>? countExternal,
    Value<bool>? isTemplate,
    Value<String?>? rrule,
    Value<String?>? repeatFrom,
    Value<bool>? afterDone,
    Value<Backlog>? backlog,
    Value<String?>? pausedUntil,
    Value<String?>? templateId,
    Value<String?>? occurrence,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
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
      autoComplete: autoComplete ?? this.autoComplete,
      countExternal: countExternal ?? this.countExternal,
      isTemplate: isTemplate ?? this.isTemplate,
      rrule: rrule ?? this.rrule,
      repeatFrom: repeatFrom ?? this.repeatFrom,
      afterDone: afterDone ?? this.afterDone,
      backlog: backlog ?? this.backlog,
      pausedUntil: pausedUntil ?? this.pausedUntil,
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
    if (autoComplete.present) {
      map['auto_complete'] = Variable<bool>(autoComplete.value);
    }
    if (countExternal.present) {
      map['count_external'] = Variable<bool>(countExternal.value);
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
          ..write('autoComplete: $autoComplete, ')
          ..write('countExternal: $countExternal, ')
          ..write('isTemplate: $isTemplate, ')
          ..write('rrule: $rrule, ')
          ..write('repeatFrom: $repeatFrom, ')
          ..write('afterDone: $afterDone, ')
          ..write('backlog: $backlog, ')
          ..write('pausedUntil: $pausedUntil, ')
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    name,
    icon,
    color,
    parentId,
    sort,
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
  final String name;
  final String icon;
  final int color;
  final String? parentId;
  final double sort;
  const TaskList({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.name,
    required this.icon,
    required this.color,
    this.parentId,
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
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['sort'] = Variable<double>(sort);
    return map;
  }

  TaskListsCompanion toCompanion(bool nullToAbsent) {
    return TaskListsCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      sort: Value(sort),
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
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      parentId: serializer.fromJson<String?>(json['parentId']),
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
      'parentId': serializer.toJson<String?>(parentId),
      'sort': serializer.toJson<double>(sort),
    };
  }

  TaskList copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? name,
    String? icon,
    int? color,
    Value<String?> parentId = const Value.absent(),
    double? sort,
  }) => TaskList(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    parentId: parentId.present ? parentId.value : this.parentId,
    sort: sort ?? this.sort,
  );
  TaskList copyWithCompanion(TaskListsCompanion data) {
    return TaskList(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskList(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, name, icon, color, parentId, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskList &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.parentId == this.parentId &&
          other.sort == this.sort);
}

class TaskListsCompanion extends UpdateCompanion<TaskList> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<String?> parentId;
  final Value<double> sort;
  final Value<int> rowid;
  const TaskListsCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskListsCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<TaskList> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<String>? parentId,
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
      if (parentId != null) 'parent_id': parentId,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskListsCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<String?>? parentId,
    Value<double>? sort,
    Value<int>? rowid,
  }) {
    return TaskListsCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      parentId: parentId ?? this.parentId,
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
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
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
    return (StringBuffer('TaskListsCompanion(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort, ')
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
    notes,
    icon,
    color,
    archived,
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
  final String name;
  final String notes;
  final String icon;
  final int color;
  final bool archived;
  final double sort;
  const Activity({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.name,
    required this.notes,
    required this.icon,
    required this.color,
    required this.archived,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deleted'] = Variable<bool>(deleted);
    map['meta'] = Variable<String>(meta);
    map['name'] = Variable<String>(name);
    map['notes'] = Variable<String>(notes);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['archived'] = Variable<bool>(archived);
    map['sort'] = Variable<double>(sort);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      deleted: Value(deleted),
      meta: Value(meta),
      name: Value(name),
      notes: Value(notes),
      icon: Value(icon),
      color: Value(color),
      archived: Value(archived),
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
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String>(json['notes']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      archived: serializer.fromJson<bool>(json['archived']),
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
      'notes': serializer.toJson<String>(notes),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'archived': serializer.toJson<bool>(archived),
      'sort': serializer.toJson<double>(sort),
    };
  }

  Activity copyWith({
    String? id,
    bool? deleted,
    String? meta,
    String? name,
    String? notes,
    String? icon,
    int? color,
    bool? archived,
    double? sort,
  }) => Activity(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    archived: archived ?? this.archived,
    sort: sort ?? this.sort,
  );
  Activity copyWithCompanion(ActivitiesCompanion data) {
    return Activity(
      id: data.id.present ? data.id.value : this.id,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      meta: data.meta.present ? data.meta.value : this.meta,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      archived: data.archived.present ? data.archived.value : this.archived,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Activity(')
          ..write('id: $id, ')
          ..write('deleted: $deleted, ')
          ..write('meta: $meta, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('archived: $archived, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, name, notes, icon, color, archived, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Activity &&
          other.id == this.id &&
          other.deleted == this.deleted &&
          other.meta == this.meta &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.archived == this.archived &&
          other.sort == this.sort);
}

class ActivitiesCompanion extends UpdateCompanion<Activity> {
  final Value<String> id;
  final Value<bool> deleted;
  final Value<String> meta;
  final Value<String> name;
  final Value<String> notes;
  final Value<String> icon;
  final Value<int> color;
  final Value<bool> archived;
  final Value<double> sort;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.archived = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String id,
    this.deleted = const Value.absent(),
    this.meta = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.archived = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<Activity> custom({
    Expression<String>? id,
    Expression<bool>? deleted,
    Expression<String>? meta,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<bool>? archived,
    Expression<double>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deleted != null) 'deleted': deleted,
      if (meta != null) 'meta': meta,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (archived != null) 'archived': archived,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String>? id,
    Value<bool>? deleted,
    Value<String>? meta,
    Value<String>? name,
    Value<String>? notes,
    Value<String>? icon,
    Value<int>? color,
    Value<bool>? archived,
    Value<double>? sort,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      deleted: deleted ?? this.deleted,
      meta: meta ?? this.meta,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      archived: archived ?? this.archived,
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
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('archived: $archived, ')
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
  List<GeneratedColumn> get $columns => [
    id,
    deleted,
    meta,
    name,
    dimension,
    unit,
    aggregation,
    sort,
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
  const Metric({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.name,
    required this.dimension,
    required this.unit,
    required this.aggregation,
    required this.sort,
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
  }) => Metric(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    name: name ?? this.name,
    dimension: dimension ?? this.dimension,
    unit: unit ?? this.unit,
    aggregation: aggregation ?? this.aggregation,
    sort: sort ?? this.sort,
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
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, name, dimension, unit, aggregation, sort);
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
          other.sort == this.sort);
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
          ..write('sort: $sort')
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
          other.sort == this.sort);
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
          ..write('note: $note')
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
          other.note == this.note);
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
          ..write('draft: $draft')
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
          other.draft == this.draft);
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
  const Reminder({
    required this.id,
    required this.deleted,
    required this.meta,
    required this.taskId,
    this.at,
    this.anchor,
    required this.minutes,
    this.snoozed,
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
  }) => Reminder(
    id: id ?? this.id,
    deleted: deleted ?? this.deleted,
    meta: meta ?? this.meta,
    taskId: taskId ?? this.taskId,
    at: at.present ? at.value : this.at,
    anchor: anchor.present ? anchor.value : this.anchor,
    minutes: minutes ?? this.minutes,
    snoozed: snoozed.present ? snoozed.value : this.snoozed,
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
          ..write('snoozed: $snoozed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deleted, meta, taskId, at, anchor, minutes, snoozed);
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
          other.snoozed == this.snoozed);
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
  late final $LocalsTable locals = $LocalsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $ImportedTable imported = $ImportedTable(this);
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
  late final Index entryValuesEntry = Index(
    'entry_values_entry',
    'CREATE INDEX entry_values_entry ON entry_values (entry_id)',
  );
  late final Index remindersTask = Index(
    'reminders_task',
    'CREATE INDEX reminders_task ON reminders (task_id)',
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
    locals,
    outbox,
    imported,
    logs,
    tasksParent,
    tasksTemplate,
    listEntriesTask,
    targetsTask,
    entriesActivity,
    entriesTask,
    entryValuesEntry,
    remindersTask,
  ];
}

typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  Value<bool> deleted,
  Value<String> meta,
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
  Value<bool> autoComplete,
  Value<bool> countExternal,
  Value<bool> isTemplate,
  Value<String?> rrule,
  Value<String?> repeatFrom,
  Value<bool> afterDone,
  Value<Backlog> backlog,
  Value<String?> pausedUntil,
  Value<String?> templateId,
  Value<String?> occurrence,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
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
  Value<bool> autoComplete,
  Value<bool> countExternal,
  Value<bool> isTemplate,
  Value<String?> rrule,
  Value<String?> repeatFrom,
  Value<bool> afterDone,
  Value<Backlog> backlog,
  Value<String?> pausedUntil,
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

  ColumnFilters<bool> get autoComplete => $composableBuilder(
    column: $table.autoComplete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get countExternal => $composableBuilder(
    column: $table.countExternal,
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

  ColumnOrderings<bool> get autoComplete => $composableBuilder(
    column: $table.autoComplete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get countExternal => $composableBuilder(
    column: $table.countExternal,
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

  GeneratedColumn<bool> get autoComplete => $composableBuilder(
    column: $table.autoComplete,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get countExternal => $composableBuilder(
    column: $table.countExternal,
    builder: (column) => column,
  );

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
                Value<bool> autoComplete = const Value.absent(),
                Value<bool> countExternal = const Value.absent(),
                Value<bool> isTemplate = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String?> repeatFrom = const Value.absent(),
                Value<bool> afterDone = const Value.absent(),
                Value<Backlog> backlog = const Value.absent(),
                Value<String?> pausedUntil = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> occurrence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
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
                autoComplete: autoComplete,
                countExternal: countExternal,
                isTemplate: isTemplate,
                rrule: rrule,
                repeatFrom: repeatFrom,
                afterDone: afterDone,
                backlog: backlog,
                pausedUntil: pausedUntil,
                templateId: templateId,
                occurrence: occurrence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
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
                Value<bool> autoComplete = const Value.absent(),
                Value<bool> countExternal = const Value.absent(),
                Value<bool> isTemplate = const Value.absent(),
                Value<String?> rrule = const Value.absent(),
                Value<String?> repeatFrom = const Value.absent(),
                Value<bool> afterDone = const Value.absent(),
                Value<Backlog> backlog = const Value.absent(),
                Value<String?> pausedUntil = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> occurrence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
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
                autoComplete: autoComplete,
                countExternal: countExternal,
                isTemplate: isTemplate,
                rrule: rrule,
                repeatFrom: repeatFrom,
                afterDone: afterDone,
                backlog: backlog,
                pausedUntil: pausedUntil,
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
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<String?> parentId,
  Value<double> sort,
  Value<int> rowid,
});
typedef $$TaskListsTableUpdateCompanionBuilder = TaskListsCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<String?> parentId,
  Value<double> sort,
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
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                icon: icon,
                color: color,
                parentId: parentId,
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
                Value<String?> parentId = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                icon: icon,
                color: color,
                parentId: parentId,
                sort: sort,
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
  Value<String> name,
  Value<String> notes,
  Value<String> icon,
  Value<int> color,
  Value<bool> archived,
  Value<double> sort,
  Value<int> rowid,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<String> id,
  Value<bool> deleted,
  Value<String> meta,
  Value<String> name,
  Value<String> notes,
  Value<String> icon,
  Value<int> color,
  Value<bool> archived,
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
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                notes: notes,
                icon: icon,
                color: color,
                archived: archived,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> deleted = const Value.absent(),
                Value<String> meta = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<double> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                deleted: deleted,
                meta: meta,
                name: name,
                notes: notes,
                icon: icon,
                color: color,
                archived: archived,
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
  $$LocalsTableTableManager get locals =>
      $$LocalsTableTableManager(_db, _db.locals);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$ImportedTableTableManager get imported =>
      $$ImportedTableTableManager(_db, _db.imported);
  $$LogsTableTableManager get logs => $$LogsTableTableManager(_db, _db.logs);
}
