// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DailyRunRowsTable extends DailyRunRows
    with TableInfo<$DailyRunRowsTable, DailyRunRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyRunRowsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($DailyRunRowsTable.$converterday);
  static const VerificationMeta _openIndexMeta = const VerificationMeta(
    'openIndex',
  );
  @override
  late final GeneratedColumn<int> openIndex = GeneratedColumn<int>(
    'open_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _replacedIndexMeta = const VerificationMeta(
    'replacedIndex',
  );
  @override
  late final GeneratedColumn<int> replacedIndex = GeneratedColumn<int>(
    'replaced_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [day, openIndex, replacedIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_run_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyRunRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('open_index')) {
      context.handle(
        _openIndexMeta,
        openIndex.isAcceptableOrUnknown(data['open_index']!, _openIndexMeta),
      );
    }
    if (data.containsKey('replaced_index')) {
      context.handle(
        _replacedIndexMeta,
        replacedIndex.isAcceptableOrUnknown(
          data['replaced_index']!,
          _replacedIndexMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DailyRunRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyRunRow(
      day: $DailyRunRowsTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      openIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}open_index'],
      ),
      replacedIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}replaced_index'],
      ),
    );
  }

  @override
  $DailyRunRowsTable createAlias(String alias) {
    return $DailyRunRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterday = const _DayConverter();
}

class DailyRunRow extends DataClass implements Insertable<DailyRunRow> {
  final Day day;
  final int? openIndex;
  final int? replacedIndex;
  const DailyRunRow({required this.day, this.openIndex, this.replacedIndex});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['day'] = Variable<String>(
        $DailyRunRowsTable.$converterday.toSql(day),
      );
    }
    if (!nullToAbsent || openIndex != null) {
      map['open_index'] = Variable<int>(openIndex);
    }
    if (!nullToAbsent || replacedIndex != null) {
      map['replaced_index'] = Variable<int>(replacedIndex);
    }
    return map;
  }

  DailyRunRowsCompanion toCompanion(bool nullToAbsent) {
    return DailyRunRowsCompanion(
      day: Value(day),
      openIndex: openIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(openIndex),
      replacedIndex: replacedIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(replacedIndex),
    );
  }

  factory DailyRunRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyRunRow(
      day: serializer.fromJson<Day>(json['day']),
      openIndex: serializer.fromJson<int?>(json['openIndex']),
      replacedIndex: serializer.fromJson<int?>(json['replacedIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<Day>(day),
      'openIndex': serializer.toJson<int?>(openIndex),
      'replacedIndex': serializer.toJson<int?>(replacedIndex),
    };
  }

  DailyRunRow copyWith({
    Day? day,
    Value<int?> openIndex = const Value.absent(),
    Value<int?> replacedIndex = const Value.absent(),
  }) => DailyRunRow(
    day: day ?? this.day,
    openIndex: openIndex.present ? openIndex.value : this.openIndex,
    replacedIndex: replacedIndex.present
        ? replacedIndex.value
        : this.replacedIndex,
  );
  DailyRunRow copyWithCompanion(DailyRunRowsCompanion data) {
    return DailyRunRow(
      day: data.day.present ? data.day.value : this.day,
      openIndex: data.openIndex.present ? data.openIndex.value : this.openIndex,
      replacedIndex: data.replacedIndex.present
          ? data.replacedIndex.value
          : this.replacedIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyRunRow(')
          ..write('day: $day, ')
          ..write('openIndex: $openIndex, ')
          ..write('replacedIndex: $replacedIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, openIndex, replacedIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyRunRow &&
          other.day == this.day &&
          other.openIndex == this.openIndex &&
          other.replacedIndex == this.replacedIndex);
}

class DailyRunRowsCompanion extends UpdateCompanion<DailyRunRow> {
  final Value<Day> day;
  final Value<int?> openIndex;
  final Value<int?> replacedIndex;
  final Value<int> rowid;
  const DailyRunRowsCompanion({
    this.day = const Value.absent(),
    this.openIndex = const Value.absent(),
    this.replacedIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyRunRowsCompanion.insert({
    required Day day,
    this.openIndex = const Value.absent(),
    this.replacedIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<DailyRunRow> custom({
    Expression<String>? day,
    Expression<int>? openIndex,
    Expression<int>? replacedIndex,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (openIndex != null) 'open_index': openIndex,
      if (replacedIndex != null) 'replaced_index': replacedIndex,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyRunRowsCompanion copyWith({
    Value<Day>? day,
    Value<int?>? openIndex,
    Value<int?>? replacedIndex,
    Value<int>? rowid,
  }) {
    return DailyRunRowsCompanion(
      day: day ?? this.day,
      openIndex: openIndex ?? this.openIndex,
      replacedIndex: replacedIndex ?? this.replacedIndex,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(
        $DailyRunRowsTable.$converterday.toSql(day.value),
      );
    }
    if (openIndex.present) {
      map['open_index'] = Variable<int>(openIndex.value);
    }
    if (replacedIndex.present) {
      map['replaced_index'] = Variable<int>(replacedIndex.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyRunRowsCompanion(')
          ..write('day: $day, ')
          ..write('openIndex: $openIndex, ')
          ..write('replacedIndex: $replacedIndex, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyScoresTable extends DailyScores
    with TableInfo<$DailyScoresTable, DailyScore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyScoresTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($DailyScoresTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<Area, String> area =
      GeneratedColumn<String>(
        'area',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Area>($DailyScoresTable.$converterarea);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedMsMeta = const VerificationMeta('usedMs');
  @override
  late final GeneratedColumn<int> usedMs = GeneratedColumn<int>(
    'used_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, area, score, usedMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyScore> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('used_ms')) {
      context.handle(
        _usedMsMeta,
        usedMs.isAcceptableOrUnknown(data['used_ms']!, _usedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_usedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, area};
  @override
  DailyScore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyScore(
      day: $DailyScoresTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      area: $DailyScoresTable.$converterarea.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}area'],
        )!,
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      usedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_ms'],
      )!,
    );
  }

  @override
  $DailyScoresTable createAlias(String alias) {
    return $DailyScoresTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterday = const _DayConverter();
  static TypeConverter<Area, String> $converterarea = const _AreaConverter();
}

class DailyScore extends DataClass implements Insertable<DailyScore> {
  final Day day;
  final Area area;
  final double score;
  final int usedMs;
  const DailyScore({
    required this.day,
    required this.area,
    required this.score,
    required this.usedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['day'] = Variable<String>($DailyScoresTable.$converterday.toSql(day));
    }
    {
      map['area'] = Variable<String>(
        $DailyScoresTable.$converterarea.toSql(area),
      );
    }
    map['score'] = Variable<double>(score);
    map['used_ms'] = Variable<int>(usedMs);
    return map;
  }

  DailyScoresCompanion toCompanion(bool nullToAbsent) {
    return DailyScoresCompanion(
      day: Value(day),
      area: Value(area),
      score: Value(score),
      usedMs: Value(usedMs),
    );
  }

  factory DailyScore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyScore(
      day: serializer.fromJson<Day>(json['day']),
      area: serializer.fromJson<Area>(json['area']),
      score: serializer.fromJson<double>(json['score']),
      usedMs: serializer.fromJson<int>(json['usedMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<Day>(day),
      'area': serializer.toJson<Area>(area),
      'score': serializer.toJson<double>(score),
      'usedMs': serializer.toJson<int>(usedMs),
    };
  }

  DailyScore copyWith({Day? day, Area? area, double? score, int? usedMs}) =>
      DailyScore(
        day: day ?? this.day,
        area: area ?? this.area,
        score: score ?? this.score,
        usedMs: usedMs ?? this.usedMs,
      );
  DailyScore copyWithCompanion(DailyScoresCompanion data) {
    return DailyScore(
      day: data.day.present ? data.day.value : this.day,
      area: data.area.present ? data.area.value : this.area,
      score: data.score.present ? data.score.value : this.score,
      usedMs: data.usedMs.present ? data.usedMs.value : this.usedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyScore(')
          ..write('day: $day, ')
          ..write('area: $area, ')
          ..write('score: $score, ')
          ..write('usedMs: $usedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, area, score, usedMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyScore &&
          other.day == this.day &&
          other.area == this.area &&
          other.score == this.score &&
          other.usedMs == this.usedMs);
}

class DailyScoresCompanion extends UpdateCompanion<DailyScore> {
  final Value<Day> day;
  final Value<Area> area;
  final Value<double> score;
  final Value<int> usedMs;
  final Value<int> rowid;
  const DailyScoresCompanion({
    this.day = const Value.absent(),
    this.area = const Value.absent(),
    this.score = const Value.absent(),
    this.usedMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyScoresCompanion.insert({
    required Day day,
    required Area area,
    required double score,
    required int usedMs,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       area = Value(area),
       score = Value(score),
       usedMs = Value(usedMs);
  static Insertable<DailyScore> custom({
    Expression<String>? day,
    Expression<String>? area,
    Expression<double>? score,
    Expression<int>? usedMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (area != null) 'area': area,
      if (score != null) 'score': score,
      if (usedMs != null) 'used_ms': usedMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyScoresCompanion copyWith({
    Value<Day>? day,
    Value<Area>? area,
    Value<double>? score,
    Value<int>? usedMs,
    Value<int>? rowid,
  }) {
    return DailyScoresCompanion(
      day: day ?? this.day,
      area: area ?? this.area,
      score: score ?? this.score,
      usedMs: usedMs ?? this.usedMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(
        $DailyScoresTable.$converterday.toSql(day.value),
      );
    }
    if (area.present) {
      map['area'] = Variable<String>(
        $DailyScoresTable.$converterarea.toSql(area.value),
      );
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (usedMs.present) {
      map['used_ms'] = Variable<int>(usedMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyScoresCompanion(')
          ..write('day: $day, ')
          ..write('area: $area, ')
          ..write('score: $score, ')
          ..write('usedMs: $usedMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChallengeScoresTable extends ChallengeScores
    with TableInfo<$ChallengeScoresTable, ChallengeScore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengeScoresTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<TestSeed, String> seed =
      GeneratedColumn<String>(
        'seed',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TestSeed>($ChallengeScoresTable.$converterseed);
  @override
  late final GeneratedColumnWithTypeConverter<Area, String> area =
      GeneratedColumn<String>(
        'area',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Area>($ChallengeScoresTable.$converterarea);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedMsMeta = const VerificationMeta('usedMs');
  @override
  late final GeneratedColumn<int> usedMs = GeneratedColumn<int>(
    'used_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [seed, area, score, usedMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenge_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallengeScore> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('used_ms')) {
      context.handle(
        _usedMsMeta,
        usedMs.isAcceptableOrUnknown(data['used_ms']!, _usedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_usedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seed, area};
  @override
  ChallengeScore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallengeScore(
      seed: $ChallengeScoresTable.$converterseed.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}seed'],
        )!,
      ),
      area: $ChallengeScoresTable.$converterarea.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}area'],
        )!,
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      usedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_ms'],
      )!,
    );
  }

  @override
  $ChallengeScoresTable createAlias(String alias) {
    return $ChallengeScoresTable(attachedDatabase, alias);
  }

  static TypeConverter<TestSeed, String> $converterseed =
      const _SeedConverter();
  static TypeConverter<Area, String> $converterarea = const _AreaConverter();
}

class ChallengeScore extends DataClass implements Insertable<ChallengeScore> {
  /// The question seed, such as `challenge-12345`, or the date of a daily test
  /// that was played later for a friend.
  final TestSeed seed;
  final Area area;
  final double score;
  final int usedMs;
  const ChallengeScore({
    required this.seed,
    required this.area,
    required this.score,
    required this.usedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['seed'] = Variable<String>(
        $ChallengeScoresTable.$converterseed.toSql(seed),
      );
    }
    {
      map['area'] = Variable<String>(
        $ChallengeScoresTable.$converterarea.toSql(area),
      );
    }
    map['score'] = Variable<double>(score);
    map['used_ms'] = Variable<int>(usedMs);
    return map;
  }

  ChallengeScoresCompanion toCompanion(bool nullToAbsent) {
    return ChallengeScoresCompanion(
      seed: Value(seed),
      area: Value(area),
      score: Value(score),
      usedMs: Value(usedMs),
    );
  }

  factory ChallengeScore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallengeScore(
      seed: serializer.fromJson<TestSeed>(json['seed']),
      area: serializer.fromJson<Area>(json['area']),
      score: serializer.fromJson<double>(json['score']),
      usedMs: serializer.fromJson<int>(json['usedMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seed': serializer.toJson<TestSeed>(seed),
      'area': serializer.toJson<Area>(area),
      'score': serializer.toJson<double>(score),
      'usedMs': serializer.toJson<int>(usedMs),
    };
  }

  ChallengeScore copyWith({
    TestSeed? seed,
    Area? area,
    double? score,
    int? usedMs,
  }) => ChallengeScore(
    seed: seed ?? this.seed,
    area: area ?? this.area,
    score: score ?? this.score,
    usedMs: usedMs ?? this.usedMs,
  );
  ChallengeScore copyWithCompanion(ChallengeScoresCompanion data) {
    return ChallengeScore(
      seed: data.seed.present ? data.seed.value : this.seed,
      area: data.area.present ? data.area.value : this.area,
      score: data.score.present ? data.score.value : this.score,
      usedMs: data.usedMs.present ? data.usedMs.value : this.usedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeScore(')
          ..write('seed: $seed, ')
          ..write('area: $area, ')
          ..write('score: $score, ')
          ..write('usedMs: $usedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seed, area, score, usedMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallengeScore &&
          other.seed == this.seed &&
          other.area == this.area &&
          other.score == this.score &&
          other.usedMs == this.usedMs);
}

class ChallengeScoresCompanion extends UpdateCompanion<ChallengeScore> {
  final Value<TestSeed> seed;
  final Value<Area> area;
  final Value<double> score;
  final Value<int> usedMs;
  final Value<int> rowid;
  const ChallengeScoresCompanion({
    this.seed = const Value.absent(),
    this.area = const Value.absent(),
    this.score = const Value.absent(),
    this.usedMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChallengeScoresCompanion.insert({
    required TestSeed seed,
    required Area area,
    required double score,
    required int usedMs,
    this.rowid = const Value.absent(),
  }) : seed = Value(seed),
       area = Value(area),
       score = Value(score),
       usedMs = Value(usedMs);
  static Insertable<ChallengeScore> custom({
    Expression<String>? seed,
    Expression<String>? area,
    Expression<double>? score,
    Expression<int>? usedMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seed != null) 'seed': seed,
      if (area != null) 'area': area,
      if (score != null) 'score': score,
      if (usedMs != null) 'used_ms': usedMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChallengeScoresCompanion copyWith({
    Value<TestSeed>? seed,
    Value<Area>? area,
    Value<double>? score,
    Value<int>? usedMs,
    Value<int>? rowid,
  }) {
    return ChallengeScoresCompanion(
      seed: seed ?? this.seed,
      area: area ?? this.area,
      score: score ?? this.score,
      usedMs: usedMs ?? this.usedMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seed.present) {
      map['seed'] = Variable<String>(
        $ChallengeScoresTable.$converterseed.toSql(seed.value),
      );
    }
    if (area.present) {
      map['area'] = Variable<String>(
        $ChallengeScoresTable.$converterarea.toSql(area.value),
      );
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (usedMs.present) {
      map['used_ms'] = Variable<int>(usedMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengeScoresCompanion(')
          ..write('seed: $seed, ')
          ..write('area: $area, ')
          ..write('score: $score, ')
          ..write('usedMs: $usedMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnswersTable extends Answers with TableInfo<$AnswersTable, Answer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AnswerMode, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AnswerMode>($AnswersTable.$convertermode);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($AnswersTable.$converterday);
  static const VerificationMeta _puzzleMeta = const VerificationMeta('puzzle');
  @override
  late final GeneratedColumn<String> puzzle = GeneratedColumn<String>(
    'puzzle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Area, String> area =
      GeneratedColumn<String>(
        'area',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Area>($AnswersTable.$converterarea);
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rightMeta = const VerificationMeta('right');
  @override
  late final GeneratedColumn<bool> right = GeneratedColumn<bool>(
    'right',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("right" IN (0, 1))',
    ),
  );
  static const VerificationMeta _usedMsMeta = const VerificationMeta('usedMs');
  @override
  late final GeneratedColumn<int> usedMs = GeneratedColumn<int>(
    'used_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitMsMeta = const VerificationMeta(
    'limitMs',
  );
  @override
  late final GeneratedColumn<int> limitMs = GeneratedColumn<int>(
    'limit_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mode,
    day,
    puzzle,
    area,
    step,
    right,
    usedMs,
    limitMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Answer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('puzzle')) {
      context.handle(
        _puzzleMeta,
        puzzle.isAcceptableOrUnknown(data['puzzle']!, _puzzleMeta),
      );
    } else if (isInserting) {
      context.missing(_puzzleMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('right')) {
      context.handle(
        _rightMeta,
        right.isAcceptableOrUnknown(data['right']!, _rightMeta),
      );
    } else if (isInserting) {
      context.missing(_rightMeta);
    }
    if (data.containsKey('used_ms')) {
      context.handle(
        _usedMsMeta,
        usedMs.isAcceptableOrUnknown(data['used_ms']!, _usedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_usedMsMeta);
    }
    if (data.containsKey('limit_ms')) {
      context.handle(
        _limitMsMeta,
        limitMs.isAcceptableOrUnknown(data['limit_ms']!, _limitMsMeta),
      );
    } else if (isInserting) {
      context.missing(_limitMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Answer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Answer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mode: $AnswersTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      day: $AnswersTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      puzzle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}puzzle'],
      )!,
      area: $AnswersTable.$converterarea.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}area'],
        )!,
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      right: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}right'],
      )!,
      usedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_ms'],
      )!,
      limitMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_ms'],
      )!,
    );
  }

  @override
  $AnswersTable createAlias(String alias) {
    return $AnswersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AnswerMode, String, String> $convertermode =
      const EnumNameConverter<AnswerMode>(AnswerMode.values);
  static TypeConverter<Day, String> $converterday = const _DayConverter();
  static TypeConverter<Area, String> $converterarea = const _AreaConverter();
}

class Answer extends DataClass implements Insertable<Answer> {
  final int id;
  final AnswerMode mode;
  final Day day;

  /// The [Puzzle.key], such as `logic`.
  final String puzzle;
  final Area area;
  final int step;
  final bool right;
  final int usedMs;
  final int limitMs;
  const Answer({
    required this.id,
    required this.mode,
    required this.day,
    required this.puzzle,
    required this.area,
    required this.step,
    required this.right,
    required this.usedMs,
    required this.limitMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['mode'] = Variable<String>($AnswersTable.$convertermode.toSql(mode));
    }
    {
      map['day'] = Variable<String>($AnswersTable.$converterday.toSql(day));
    }
    map['puzzle'] = Variable<String>(puzzle);
    {
      map['area'] = Variable<String>($AnswersTable.$converterarea.toSql(area));
    }
    map['step'] = Variable<int>(step);
    map['right'] = Variable<bool>(right);
    map['used_ms'] = Variable<int>(usedMs);
    map['limit_ms'] = Variable<int>(limitMs);
    return map;
  }

  AnswersCompanion toCompanion(bool nullToAbsent) {
    return AnswersCompanion(
      id: Value(id),
      mode: Value(mode),
      day: Value(day),
      puzzle: Value(puzzle),
      area: Value(area),
      step: Value(step),
      right: Value(right),
      usedMs: Value(usedMs),
      limitMs: Value(limitMs),
    );
  }

  factory Answer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Answer(
      id: serializer.fromJson<int>(json['id']),
      mode: $AnswersTable.$convertermode.fromJson(
        serializer.fromJson<String>(json['mode']),
      ),
      day: serializer.fromJson<Day>(json['day']),
      puzzle: serializer.fromJson<String>(json['puzzle']),
      area: serializer.fromJson<Area>(json['area']),
      step: serializer.fromJson<int>(json['step']),
      right: serializer.fromJson<bool>(json['right']),
      usedMs: serializer.fromJson<int>(json['usedMs']),
      limitMs: serializer.fromJson<int>(json['limitMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mode': serializer.toJson<String>(
        $AnswersTable.$convertermode.toJson(mode),
      ),
      'day': serializer.toJson<Day>(day),
      'puzzle': serializer.toJson<String>(puzzle),
      'area': serializer.toJson<Area>(area),
      'step': serializer.toJson<int>(step),
      'right': serializer.toJson<bool>(right),
      'usedMs': serializer.toJson<int>(usedMs),
      'limitMs': serializer.toJson<int>(limitMs),
    };
  }

  Answer copyWith({
    int? id,
    AnswerMode? mode,
    Day? day,
    String? puzzle,
    Area? area,
    int? step,
    bool? right,
    int? usedMs,
    int? limitMs,
  }) => Answer(
    id: id ?? this.id,
    mode: mode ?? this.mode,
    day: day ?? this.day,
    puzzle: puzzle ?? this.puzzle,
    area: area ?? this.area,
    step: step ?? this.step,
    right: right ?? this.right,
    usedMs: usedMs ?? this.usedMs,
    limitMs: limitMs ?? this.limitMs,
  );
  Answer copyWithCompanion(AnswersCompanion data) {
    return Answer(
      id: data.id.present ? data.id.value : this.id,
      mode: data.mode.present ? data.mode.value : this.mode,
      day: data.day.present ? data.day.value : this.day,
      puzzle: data.puzzle.present ? data.puzzle.value : this.puzzle,
      area: data.area.present ? data.area.value : this.area,
      step: data.step.present ? data.step.value : this.step,
      right: data.right.present ? data.right.value : this.right,
      usedMs: data.usedMs.present ? data.usedMs.value : this.usedMs,
      limitMs: data.limitMs.present ? data.limitMs.value : this.limitMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Answer(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('day: $day, ')
          ..write('puzzle: $puzzle, ')
          ..write('area: $area, ')
          ..write('step: $step, ')
          ..write('right: $right, ')
          ..write('usedMs: $usedMs, ')
          ..write('limitMs: $limitMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, mode, day, puzzle, area, step, right, usedMs, limitMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Answer &&
          other.id == this.id &&
          other.mode == this.mode &&
          other.day == this.day &&
          other.puzzle == this.puzzle &&
          other.area == this.area &&
          other.step == this.step &&
          other.right == this.right &&
          other.usedMs == this.usedMs &&
          other.limitMs == this.limitMs);
}

class AnswersCompanion extends UpdateCompanion<Answer> {
  final Value<int> id;
  final Value<AnswerMode> mode;
  final Value<Day> day;
  final Value<String> puzzle;
  final Value<Area> area;
  final Value<int> step;
  final Value<bool> right;
  final Value<int> usedMs;
  final Value<int> limitMs;
  const AnswersCompanion({
    this.id = const Value.absent(),
    this.mode = const Value.absent(),
    this.day = const Value.absent(),
    this.puzzle = const Value.absent(),
    this.area = const Value.absent(),
    this.step = const Value.absent(),
    this.right = const Value.absent(),
    this.usedMs = const Value.absent(),
    this.limitMs = const Value.absent(),
  });
  AnswersCompanion.insert({
    this.id = const Value.absent(),
    required AnswerMode mode,
    required Day day,
    required String puzzle,
    required Area area,
    required int step,
    required bool right,
    required int usedMs,
    required int limitMs,
  }) : mode = Value(mode),
       day = Value(day),
       puzzle = Value(puzzle),
       area = Value(area),
       step = Value(step),
       right = Value(right),
       usedMs = Value(usedMs),
       limitMs = Value(limitMs);
  static Insertable<Answer> custom({
    Expression<int>? id,
    Expression<String>? mode,
    Expression<String>? day,
    Expression<String>? puzzle,
    Expression<String>? area,
    Expression<int>? step,
    Expression<bool>? right,
    Expression<int>? usedMs,
    Expression<int>? limitMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mode != null) 'mode': mode,
      if (day != null) 'day': day,
      if (puzzle != null) 'puzzle': puzzle,
      if (area != null) 'area': area,
      if (step != null) 'step': step,
      if (right != null) 'right': right,
      if (usedMs != null) 'used_ms': usedMs,
      if (limitMs != null) 'limit_ms': limitMs,
    });
  }

  AnswersCompanion copyWith({
    Value<int>? id,
    Value<AnswerMode>? mode,
    Value<Day>? day,
    Value<String>? puzzle,
    Value<Area>? area,
    Value<int>? step,
    Value<bool>? right,
    Value<int>? usedMs,
    Value<int>? limitMs,
  }) {
    return AnswersCompanion(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      day: day ?? this.day,
      puzzle: puzzle ?? this.puzzle,
      area: area ?? this.area,
      step: step ?? this.step,
      right: right ?? this.right,
      usedMs: usedMs ?? this.usedMs,
      limitMs: limitMs ?? this.limitMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $AnswersTable.$convertermode.toSql(mode.value),
      );
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $AnswersTable.$converterday.toSql(day.value),
      );
    }
    if (puzzle.present) {
      map['puzzle'] = Variable<String>(puzzle.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(
        $AnswersTable.$converterarea.toSql(area.value),
      );
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (right.present) {
      map['right'] = Variable<bool>(right.value);
    }
    if (usedMs.present) {
      map['used_ms'] = Variable<int>(usedMs.value);
    }
    if (limitMs.present) {
      map['limit_ms'] = Variable<int>(limitMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswersCompanion(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('day: $day, ')
          ..write('puzzle: $puzzle, ')
          ..write('area: $area, ')
          ..write('step: $step, ')
          ..write('right: $right, ')
          ..write('usedMs: $usedMs, ')
          ..write('limitMs: $limitMs')
          ..write(')'))
        .toString();
  }
}

class $AreaRowsTable extends AreaRows with TableInfo<$AreaRowsTable, AreaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AreaRowsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<Area, String> area =
      GeneratedColumn<String>(
        'area',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Area>($AreaRowsTable.$converterarea);
  static const VerificationMeta _growthMeta = const VerificationMeta('growth');
  @override
  late final GeneratedColumn<double> growth = GeneratedColumn<double>(
    'growth',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _highestStepMeta = const VerificationMeta(
    'highestStep',
  );
  @override
  late final GeneratedColumn<int> highestStep = GeneratedColumn<int>(
    'highest_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Level, String> level =
      GeneratedColumn<String>(
        'level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Level>($AreaRowsTable.$converterlevel);
  static const VerificationMeta _trialRestingMeta = const VerificationMeta(
    'trialResting',
  );
  @override
  late final GeneratedColumn<bool> trialResting = GeneratedColumn<bool>(
    'trial_resting',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("trial_resting" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> lastPractice =
      GeneratedColumn<String>(
        'last_practice',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($AreaRowsTable.$converterlastPracticen);
  @override
  List<GeneratedColumn> get $columns => [
    area,
    growth,
    step,
    highestStep,
    level,
    trialResting,
    lastPractice,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'area_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AreaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('growth')) {
      context.handle(
        _growthMeta,
        growth.isAcceptableOrUnknown(data['growth']!, _growthMeta),
      );
    } else if (isInserting) {
      context.missing(_growthMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('highest_step')) {
      context.handle(
        _highestStepMeta,
        highestStep.isAcceptableOrUnknown(
          data['highest_step']!,
          _highestStepMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_highestStepMeta);
    }
    if (data.containsKey('trial_resting')) {
      context.handle(
        _trialRestingMeta,
        trialResting.isAcceptableOrUnknown(
          data['trial_resting']!,
          _trialRestingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trialRestingMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {area};
  @override
  AreaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AreaRow(
      area: $AreaRowsTable.$converterarea.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}area'],
        )!,
      ),
      growth: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}growth'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      highestStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highest_step'],
      )!,
      level: $AreaRowsTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}level'],
        )!,
      ),
      trialResting: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}trial_resting'],
      )!,
      lastPractice: $AreaRowsTable.$converterlastPracticen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_practice'],
        ),
      ),
    );
  }

  @override
  $AreaRowsTable createAlias(String alias) {
    return $AreaRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Area, String> $converterarea = const _AreaConverter();
  static JsonTypeConverter2<Level, String, String> $converterlevel =
      const EnumNameConverter<Level>(Level.values);
  static TypeConverter<Day, String> $converterlastPractice =
      const _DayConverter();
  static TypeConverter<Day?, String?> $converterlastPracticen =
      NullAwareTypeConverter.wrap($converterlastPractice);
}

class AreaRow extends DataClass implements Insertable<AreaRow> {
  final Area area;
  final double growth;
  final int step;
  final int highestStep;
  final Level level;
  final bool trialResting;
  final Day? lastPractice;
  const AreaRow({
    required this.area,
    required this.growth,
    required this.step,
    required this.highestStep,
    required this.level,
    required this.trialResting,
    this.lastPractice,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['area'] = Variable<String>($AreaRowsTable.$converterarea.toSql(area));
    }
    map['growth'] = Variable<double>(growth);
    map['step'] = Variable<int>(step);
    map['highest_step'] = Variable<int>(highestStep);
    {
      map['level'] = Variable<String>(
        $AreaRowsTable.$converterlevel.toSql(level),
      );
    }
    map['trial_resting'] = Variable<bool>(trialResting);
    if (!nullToAbsent || lastPractice != null) {
      map['last_practice'] = Variable<String>(
        $AreaRowsTable.$converterlastPracticen.toSql(lastPractice),
      );
    }
    return map;
  }

  AreaRowsCompanion toCompanion(bool nullToAbsent) {
    return AreaRowsCompanion(
      area: Value(area),
      growth: Value(growth),
      step: Value(step),
      highestStep: Value(highestStep),
      level: Value(level),
      trialResting: Value(trialResting),
      lastPractice: lastPractice == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPractice),
    );
  }

  factory AreaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AreaRow(
      area: serializer.fromJson<Area>(json['area']),
      growth: serializer.fromJson<double>(json['growth']),
      step: serializer.fromJson<int>(json['step']),
      highestStep: serializer.fromJson<int>(json['highestStep']),
      level: $AreaRowsTable.$converterlevel.fromJson(
        serializer.fromJson<String>(json['level']),
      ),
      trialResting: serializer.fromJson<bool>(json['trialResting']),
      lastPractice: serializer.fromJson<Day?>(json['lastPractice']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'area': serializer.toJson<Area>(area),
      'growth': serializer.toJson<double>(growth),
      'step': serializer.toJson<int>(step),
      'highestStep': serializer.toJson<int>(highestStep),
      'level': serializer.toJson<String>(
        $AreaRowsTable.$converterlevel.toJson(level),
      ),
      'trialResting': serializer.toJson<bool>(trialResting),
      'lastPractice': serializer.toJson<Day?>(lastPractice),
    };
  }

  AreaRow copyWith({
    Area? area,
    double? growth,
    int? step,
    int? highestStep,
    Level? level,
    bool? trialResting,
    Value<Day?> lastPractice = const Value.absent(),
  }) => AreaRow(
    area: area ?? this.area,
    growth: growth ?? this.growth,
    step: step ?? this.step,
    highestStep: highestStep ?? this.highestStep,
    level: level ?? this.level,
    trialResting: trialResting ?? this.trialResting,
    lastPractice: lastPractice.present ? lastPractice.value : this.lastPractice,
  );
  AreaRow copyWithCompanion(AreaRowsCompanion data) {
    return AreaRow(
      area: data.area.present ? data.area.value : this.area,
      growth: data.growth.present ? data.growth.value : this.growth,
      step: data.step.present ? data.step.value : this.step,
      highestStep: data.highestStep.present
          ? data.highestStep.value
          : this.highestStep,
      level: data.level.present ? data.level.value : this.level,
      trialResting: data.trialResting.present
          ? data.trialResting.value
          : this.trialResting,
      lastPractice: data.lastPractice.present
          ? data.lastPractice.value
          : this.lastPractice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AreaRow(')
          ..write('area: $area, ')
          ..write('growth: $growth, ')
          ..write('step: $step, ')
          ..write('highestStep: $highestStep, ')
          ..write('level: $level, ')
          ..write('trialResting: $trialResting, ')
          ..write('lastPractice: $lastPractice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    area,
    growth,
    step,
    highestStep,
    level,
    trialResting,
    lastPractice,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AreaRow &&
          other.area == this.area &&
          other.growth == this.growth &&
          other.step == this.step &&
          other.highestStep == this.highestStep &&
          other.level == this.level &&
          other.trialResting == this.trialResting &&
          other.lastPractice == this.lastPractice);
}

class AreaRowsCompanion extends UpdateCompanion<AreaRow> {
  final Value<Area> area;
  final Value<double> growth;
  final Value<int> step;
  final Value<int> highestStep;
  final Value<Level> level;
  final Value<bool> trialResting;
  final Value<Day?> lastPractice;
  final Value<int> rowid;
  const AreaRowsCompanion({
    this.area = const Value.absent(),
    this.growth = const Value.absent(),
    this.step = const Value.absent(),
    this.highestStep = const Value.absent(),
    this.level = const Value.absent(),
    this.trialResting = const Value.absent(),
    this.lastPractice = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AreaRowsCompanion.insert({
    required Area area,
    required double growth,
    required int step,
    required int highestStep,
    required Level level,
    required bool trialResting,
    this.lastPractice = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : area = Value(area),
       growth = Value(growth),
       step = Value(step),
       highestStep = Value(highestStep),
       level = Value(level),
       trialResting = Value(trialResting);
  static Insertable<AreaRow> custom({
    Expression<String>? area,
    Expression<double>? growth,
    Expression<int>? step,
    Expression<int>? highestStep,
    Expression<String>? level,
    Expression<bool>? trialResting,
    Expression<String>? lastPractice,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (area != null) 'area': area,
      if (growth != null) 'growth': growth,
      if (step != null) 'step': step,
      if (highestStep != null) 'highest_step': highestStep,
      if (level != null) 'level': level,
      if (trialResting != null) 'trial_resting': trialResting,
      if (lastPractice != null) 'last_practice': lastPractice,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AreaRowsCompanion copyWith({
    Value<Area>? area,
    Value<double>? growth,
    Value<int>? step,
    Value<int>? highestStep,
    Value<Level>? level,
    Value<bool>? trialResting,
    Value<Day?>? lastPractice,
    Value<int>? rowid,
  }) {
    return AreaRowsCompanion(
      area: area ?? this.area,
      growth: growth ?? this.growth,
      step: step ?? this.step,
      highestStep: highestStep ?? this.highestStep,
      level: level ?? this.level,
      trialResting: trialResting ?? this.trialResting,
      lastPractice: lastPractice ?? this.lastPractice,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (area.present) {
      map['area'] = Variable<String>(
        $AreaRowsTable.$converterarea.toSql(area.value),
      );
    }
    if (growth.present) {
      map['growth'] = Variable<double>(growth.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (highestStep.present) {
      map['highest_step'] = Variable<int>(highestStep.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(
        $AreaRowsTable.$converterlevel.toSql(level.value),
      );
    }
    if (trialResting.present) {
      map['trial_resting'] = Variable<bool>(trialResting.value);
    }
    if (lastPractice.present) {
      map['last_practice'] = Variable<String>(
        $AreaRowsTable.$converterlastPracticen.toSql(lastPractice.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AreaRowsCompanion(')
          ..write('area: $area, ')
          ..write('growth: $growth, ')
          ..write('step: $step, ')
          ..write('highestStep: $highestStep, ')
          ..write('level: $level, ')
          ..write('trialResting: $trialResting, ')
          ..write('lastPractice: $lastPractice, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PuzzleRowsTable extends PuzzleRows
    with TableInfo<$PuzzleRowsTable, PuzzleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PuzzleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _puzzleMeta = const VerificationMeta('puzzle');
  @override
  late final GeneratedColumn<String> puzzle = GeneratedColumn<String>(
    'puzzle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestScoreMeta = const VerificationMeta(
    'bestScore',
  );
  @override
  late final GeneratedColumn<double> bestScore = GeneratedColumn<double>(
    'best_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [puzzle, bestScore];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'puzzle_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PuzzleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('puzzle')) {
      context.handle(
        _puzzleMeta,
        puzzle.isAcceptableOrUnknown(data['puzzle']!, _puzzleMeta),
      );
    } else if (isInserting) {
      context.missing(_puzzleMeta);
    }
    if (data.containsKey('best_score')) {
      context.handle(
        _bestScoreMeta,
        bestScore.isAcceptableOrUnknown(data['best_score']!, _bestScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_bestScoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {puzzle};
  @override
  PuzzleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PuzzleRow(
      puzzle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}puzzle'],
      )!,
      bestScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}best_score'],
      )!,
    );
  }

  @override
  $PuzzleRowsTable createAlias(String alias) {
    return $PuzzleRowsTable(attachedDatabase, alias);
  }
}

class PuzzleRow extends DataClass implements Insertable<PuzzleRow> {
  final String puzzle;
  final double bestScore;
  const PuzzleRow({required this.puzzle, required this.bestScore});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['puzzle'] = Variable<String>(puzzle);
    map['best_score'] = Variable<double>(bestScore);
    return map;
  }

  PuzzleRowsCompanion toCompanion(bool nullToAbsent) {
    return PuzzleRowsCompanion(
      puzzle: Value(puzzle),
      bestScore: Value(bestScore),
    );
  }

  factory PuzzleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PuzzleRow(
      puzzle: serializer.fromJson<String>(json['puzzle']),
      bestScore: serializer.fromJson<double>(json['bestScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'puzzle': serializer.toJson<String>(puzzle),
      'bestScore': serializer.toJson<double>(bestScore),
    };
  }

  PuzzleRow copyWith({String? puzzle, double? bestScore}) => PuzzleRow(
    puzzle: puzzle ?? this.puzzle,
    bestScore: bestScore ?? this.bestScore,
  );
  PuzzleRow copyWithCompanion(PuzzleRowsCompanion data) {
    return PuzzleRow(
      puzzle: data.puzzle.present ? data.puzzle.value : this.puzzle,
      bestScore: data.bestScore.present ? data.bestScore.value : this.bestScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PuzzleRow(')
          ..write('puzzle: $puzzle, ')
          ..write('bestScore: $bestScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(puzzle, bestScore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PuzzleRow &&
          other.puzzle == this.puzzle &&
          other.bestScore == this.bestScore);
}

class PuzzleRowsCompanion extends UpdateCompanion<PuzzleRow> {
  final Value<String> puzzle;
  final Value<double> bestScore;
  final Value<int> rowid;
  const PuzzleRowsCompanion({
    this.puzzle = const Value.absent(),
    this.bestScore = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PuzzleRowsCompanion.insert({
    required String puzzle,
    required double bestScore,
    this.rowid = const Value.absent(),
  }) : puzzle = Value(puzzle),
       bestScore = Value(bestScore);
  static Insertable<PuzzleRow> custom({
    Expression<String>? puzzle,
    Expression<double>? bestScore,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (puzzle != null) 'puzzle': puzzle,
      if (bestScore != null) 'best_score': bestScore,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PuzzleRowsCompanion copyWith({
    Value<String>? puzzle,
    Value<double>? bestScore,
    Value<int>? rowid,
  }) {
    return PuzzleRowsCompanion(
      puzzle: puzzle ?? this.puzzle,
      bestScore: bestScore ?? this.bestScore,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (puzzle.present) {
      map['puzzle'] = Variable<String>(puzzle.value);
    }
    if (bestScore.present) {
      map['best_score'] = Variable<double>(bestScore.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PuzzleRowsCompanion(')
          ..write('puzzle: $puzzle, ')
          ..write('bestScore: $bestScore, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PuzzleStepRowsTable extends PuzzleStepRows
    with TableInfo<$PuzzleStepRowsTable, PuzzleStepRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PuzzleStepRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _puzzleMeta = const VerificationMeta('puzzle');
  @override
  late final GeneratedColumn<String> puzzle = GeneratedColumn<String>(
    'puzzle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [puzzle, step];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'puzzle_step_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PuzzleStepRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('puzzle')) {
      context.handle(
        _puzzleMeta,
        puzzle.isAcceptableOrUnknown(data['puzzle']!, _puzzleMeta),
      );
    } else if (isInserting) {
      context.missing(_puzzleMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {puzzle};
  @override
  PuzzleStepRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PuzzleStepRow(
      puzzle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}puzzle'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
    );
  }

  @override
  $PuzzleStepRowsTable createAlias(String alias) {
    return $PuzzleStepRowsTable(attachedDatabase, alias);
  }
}

class PuzzleStepRow extends DataClass implements Insertable<PuzzleStepRow> {
  final String puzzle;
  final int step;
  const PuzzleStepRow({required this.puzzle, required this.step});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['puzzle'] = Variable<String>(puzzle);
    map['step'] = Variable<int>(step);
    return map;
  }

  PuzzleStepRowsCompanion toCompanion(bool nullToAbsent) {
    return PuzzleStepRowsCompanion(puzzle: Value(puzzle), step: Value(step));
  }

  factory PuzzleStepRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PuzzleStepRow(
      puzzle: serializer.fromJson<String>(json['puzzle']),
      step: serializer.fromJson<int>(json['step']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'puzzle': serializer.toJson<String>(puzzle),
      'step': serializer.toJson<int>(step),
    };
  }

  PuzzleStepRow copyWith({String? puzzle, int? step}) =>
      PuzzleStepRow(puzzle: puzzle ?? this.puzzle, step: step ?? this.step);
  PuzzleStepRow copyWithCompanion(PuzzleStepRowsCompanion data) {
    return PuzzleStepRow(
      puzzle: data.puzzle.present ? data.puzzle.value : this.puzzle,
      step: data.step.present ? data.step.value : this.step,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PuzzleStepRow(')
          ..write('puzzle: $puzzle, ')
          ..write('step: $step')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(puzzle, step);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PuzzleStepRow &&
          other.puzzle == this.puzzle &&
          other.step == this.step);
}

class PuzzleStepRowsCompanion extends UpdateCompanion<PuzzleStepRow> {
  final Value<String> puzzle;
  final Value<int> step;
  final Value<int> rowid;
  const PuzzleStepRowsCompanion({
    this.puzzle = const Value.absent(),
    this.step = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PuzzleStepRowsCompanion.insert({
    required String puzzle,
    required int step,
    this.rowid = const Value.absent(),
  }) : puzzle = Value(puzzle),
       step = Value(step);
  static Insertable<PuzzleStepRow> custom({
    Expression<String>? puzzle,
    Expression<int>? step,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (puzzle != null) 'puzzle': puzzle,
      if (step != null) 'step': step,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PuzzleStepRowsCompanion copyWith({
    Value<String>? puzzle,
    Value<int>? step,
    Value<int>? rowid,
  }) {
    return PuzzleStepRowsCompanion(
      puzzle: puzzle ?? this.puzzle,
      step: step ?? this.step,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (puzzle.present) {
      map['puzzle'] = Variable<String>(puzzle.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PuzzleStepRowsCompanion(')
          ..write('puzzle: $puzzle, ')
          ..write('step: $step, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreakRowsTable extends StreakRows
    with TableInfo<$StreakRowsTable, StreakRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreakRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _currentMeta = const VerificationMeta(
    'current',
  );
  @override
  late final GeneratedColumn<int> current = GeneratedColumn<int>(
    'current',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestMeta = const VerificationMeta('best');
  @override
  late final GeneratedColumn<int> best = GeneratedColumn<int>(
    'best',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> last =
      GeneratedColumn<String>(
        'last',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($StreakRowsTable.$converterlastn);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> rest =
      GeneratedColumn<String>(
        'rest',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($StreakRowsTable.$converterrestn);
  @override
  List<GeneratedColumn> get $columns => [id, current, best, last, rest];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streak_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<StreakRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current')) {
      context.handle(
        _currentMeta,
        current.isAcceptableOrUnknown(data['current']!, _currentMeta),
      );
    } else if (isInserting) {
      context.missing(_currentMeta);
    }
    if (data.containsKey('best')) {
      context.handle(
        _bestMeta,
        best.isAcceptableOrUnknown(data['best']!, _bestMeta),
      );
    } else if (isInserting) {
      context.missing(_bestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StreakRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreakRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      current: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current'],
      )!,
      best: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best'],
      )!,
      last: $StreakRowsTable.$converterlastn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last'],
        ),
      ),
      rest: $StreakRowsTable.$converterrestn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rest'],
        ),
      ),
    );
  }

  @override
  $StreakRowsTable createAlias(String alias) {
    return $StreakRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterlast = const _DayConverter();
  static TypeConverter<Day?, String?> $converterlastn =
      NullAwareTypeConverter.wrap($converterlast);
  static TypeConverter<Day, String> $converterrest = const _DayConverter();
  static TypeConverter<Day?, String?> $converterrestn =
      NullAwareTypeConverter.wrap($converterrest);
}

class StreakRow extends DataClass implements Insertable<StreakRow> {
  final int id;
  final int current;
  final int best;
  final Day? last;
  final Day? rest;
  const StreakRow({
    required this.id,
    required this.current,
    required this.best,
    this.last,
    this.rest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current'] = Variable<int>(current);
    map['best'] = Variable<int>(best);
    if (!nullToAbsent || last != null) {
      map['last'] = Variable<String>(
        $StreakRowsTable.$converterlastn.toSql(last),
      );
    }
    if (!nullToAbsent || rest != null) {
      map['rest'] = Variable<String>(
        $StreakRowsTable.$converterrestn.toSql(rest),
      );
    }
    return map;
  }

  StreakRowsCompanion toCompanion(bool nullToAbsent) {
    return StreakRowsCompanion(
      id: Value(id),
      current: Value(current),
      best: Value(best),
      last: last == null && nullToAbsent ? const Value.absent() : Value(last),
      rest: rest == null && nullToAbsent ? const Value.absent() : Value(rest),
    );
  }

  factory StreakRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreakRow(
      id: serializer.fromJson<int>(json['id']),
      current: serializer.fromJson<int>(json['current']),
      best: serializer.fromJson<int>(json['best']),
      last: serializer.fromJson<Day?>(json['last']),
      rest: serializer.fromJson<Day?>(json['rest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'current': serializer.toJson<int>(current),
      'best': serializer.toJson<int>(best),
      'last': serializer.toJson<Day?>(last),
      'rest': serializer.toJson<Day?>(rest),
    };
  }

  StreakRow copyWith({
    int? id,
    int? current,
    int? best,
    Value<Day?> last = const Value.absent(),
    Value<Day?> rest = const Value.absent(),
  }) => StreakRow(
    id: id ?? this.id,
    current: current ?? this.current,
    best: best ?? this.best,
    last: last.present ? last.value : this.last,
    rest: rest.present ? rest.value : this.rest,
  );
  StreakRow copyWithCompanion(StreakRowsCompanion data) {
    return StreakRow(
      id: data.id.present ? data.id.value : this.id,
      current: data.current.present ? data.current.value : this.current,
      best: data.best.present ? data.best.value : this.best,
      last: data.last.present ? data.last.value : this.last,
      rest: data.rest.present ? data.rest.value : this.rest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreakRow(')
          ..write('id: $id, ')
          ..write('current: $current, ')
          ..write('best: $best, ')
          ..write('last: $last, ')
          ..write('rest: $rest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, current, best, last, rest);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreakRow &&
          other.id == this.id &&
          other.current == this.current &&
          other.best == this.best &&
          other.last == this.last &&
          other.rest == this.rest);
}

class StreakRowsCompanion extends UpdateCompanion<StreakRow> {
  final Value<int> id;
  final Value<int> current;
  final Value<int> best;
  final Value<Day?> last;
  final Value<Day?> rest;
  const StreakRowsCompanion({
    this.id = const Value.absent(),
    this.current = const Value.absent(),
    this.best = const Value.absent(),
    this.last = const Value.absent(),
    this.rest = const Value.absent(),
  });
  StreakRowsCompanion.insert({
    this.id = const Value.absent(),
    required int current,
    required int best,
    this.last = const Value.absent(),
    this.rest = const Value.absent(),
  }) : current = Value(current),
       best = Value(best);
  static Insertable<StreakRow> custom({
    Expression<int>? id,
    Expression<int>? current,
    Expression<int>? best,
    Expression<String>? last,
    Expression<String>? rest,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (current != null) 'current': current,
      if (best != null) 'best': best,
      if (last != null) 'last': last,
      if (rest != null) 'rest': rest,
    });
  }

  StreakRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? current,
    Value<int>? best,
    Value<Day?>? last,
    Value<Day?>? rest,
  }) {
    return StreakRowsCompanion(
      id: id ?? this.id,
      current: current ?? this.current,
      best: best ?? this.best,
      last: last ?? this.last,
      rest: rest ?? this.rest,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (current.present) {
      map['current'] = Variable<int>(current.value);
    }
    if (best.present) {
      map['best'] = Variable<int>(best.value);
    }
    if (last.present) {
      map['last'] = Variable<String>(
        $StreakRowsTable.$converterlastn.toSql(last.value),
      );
    }
    if (rest.present) {
      map['rest'] = Variable<String>(
        $StreakRowsTable.$converterrestn.toSql(rest.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreakRowsCompanion(')
          ..write('id: $id, ')
          ..write('current: $current, ')
          ..write('best: $best, ')
          ..write('last: $last, ')
          ..write('rest: $rest')
          ..write(')'))
        .toString();
  }
}

class $BadgeRowsTable extends BadgeRows
    with TableInfo<$BadgeRowsTable, BadgeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BadgeRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _badgeMeta = const VerificationMeta('badge');
  @override
  late final GeneratedColumn<String> badge = GeneratedColumn<String>(
    'badge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($BadgeRowsTable.$converterday);
  @override
  List<GeneratedColumn> get $columns => [badge, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'badge_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<BadgeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('badge')) {
      context.handle(
        _badgeMeta,
        badge.isAcceptableOrUnknown(data['badge']!, _badgeMeta),
      );
    } else if (isInserting) {
      context.missing(_badgeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {badge};
  @override
  BadgeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BadgeRow(
      badge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}badge'],
      )!,
      day: $BadgeRowsTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
    );
  }

  @override
  $BadgeRowsTable createAlias(String alias) {
    return $BadgeRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterday = const _DayConverter();
}

class BadgeRow extends DataClass implements Insertable<BadgeRow> {
  final String badge;
  final Day day;
  const BadgeRow({required this.badge, required this.day});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['badge'] = Variable<String>(badge);
    {
      map['day'] = Variable<String>($BadgeRowsTable.$converterday.toSql(day));
    }
    return map;
  }

  BadgeRowsCompanion toCompanion(bool nullToAbsent) {
    return BadgeRowsCompanion(badge: Value(badge), day: Value(day));
  }

  factory BadgeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BadgeRow(
      badge: serializer.fromJson<String>(json['badge']),
      day: serializer.fromJson<Day>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'badge': serializer.toJson<String>(badge),
      'day': serializer.toJson<Day>(day),
    };
  }

  BadgeRow copyWith({String? badge, Day? day}) =>
      BadgeRow(badge: badge ?? this.badge, day: day ?? this.day);
  BadgeRow copyWithCompanion(BadgeRowsCompanion data) {
    return BadgeRow(
      badge: data.badge.present ? data.badge.value : this.badge,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BadgeRow(')
          ..write('badge: $badge, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(badge, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BadgeRow && other.badge == this.badge && other.day == this.day);
}

class BadgeRowsCompanion extends UpdateCompanion<BadgeRow> {
  final Value<String> badge;
  final Value<Day> day;
  final Value<int> rowid;
  const BadgeRowsCompanion({
    this.badge = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BadgeRowsCompanion.insert({
    required String badge,
    required Day day,
    this.rowid = const Value.absent(),
  }) : badge = Value(badge),
       day = Value(day);
  static Insertable<BadgeRow> custom({
    Expression<String>? badge,
    Expression<String>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (badge != null) 'badge': badge,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BadgeRowsCompanion copyWith({
    Value<String>? badge,
    Value<Day>? day,
    Value<int>? rowid,
  }) {
    return BadgeRowsCompanion(
      badge: badge ?? this.badge,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (badge.present) {
      map['badge'] = Variable<String>(badge.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $BadgeRowsTable.$converterday.toSql(day.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BadgeRowsCompanion(')
          ..write('badge: $badge, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClassicRoundRowsTable extends ClassicRoundRows
    with TableInfo<$ClassicRoundRowsTable, ClassicRoundRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassicRoundRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($ClassicRoundRowsTable.$converterday);
  static const VerificationMeta _ofDayMeta = const VerificationMeta('ofDay');
  @override
  late final GeneratedColumn<bool> ofDay = GeneratedColumn<bool>(
    'of_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("of_day" IN (0, 1))',
    ),
  );
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Level, String> level =
      GeneratedColumn<String>(
        'level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Level>($ClassicRoundRowsTable.$converterlevel);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rightCountMeta = const VerificationMeta(
    'rightCount',
  );
  @override
  late final GeneratedColumn<int> rightCount = GeneratedColumn<int>(
    'right_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongCountMeta = const VerificationMeta(
    'wrongCount',
  );
  @override
  late final GeneratedColumn<int> wrongCount = GeneratedColumn<int>(
    'wrong_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    ofDay,
    exercise,
    level,
    score,
    rightCount,
    wrongCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'classic_round_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassicRoundRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('of_day')) {
      context.handle(
        _ofDayMeta,
        ofDay.isAcceptableOrUnknown(data['of_day']!, _ofDayMeta),
      );
    } else if (isInserting) {
      context.missing(_ofDayMeta);
    }
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('right_count')) {
      context.handle(
        _rightCountMeta,
        rightCount.isAcceptableOrUnknown(data['right_count']!, _rightCountMeta),
      );
    } else if (isInserting) {
      context.missing(_rightCountMeta);
    }
    if (data.containsKey('wrong_count')) {
      context.handle(
        _wrongCountMeta,
        wrongCount.isAcceptableOrUnknown(data['wrong_count']!, _wrongCountMeta),
      );
    } else if (isInserting) {
      context.missing(_wrongCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClassicRoundRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassicRoundRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      day: $ClassicRoundRowsTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      ofDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}of_day'],
      )!,
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
      level: $ClassicRoundRowsTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}level'],
        )!,
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      rightCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_count'],
      )!,
      wrongCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong_count'],
      )!,
    );
  }

  @override
  $ClassicRoundRowsTable createAlias(String alias) {
    return $ClassicRoundRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterday = const _DayConverter();
  static JsonTypeConverter2<Level, String, String> $converterlevel =
      const EnumNameConverter<Level>(Level.values);
}

class ClassicRoundRow extends DataClass implements Insertable<ClassicRoundRow> {
  final int id;
  final Day day;

  /// Whether it was one of the four rounds of its day.
  final bool ofDay;

  /// The [Exercise.key], such as `balls`.
  final String exercise;
  final Level level;
  final int score;
  final int rightCount;
  final int wrongCount;
  const ClassicRoundRow({
    required this.id,
    required this.day,
    required this.ofDay,
    required this.exercise,
    required this.level,
    required this.score,
    required this.rightCount,
    required this.wrongCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['day'] = Variable<String>(
        $ClassicRoundRowsTable.$converterday.toSql(day),
      );
    }
    map['of_day'] = Variable<bool>(ofDay);
    map['exercise'] = Variable<String>(exercise);
    {
      map['level'] = Variable<String>(
        $ClassicRoundRowsTable.$converterlevel.toSql(level),
      );
    }
    map['score'] = Variable<int>(score);
    map['right_count'] = Variable<int>(rightCount);
    map['wrong_count'] = Variable<int>(wrongCount);
    return map;
  }

  ClassicRoundRowsCompanion toCompanion(bool nullToAbsent) {
    return ClassicRoundRowsCompanion(
      id: Value(id),
      day: Value(day),
      ofDay: Value(ofDay),
      exercise: Value(exercise),
      level: Value(level),
      score: Value(score),
      rightCount: Value(rightCount),
      wrongCount: Value(wrongCount),
    );
  }

  factory ClassicRoundRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassicRoundRow(
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<Day>(json['day']),
      ofDay: serializer.fromJson<bool>(json['ofDay']),
      exercise: serializer.fromJson<String>(json['exercise']),
      level: $ClassicRoundRowsTable.$converterlevel.fromJson(
        serializer.fromJson<String>(json['level']),
      ),
      score: serializer.fromJson<int>(json['score']),
      rightCount: serializer.fromJson<int>(json['rightCount']),
      wrongCount: serializer.fromJson<int>(json['wrongCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<Day>(day),
      'ofDay': serializer.toJson<bool>(ofDay),
      'exercise': serializer.toJson<String>(exercise),
      'level': serializer.toJson<String>(
        $ClassicRoundRowsTable.$converterlevel.toJson(level),
      ),
      'score': serializer.toJson<int>(score),
      'rightCount': serializer.toJson<int>(rightCount),
      'wrongCount': serializer.toJson<int>(wrongCount),
    };
  }

  ClassicRoundRow copyWith({
    int? id,
    Day? day,
    bool? ofDay,
    String? exercise,
    Level? level,
    int? score,
    int? rightCount,
    int? wrongCount,
  }) => ClassicRoundRow(
    id: id ?? this.id,
    day: day ?? this.day,
    ofDay: ofDay ?? this.ofDay,
    exercise: exercise ?? this.exercise,
    level: level ?? this.level,
    score: score ?? this.score,
    rightCount: rightCount ?? this.rightCount,
    wrongCount: wrongCount ?? this.wrongCount,
  );
  ClassicRoundRow copyWithCompanion(ClassicRoundRowsCompanion data) {
    return ClassicRoundRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      ofDay: data.ofDay.present ? data.ofDay.value : this.ofDay,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      level: data.level.present ? data.level.value : this.level,
      score: data.score.present ? data.score.value : this.score,
      rightCount: data.rightCount.present
          ? data.rightCount.value
          : this.rightCount,
      wrongCount: data.wrongCount.present
          ? data.wrongCount.value
          : this.wrongCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassicRoundRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('ofDay: $ofDay, ')
          ..write('exercise: $exercise, ')
          ..write('level: $level, ')
          ..write('score: $score, ')
          ..write('rightCount: $rightCount, ')
          ..write('wrongCount: $wrongCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    day,
    ofDay,
    exercise,
    level,
    score,
    rightCount,
    wrongCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassicRoundRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.ofDay == this.ofDay &&
          other.exercise == this.exercise &&
          other.level == this.level &&
          other.score == this.score &&
          other.rightCount == this.rightCount &&
          other.wrongCount == this.wrongCount);
}

class ClassicRoundRowsCompanion extends UpdateCompanion<ClassicRoundRow> {
  final Value<int> id;
  final Value<Day> day;
  final Value<bool> ofDay;
  final Value<String> exercise;
  final Value<Level> level;
  final Value<int> score;
  final Value<int> rightCount;
  final Value<int> wrongCount;
  const ClassicRoundRowsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.ofDay = const Value.absent(),
    this.exercise = const Value.absent(),
    this.level = const Value.absent(),
    this.score = const Value.absent(),
    this.rightCount = const Value.absent(),
    this.wrongCount = const Value.absent(),
  });
  ClassicRoundRowsCompanion.insert({
    this.id = const Value.absent(),
    required Day day,
    required bool ofDay,
    required String exercise,
    required Level level,
    required int score,
    required int rightCount,
    required int wrongCount,
  }) : day = Value(day),
       ofDay = Value(ofDay),
       exercise = Value(exercise),
       level = Value(level),
       score = Value(score),
       rightCount = Value(rightCount),
       wrongCount = Value(wrongCount);
  static Insertable<ClassicRoundRow> custom({
    Expression<int>? id,
    Expression<String>? day,
    Expression<bool>? ofDay,
    Expression<String>? exercise,
    Expression<String>? level,
    Expression<int>? score,
    Expression<int>? rightCount,
    Expression<int>? wrongCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (ofDay != null) 'of_day': ofDay,
      if (exercise != null) 'exercise': exercise,
      if (level != null) 'level': level,
      if (score != null) 'score': score,
      if (rightCount != null) 'right_count': rightCount,
      if (wrongCount != null) 'wrong_count': wrongCount,
    });
  }

  ClassicRoundRowsCompanion copyWith({
    Value<int>? id,
    Value<Day>? day,
    Value<bool>? ofDay,
    Value<String>? exercise,
    Value<Level>? level,
    Value<int>? score,
    Value<int>? rightCount,
    Value<int>? wrongCount,
  }) {
    return ClassicRoundRowsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      ofDay: ofDay ?? this.ofDay,
      exercise: exercise ?? this.exercise,
      level: level ?? this.level,
      score: score ?? this.score,
      rightCount: rightCount ?? this.rightCount,
      wrongCount: wrongCount ?? this.wrongCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $ClassicRoundRowsTable.$converterday.toSql(day.value),
      );
    }
    if (ofDay.present) {
      map['of_day'] = Variable<bool>(ofDay.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(
        $ClassicRoundRowsTable.$converterlevel.toSql(level.value),
      );
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (rightCount.present) {
      map['right_count'] = Variable<int>(rightCount.value);
    }
    if (wrongCount.present) {
      map['wrong_count'] = Variable<int>(wrongCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassicRoundRowsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('ofDay: $ofDay, ')
          ..write('exercise: $exercise, ')
          ..write('level: $level, ')
          ..write('score: $score, ')
          ..write('rightCount: $rightCount, ')
          ..write('wrongCount: $wrongCount')
          ..write(')'))
        .toString();
  }
}

class $ClassicLevelRowsTable extends ClassicLevelRows
    with TableInfo<$ClassicLevelRowsTable, ClassicLevelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassicLevelRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Level, String> level =
      GeneratedColumn<String>(
        'level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Level>($ClassicLevelRowsTable.$converterlevel);
  @override
  List<GeneratedColumn> get $columns => [exercise, level];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'classic_level_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassicLevelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exercise};
  @override
  ClassicLevelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassicLevelRow(
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
      level: $ClassicLevelRowsTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}level'],
        )!,
      ),
    );
  }

  @override
  $ClassicLevelRowsTable createAlias(String alias) {
    return $ClassicLevelRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Level, String, String> $converterlevel =
      const EnumNameConverter<Level>(Level.values);
}

class ClassicLevelRow extends DataClass implements Insertable<ClassicLevelRow> {
  final String exercise;
  final Level level;
  const ClassicLevelRow({required this.exercise, required this.level});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise'] = Variable<String>(exercise);
    {
      map['level'] = Variable<String>(
        $ClassicLevelRowsTable.$converterlevel.toSql(level),
      );
    }
    return map;
  }

  ClassicLevelRowsCompanion toCompanion(bool nullToAbsent) {
    return ClassicLevelRowsCompanion(
      exercise: Value(exercise),
      level: Value(level),
    );
  }

  factory ClassicLevelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassicLevelRow(
      exercise: serializer.fromJson<String>(json['exercise']),
      level: $ClassicLevelRowsTable.$converterlevel.fromJson(
        serializer.fromJson<String>(json['level']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exercise': serializer.toJson<String>(exercise),
      'level': serializer.toJson<String>(
        $ClassicLevelRowsTable.$converterlevel.toJson(level),
      ),
    };
  }

  ClassicLevelRow copyWith({String? exercise, Level? level}) => ClassicLevelRow(
    exercise: exercise ?? this.exercise,
    level: level ?? this.level,
  );
  ClassicLevelRow copyWithCompanion(ClassicLevelRowsCompanion data) {
    return ClassicLevelRow(
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      level: data.level.present ? data.level.value : this.level,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassicLevelRow(')
          ..write('exercise: $exercise, ')
          ..write('level: $level')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(exercise, level);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassicLevelRow &&
          other.exercise == this.exercise &&
          other.level == this.level);
}

class ClassicLevelRowsCompanion extends UpdateCompanion<ClassicLevelRow> {
  final Value<String> exercise;
  final Value<Level> level;
  final Value<int> rowid;
  const ClassicLevelRowsCompanion({
    this.exercise = const Value.absent(),
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClassicLevelRowsCompanion.insert({
    required String exercise,
    required Level level,
    this.rowid = const Value.absent(),
  }) : exercise = Value(exercise),
       level = Value(level);
  static Insertable<ClassicLevelRow> custom({
    Expression<String>? exercise,
    Expression<String>? level,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exercise != null) 'exercise': exercise,
      if (level != null) 'level': level,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClassicLevelRowsCompanion copyWith({
    Value<String>? exercise,
    Value<Level>? level,
    Value<int>? rowid,
  }) {
    return ClassicLevelRowsCompanion(
      exercise: exercise ?? this.exercise,
      level: level ?? this.level,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(
        $ClassicLevelRowsTable.$converterlevel.toSql(level.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassicLevelRowsCompanion(')
          ..write('exercise: $exercise, ')
          ..write('level: $level, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClassicSkillRowsTable extends ClassicSkillRows
    with TableInfo<$ClassicSkillRowsTable, ClassicSkillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassicSkillRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillMeta = const VerificationMeta('skill');
  @override
  late final GeneratedColumn<double> skill = GeneratedColumn<double>(
    'skill',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [exercise, skill];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'classic_skill_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassicSkillRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseMeta);
    }
    if (data.containsKey('skill')) {
      context.handle(
        _skillMeta,
        skill.isAcceptableOrUnknown(data['skill']!, _skillMeta),
      );
    } else if (isInserting) {
      context.missing(_skillMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exercise};
  @override
  ClassicSkillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassicSkillRow(
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
      skill: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}skill'],
      )!,
    );
  }

  @override
  $ClassicSkillRowsTable createAlias(String alias) {
    return $ClassicSkillRowsTable(attachedDatabase, alias);
  }
}

class ClassicSkillRow extends DataClass implements Insertable<ClassicSkillRow> {
  final String exercise;
  final double skill;
  const ClassicSkillRow({required this.exercise, required this.skill});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise'] = Variable<String>(exercise);
    map['skill'] = Variable<double>(skill);
    return map;
  }

  ClassicSkillRowsCompanion toCompanion(bool nullToAbsent) {
    return ClassicSkillRowsCompanion(
      exercise: Value(exercise),
      skill: Value(skill),
    );
  }

  factory ClassicSkillRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassicSkillRow(
      exercise: serializer.fromJson<String>(json['exercise']),
      skill: serializer.fromJson<double>(json['skill']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exercise': serializer.toJson<String>(exercise),
      'skill': serializer.toJson<double>(skill),
    };
  }

  ClassicSkillRow copyWith({String? exercise, double? skill}) =>
      ClassicSkillRow(
        exercise: exercise ?? this.exercise,
        skill: skill ?? this.skill,
      );
  ClassicSkillRow copyWithCompanion(ClassicSkillRowsCompanion data) {
    return ClassicSkillRow(
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      skill: data.skill.present ? data.skill.value : this.skill,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassicSkillRow(')
          ..write('exercise: $exercise, ')
          ..write('skill: $skill')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(exercise, skill);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassicSkillRow &&
          other.exercise == this.exercise &&
          other.skill == this.skill);
}

class ClassicSkillRowsCompanion extends UpdateCompanion<ClassicSkillRow> {
  final Value<String> exercise;
  final Value<double> skill;
  final Value<int> rowid;
  const ClassicSkillRowsCompanion({
    this.exercise = const Value.absent(),
    this.skill = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClassicSkillRowsCompanion.insert({
    required String exercise,
    required double skill,
    this.rowid = const Value.absent(),
  }) : exercise = Value(exercise),
       skill = Value(skill);
  static Insertable<ClassicSkillRow> custom({
    Expression<String>? exercise,
    Expression<double>? skill,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exercise != null) 'exercise': exercise,
      if (skill != null) 'skill': skill,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClassicSkillRowsCompanion copyWith({
    Value<String>? exercise,
    Value<double>? skill,
    Value<int>? rowid,
  }) {
    return ClassicSkillRowsCompanion(
      exercise: exercise ?? this.exercise,
      skill: skill ?? this.skill,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (skill.present) {
      map['skill'] = Variable<double>(skill.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassicSkillRowsCompanion(')
          ..write('exercise: $exercise, ')
          ..write('skill: $skill, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClassicSwapRowsTable extends ClassicSwapRows
    with TableInfo<$ClassicSwapRowsTable, ClassicSwapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClassicSwapRowsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($ClassicSwapRowsTable.$converterday);
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, exercise];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'classic_swap_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassicSwapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  ClassicSwapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassicSwapRow(
      day: $ClassicSwapRowsTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
    );
  }

  @override
  $ClassicSwapRowsTable createAlias(String alias) {
    return $ClassicSwapRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterday = const _DayConverter();
}

class ClassicSwapRow extends DataClass implements Insertable<ClassicSwapRow> {
  final Day day;
  final String exercise;
  const ClassicSwapRow({required this.day, required this.exercise});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['day'] = Variable<String>(
        $ClassicSwapRowsTable.$converterday.toSql(day),
      );
    }
    map['exercise'] = Variable<String>(exercise);
    return map;
  }

  ClassicSwapRowsCompanion toCompanion(bool nullToAbsent) {
    return ClassicSwapRowsCompanion(day: Value(day), exercise: Value(exercise));
  }

  factory ClassicSwapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassicSwapRow(
      day: serializer.fromJson<Day>(json['day']),
      exercise: serializer.fromJson<String>(json['exercise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<Day>(day),
      'exercise': serializer.toJson<String>(exercise),
    };
  }

  ClassicSwapRow copyWith({Day? day, String? exercise}) =>
      ClassicSwapRow(day: day ?? this.day, exercise: exercise ?? this.exercise);
  ClassicSwapRow copyWithCompanion(ClassicSwapRowsCompanion data) {
    return ClassicSwapRow(
      day: data.day.present ? data.day.value : this.day,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassicSwapRow(')
          ..write('day: $day, ')
          ..write('exercise: $exercise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, exercise);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassicSwapRow &&
          other.day == this.day &&
          other.exercise == this.exercise);
}

class ClassicSwapRowsCompanion extends UpdateCompanion<ClassicSwapRow> {
  final Value<Day> day;
  final Value<String> exercise;
  final Value<int> rowid;
  const ClassicSwapRowsCompanion({
    this.day = const Value.absent(),
    this.exercise = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClassicSwapRowsCompanion.insert({
    required Day day,
    required String exercise,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       exercise = Value(exercise);
  static Insertable<ClassicSwapRow> custom({
    Expression<String>? day,
    Expression<String>? exercise,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (exercise != null) 'exercise': exercise,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClassicSwapRowsCompanion copyWith({
    Value<Day>? day,
    Value<String>? exercise,
    Value<int>? rowid,
  }) {
    return ClassicSwapRowsCompanion(
      day: day ?? this.day,
      exercise: exercise ?? this.exercise,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(
        $ClassicSwapRowsTable.$converterday.toSql(day.value),
      );
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClassicSwapRowsCompanion(')
          ..write('day: $day, ')
          ..write('exercise: $exercise, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedValuesTable extends SavedValues
    with TableInfo<$SavedValuesTable, SavedValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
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
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  SavedValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedValue(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SavedValuesTable createAlias(String alias) {
    return $SavedValuesTable(attachedDatabase, alias);
  }
}

class SavedValue extends DataClass implements Insertable<SavedValue> {
  final String name;
  final String value;
  const SavedValue({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SavedValuesCompanion toCompanion(bool nullToAbsent) {
    return SavedValuesCompanion(name: Value(name), value: Value(value));
  }

  factory SavedValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedValue(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  SavedValue copyWith({String? name, String? value}) =>
      SavedValue(name: name ?? this.name, value: value ?? this.value);
  SavedValue copyWithCompanion(SavedValuesCompanion data) {
    return SavedValue(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedValue(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedValue &&
          other.name == this.name &&
          other.value == this.value);
}

class SavedValuesCompanion extends UpdateCompanion<SavedValue> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SavedValuesCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedValuesCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<SavedValue> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedValuesCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SavedValuesCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('SavedValuesCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DailyRunRowsTable dailyRunRows = $DailyRunRowsTable(this);
  late final $DailyScoresTable dailyScores = $DailyScoresTable(this);
  late final $ChallengeScoresTable challengeScores = $ChallengeScoresTable(
    this,
  );
  late final $AnswersTable answers = $AnswersTable(this);
  late final $AreaRowsTable areaRows = $AreaRowsTable(this);
  late final $PuzzleRowsTable puzzleRows = $PuzzleRowsTable(this);
  late final $PuzzleStepRowsTable puzzleStepRows = $PuzzleStepRowsTable(this);
  late final $StreakRowsTable streakRows = $StreakRowsTable(this);
  late final $BadgeRowsTable badgeRows = $BadgeRowsTable(this);
  late final $ClassicRoundRowsTable classicRoundRows = $ClassicRoundRowsTable(
    this,
  );
  late final $ClassicLevelRowsTable classicLevelRows = $ClassicLevelRowsTable(
    this,
  );
  late final $ClassicSkillRowsTable classicSkillRows = $ClassicSkillRowsTable(
    this,
  );
  late final $ClassicSwapRowsTable classicSwapRows = $ClassicSwapRowsTable(
    this,
  );
  late final $SavedValuesTable savedValues = $SavedValuesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dailyRunRows,
    dailyScores,
    challengeScores,
    answers,
    areaRows,
    puzzleRows,
    puzzleStepRows,
    streakRows,
    badgeRows,
    classicRoundRows,
    classicLevelRows,
    classicSkillRows,
    classicSwapRows,
    savedValues,
  ];
}

typedef $$DailyRunRowsTableCreateCompanionBuilder =
    DailyRunRowsCompanion Function({
      required Day day,
      Value<int?> openIndex,
      Value<int?> replacedIndex,
      Value<int> rowid,
    });
typedef $$DailyRunRowsTableUpdateCompanionBuilder =
    DailyRunRowsCompanion Function({
      Value<Day> day,
      Value<int?> openIndex,
      Value<int?> replacedIndex,
      Value<int> rowid,
    });

class $$DailyRunRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyRunRowsTable> {
  $$DailyRunRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get openIndex => $composableBuilder(
    column: $table.openIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get replacedIndex => $composableBuilder(
    column: $table.replacedIndex,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyRunRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyRunRowsTable> {
  $$DailyRunRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openIndex => $composableBuilder(
    column: $table.openIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get replacedIndex => $composableBuilder(
    column: $table.replacedIndex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyRunRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyRunRowsTable> {
  $$DailyRunRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get openIndex =>
      $composableBuilder(column: $table.openIndex, builder: (column) => column);

  GeneratedColumn<int> get replacedIndex => $composableBuilder(
    column: $table.replacedIndex,
    builder: (column) => column,
  );
}

class $$DailyRunRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyRunRowsTable,
          DailyRunRow,
          $$DailyRunRowsTableFilterComposer,
          $$DailyRunRowsTableOrderingComposer,
          $$DailyRunRowsTableAnnotationComposer,
          $$DailyRunRowsTableCreateCompanionBuilder,
          $$DailyRunRowsTableUpdateCompanionBuilder,
          (
            DailyRunRow,
            BaseReferences<_$AppDatabase, $DailyRunRowsTable, DailyRunRow>,
          ),
          DailyRunRow,
          PrefetchHooks Function()
        > {
  $$DailyRunRowsTableTableManager(_$AppDatabase db, $DailyRunRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyRunRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyRunRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyRunRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<Day> day = const Value.absent(),
                Value<int?> openIndex = const Value.absent(),
                Value<int?> replacedIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyRunRowsCompanion(
                day: day,
                openIndex: openIndex,
                replacedIndex: replacedIndex,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required Day day,
                Value<int?> openIndex = const Value.absent(),
                Value<int?> replacedIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyRunRowsCompanion.insert(
                day: day,
                openIndex: openIndex,
                replacedIndex: replacedIndex,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyRunRowsTable, DailyRunRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyRunRowsTable,
                    DailyRunRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyRunRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyRunRowsTable,
      DailyRunRow,
      $$DailyRunRowsTableFilterComposer,
      $$DailyRunRowsTableOrderingComposer,
      $$DailyRunRowsTableAnnotationComposer,
      $$DailyRunRowsTableCreateCompanionBuilder,
      $$DailyRunRowsTableUpdateCompanionBuilder,
      (
        DailyRunRow,
        BaseReferences<_$AppDatabase, $DailyRunRowsTable, DailyRunRow>,
      ),
      DailyRunRow,
      PrefetchHooks Function()
    >;
typedef $$DailyScoresTableCreateCompanionBuilder =
    DailyScoresCompanion Function({
      required Day day,
      required Area area,
      required double score,
      required int usedMs,
      Value<int> rowid,
    });
typedef $$DailyScoresTableUpdateCompanionBuilder =
    DailyScoresCompanion Function({
      Value<Day> day,
      Value<Area> area,
      Value<double> score,
      Value<int> usedMs,
      Value<int> rowid,
    });

class $$DailyScoresTableFilterComposer
    extends Composer<_$AppDatabase, $DailyScoresTable> {
  $$DailyScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Area, Area, String> get area =>
      $composableBuilder(
        column: $table.area,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedMs => $composableBuilder(
    column: $table.usedMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyScoresTable> {
  $$DailyScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedMs => $composableBuilder(
    column: $table.usedMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyScoresTable> {
  $$DailyScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Area, String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get usedMs =>
      $composableBuilder(column: $table.usedMs, builder: (column) => column);
}

class $$DailyScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyScoresTable,
          DailyScore,
          $$DailyScoresTableFilterComposer,
          $$DailyScoresTableOrderingComposer,
          $$DailyScoresTableAnnotationComposer,
          $$DailyScoresTableCreateCompanionBuilder,
          $$DailyScoresTableUpdateCompanionBuilder,
          (
            DailyScore,
            BaseReferences<_$AppDatabase, $DailyScoresTable, DailyScore>,
          ),
          DailyScore,
          PrefetchHooks Function()
        > {
  $$DailyScoresTableTableManager(_$AppDatabase db, $DailyScoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<Day> day = const Value.absent(),
                Value<Area> area = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<int> usedMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyScoresCompanion(
                day: day,
                area: area,
                score: score,
                usedMs: usedMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required Day day,
                required Area area,
                required double score,
                required int usedMs,
                Value<int> rowid = const Value.absent(),
              }) => DailyScoresCompanion.insert(
                day: day,
                area: area,
                score: score,
                usedMs: usedMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyScoresTable, DailyScore>(table),
                  BaseReferences<_$AppDatabase, $DailyScoresTable, DailyScore>(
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

typedef $$DailyScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyScoresTable,
      DailyScore,
      $$DailyScoresTableFilterComposer,
      $$DailyScoresTableOrderingComposer,
      $$DailyScoresTableAnnotationComposer,
      $$DailyScoresTableCreateCompanionBuilder,
      $$DailyScoresTableUpdateCompanionBuilder,
      (
        DailyScore,
        BaseReferences<_$AppDatabase, $DailyScoresTable, DailyScore>,
      ),
      DailyScore,
      PrefetchHooks Function()
    >;
typedef $$ChallengeScoresTableCreateCompanionBuilder =
    ChallengeScoresCompanion Function({
      required TestSeed seed,
      required Area area,
      required double score,
      required int usedMs,
      Value<int> rowid,
    });
typedef $$ChallengeScoresTableUpdateCompanionBuilder =
    ChallengeScoresCompanion Function({
      Value<TestSeed> seed,
      Value<Area> area,
      Value<double> score,
      Value<int> usedMs,
      Value<int> rowid,
    });

class $$ChallengeScoresTableFilterComposer
    extends Composer<_$AppDatabase, $ChallengeScoresTable> {
  $$ChallengeScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<TestSeed, TestSeed, String> get seed =>
      $composableBuilder(
        column: $table.seed,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Area, Area, String> get area =>
      $composableBuilder(
        column: $table.area,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedMs => $composableBuilder(
    column: $table.usedMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChallengeScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $ChallengeScoresTable> {
  $$ChallengeScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedMs => $composableBuilder(
    column: $table.usedMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChallengeScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChallengeScoresTable> {
  $$ChallengeScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<TestSeed, String> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Area, String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get usedMs =>
      $composableBuilder(column: $table.usedMs, builder: (column) => column);
}

class $$ChallengeScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChallengeScoresTable,
          ChallengeScore,
          $$ChallengeScoresTableFilterComposer,
          $$ChallengeScoresTableOrderingComposer,
          $$ChallengeScoresTableAnnotationComposer,
          $$ChallengeScoresTableCreateCompanionBuilder,
          $$ChallengeScoresTableUpdateCompanionBuilder,
          (
            ChallengeScore,
            BaseReferences<
              _$AppDatabase,
              $ChallengeScoresTable,
              ChallengeScore
            >,
          ),
          ChallengeScore,
          PrefetchHooks Function()
        > {
  $$ChallengeScoresTableTableManager(
    _$AppDatabase db,
    $ChallengeScoresTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallengeScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallengeScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallengeScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<TestSeed> seed = const Value.absent(),
                Value<Area> area = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<int> usedMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChallengeScoresCompanion(
                seed: seed,
                area: area,
                score: score,
                usedMs: usedMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required TestSeed seed,
                required Area area,
                required double score,
                required int usedMs,
                Value<int> rowid = const Value.absent(),
              }) => ChallengeScoresCompanion.insert(
                seed: seed,
                area: area,
                score: score,
                usedMs: usedMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChallengeScoresTable, ChallengeScore>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChallengeScoresTable,
                    ChallengeScore
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChallengeScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChallengeScoresTable,
      ChallengeScore,
      $$ChallengeScoresTableFilterComposer,
      $$ChallengeScoresTableOrderingComposer,
      $$ChallengeScoresTableAnnotationComposer,
      $$ChallengeScoresTableCreateCompanionBuilder,
      $$ChallengeScoresTableUpdateCompanionBuilder,
      (
        ChallengeScore,
        BaseReferences<_$AppDatabase, $ChallengeScoresTable, ChallengeScore>,
      ),
      ChallengeScore,
      PrefetchHooks Function()
    >;
typedef $$AnswersTableCreateCompanionBuilder = AnswersCompanion Function({
  Value<int> id,
  required AnswerMode mode,
  required Day day,
  required String puzzle,
  required Area area,
  required int step,
  required bool right,
  required int usedMs,
  required int limitMs,
});
typedef $$AnswersTableUpdateCompanionBuilder = AnswersCompanion Function({
  Value<int> id,
  Value<AnswerMode> mode,
  Value<Day> day,
  Value<String> puzzle,
  Value<Area> area,
  Value<int> step,
  Value<bool> right,
  Value<int> usedMs,
  Value<int> limitMs,
});

class $$AnswersTableFilterComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AnswerMode, AnswerMode, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get puzzle => $composableBuilder(
    column: $table.puzzle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Area, Area, String> get area =>
      $composableBuilder(
        column: $table.area,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get right => $composableBuilder(
    column: $table.right,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedMs => $composableBuilder(
    column: $table.usedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitMs => $composableBuilder(
    column: $table.limitMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get puzzle => $composableBuilder(
    column: $table.puzzle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get right => $composableBuilder(
    column: $table.right,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedMs => $composableBuilder(
    column: $table.usedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitMs => $composableBuilder(
    column: $table.limitMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AnswerMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get puzzle =>
      $composableBuilder(column: $table.puzzle, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Area, String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<bool> get right =>
      $composableBuilder(column: $table.right, builder: (column) => column);

  GeneratedColumn<int> get usedMs =>
      $composableBuilder(column: $table.usedMs, builder: (column) => column);

  GeneratedColumn<int> get limitMs =>
      $composableBuilder(column: $table.limitMs, builder: (column) => column);
}

class $$AnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnswersTable,
          Answer,
          $$AnswersTableFilterComposer,
          $$AnswersTableOrderingComposer,
          $$AnswersTableAnnotationComposer,
          $$AnswersTableCreateCompanionBuilder,
          $$AnswersTableUpdateCompanionBuilder,
          (Answer, BaseReferences<_$AppDatabase, $AnswersTable, Answer>),
          Answer,
          PrefetchHooks Function()
        > {
  $$AnswersTableTableManager(_$AppDatabase db, $AnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<AnswerMode> mode = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<String> puzzle = const Value.absent(),
                Value<Area> area = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<bool> right = const Value.absent(),
                Value<int> usedMs = const Value.absent(),
                Value<int> limitMs = const Value.absent(),
              }) => AnswersCompanion(
                id: id,
                mode: mode,
                day: day,
                puzzle: puzzle,
                area: area,
                step: step,
                right: right,
                usedMs: usedMs,
                limitMs: limitMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required AnswerMode mode,
                required Day day,
                required String puzzle,
                required Area area,
                required int step,
                required bool right,
                required int usedMs,
                required int limitMs,
              }) => AnswersCompanion.insert(
                id: id,
                mode: mode,
                day: day,
                puzzle: puzzle,
                area: area,
                step: step,
                right: right,
                usedMs: usedMs,
                limitMs: limitMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnswersTable, Answer>(table),
                  BaseReferences<_$AppDatabase, $AnswersTable, Answer>(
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

typedef $$AnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnswersTable,
      Answer,
      $$AnswersTableFilterComposer,
      $$AnswersTableOrderingComposer,
      $$AnswersTableAnnotationComposer,
      $$AnswersTableCreateCompanionBuilder,
      $$AnswersTableUpdateCompanionBuilder,
      (Answer, BaseReferences<_$AppDatabase, $AnswersTable, Answer>),
      Answer,
      PrefetchHooks Function()
    >;
typedef $$AreaRowsTableCreateCompanionBuilder = AreaRowsCompanion Function({
  required Area area,
  required double growth,
  required int step,
  required int highestStep,
  required Level level,
  required bool trialResting,
  Value<Day?> lastPractice,
  Value<int> rowid,
});
typedef $$AreaRowsTableUpdateCompanionBuilder = AreaRowsCompanion Function({
  Value<Area> area,
  Value<double> growth,
  Value<int> step,
  Value<int> highestStep,
  Value<Level> level,
  Value<bool> trialResting,
  Value<Day?> lastPractice,
  Value<int> rowid,
});

class $$AreaRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AreaRowsTable> {
  $$AreaRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Area, Area, String> get area =>
      $composableBuilder(
        column: $table.area,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get growth => $composableBuilder(
    column: $table.growth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highestStep => $composableBuilder(
    column: $table.highestStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Level, Level, String> get level =>
      $composableBuilder(
        column: $table.level,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get trialResting => $composableBuilder(
    column: $table.trialResting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get lastPractice =>
      $composableBuilder(
        column: $table.lastPractice,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$AreaRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AreaRowsTable> {
  $$AreaRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get growth => $composableBuilder(
    column: $table.growth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highestStep => $composableBuilder(
    column: $table.highestStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trialResting => $composableBuilder(
    column: $table.trialResting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPractice => $composableBuilder(
    column: $table.lastPractice,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AreaRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AreaRowsTable> {
  $$AreaRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Area, String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<double> get growth =>
      $composableBuilder(column: $table.growth, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<int> get highestStep => $composableBuilder(
    column: $table.highestStep,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Level, String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<bool> get trialResting => $composableBuilder(
    column: $table.trialResting,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Day?, String> get lastPractice =>
      $composableBuilder(
        column: $table.lastPractice,
        builder: (column) => column,
      );
}

class $$AreaRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AreaRowsTable,
          AreaRow,
          $$AreaRowsTableFilterComposer,
          $$AreaRowsTableOrderingComposer,
          $$AreaRowsTableAnnotationComposer,
          $$AreaRowsTableCreateCompanionBuilder,
          $$AreaRowsTableUpdateCompanionBuilder,
          (AreaRow, BaseReferences<_$AppDatabase, $AreaRowsTable, AreaRow>),
          AreaRow,
          PrefetchHooks Function()
        > {
  $$AreaRowsTableTableManager(_$AppDatabase db, $AreaRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AreaRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AreaRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AreaRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<Area> area = const Value.absent(),
                Value<double> growth = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<int> highestStep = const Value.absent(),
                Value<Level> level = const Value.absent(),
                Value<bool> trialResting = const Value.absent(),
                Value<Day?> lastPractice = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AreaRowsCompanion(
                area: area,
                growth: growth,
                step: step,
                highestStep: highestStep,
                level: level,
                trialResting: trialResting,
                lastPractice: lastPractice,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required Area area,
                required double growth,
                required int step,
                required int highestStep,
                required Level level,
                required bool trialResting,
                Value<Day?> lastPractice = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AreaRowsCompanion.insert(
                area: area,
                growth: growth,
                step: step,
                highestStep: highestStep,
                level: level,
                trialResting: trialResting,
                lastPractice: lastPractice,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AreaRowsTable, AreaRow>(table),
                  BaseReferences<_$AppDatabase, $AreaRowsTable, AreaRow>(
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

typedef $$AreaRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AreaRowsTable,
      AreaRow,
      $$AreaRowsTableFilterComposer,
      $$AreaRowsTableOrderingComposer,
      $$AreaRowsTableAnnotationComposer,
      $$AreaRowsTableCreateCompanionBuilder,
      $$AreaRowsTableUpdateCompanionBuilder,
      (AreaRow, BaseReferences<_$AppDatabase, $AreaRowsTable, AreaRow>),
      AreaRow,
      PrefetchHooks Function()
    >;
typedef $$PuzzleRowsTableCreateCompanionBuilder = PuzzleRowsCompanion Function({
  required String puzzle,
  required double bestScore,
  Value<int> rowid,
});
typedef $$PuzzleRowsTableUpdateCompanionBuilder = PuzzleRowsCompanion Function({
  Value<String> puzzle,
  Value<double> bestScore,
  Value<int> rowid,
});

class $$PuzzleRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PuzzleRowsTable> {
  $$PuzzleRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get puzzle => $composableBuilder(
    column: $table.puzzle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bestScore => $composableBuilder(
    column: $table.bestScore,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PuzzleRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PuzzleRowsTable> {
  $$PuzzleRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get puzzle => $composableBuilder(
    column: $table.puzzle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bestScore => $composableBuilder(
    column: $table.bestScore,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PuzzleRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PuzzleRowsTable> {
  $$PuzzleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get puzzle =>
      $composableBuilder(column: $table.puzzle, builder: (column) => column);

  GeneratedColumn<double> get bestScore =>
      $composableBuilder(column: $table.bestScore, builder: (column) => column);
}

class $$PuzzleRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PuzzleRowsTable,
          PuzzleRow,
          $$PuzzleRowsTableFilterComposer,
          $$PuzzleRowsTableOrderingComposer,
          $$PuzzleRowsTableAnnotationComposer,
          $$PuzzleRowsTableCreateCompanionBuilder,
          $$PuzzleRowsTableUpdateCompanionBuilder,
          (
            PuzzleRow,
            BaseReferences<_$AppDatabase, $PuzzleRowsTable, PuzzleRow>,
          ),
          PuzzleRow,
          PrefetchHooks Function()
        > {
  $$PuzzleRowsTableTableManager(_$AppDatabase db, $PuzzleRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PuzzleRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PuzzleRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PuzzleRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> puzzle = const Value.absent(),
                Value<double> bestScore = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PuzzleRowsCompanion(
                puzzle: puzzle,
                bestScore: bestScore,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String puzzle,
                required double bestScore,
                Value<int> rowid = const Value.absent(),
              }) => PuzzleRowsCompanion.insert(
                puzzle: puzzle,
                bestScore: bestScore,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PuzzleRowsTable, PuzzleRow>(table),
                  BaseReferences<_$AppDatabase, $PuzzleRowsTable, PuzzleRow>(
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

typedef $$PuzzleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PuzzleRowsTable,
      PuzzleRow,
      $$PuzzleRowsTableFilterComposer,
      $$PuzzleRowsTableOrderingComposer,
      $$PuzzleRowsTableAnnotationComposer,
      $$PuzzleRowsTableCreateCompanionBuilder,
      $$PuzzleRowsTableUpdateCompanionBuilder,
      (PuzzleRow, BaseReferences<_$AppDatabase, $PuzzleRowsTable, PuzzleRow>),
      PuzzleRow,
      PrefetchHooks Function()
    >;
typedef $$PuzzleStepRowsTableCreateCompanionBuilder =
    PuzzleStepRowsCompanion Function({
      required String puzzle,
      required int step,
      Value<int> rowid,
    });
typedef $$PuzzleStepRowsTableUpdateCompanionBuilder =
    PuzzleStepRowsCompanion Function({
      Value<String> puzzle,
      Value<int> step,
      Value<int> rowid,
    });

class $$PuzzleStepRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PuzzleStepRowsTable> {
  $$PuzzleStepRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get puzzle => $composableBuilder(
    column: $table.puzzle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PuzzleStepRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PuzzleStepRowsTable> {
  $$PuzzleStepRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get puzzle => $composableBuilder(
    column: $table.puzzle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PuzzleStepRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PuzzleStepRowsTable> {
  $$PuzzleStepRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get puzzle =>
      $composableBuilder(column: $table.puzzle, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);
}

class $$PuzzleStepRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PuzzleStepRowsTable,
          PuzzleStepRow,
          $$PuzzleStepRowsTableFilterComposer,
          $$PuzzleStepRowsTableOrderingComposer,
          $$PuzzleStepRowsTableAnnotationComposer,
          $$PuzzleStepRowsTableCreateCompanionBuilder,
          $$PuzzleStepRowsTableUpdateCompanionBuilder,
          (
            PuzzleStepRow,
            BaseReferences<_$AppDatabase, $PuzzleStepRowsTable, PuzzleStepRow>,
          ),
          PuzzleStepRow,
          PrefetchHooks Function()
        > {
  $$PuzzleStepRowsTableTableManager(
    _$AppDatabase db,
    $PuzzleStepRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PuzzleStepRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PuzzleStepRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PuzzleStepRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> puzzle = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PuzzleStepRowsCompanion(
                puzzle: puzzle,
                step: step,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String puzzle,
                required int step,
                Value<int> rowid = const Value.absent(),
              }) => PuzzleStepRowsCompanion.insert(
                puzzle: puzzle,
                step: step,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PuzzleStepRowsTable, PuzzleStepRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PuzzleStepRowsTable,
                    PuzzleStepRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PuzzleStepRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PuzzleStepRowsTable,
      PuzzleStepRow,
      $$PuzzleStepRowsTableFilterComposer,
      $$PuzzleStepRowsTableOrderingComposer,
      $$PuzzleStepRowsTableAnnotationComposer,
      $$PuzzleStepRowsTableCreateCompanionBuilder,
      $$PuzzleStepRowsTableUpdateCompanionBuilder,
      (
        PuzzleStepRow,
        BaseReferences<_$AppDatabase, $PuzzleStepRowsTable, PuzzleStepRow>,
      ),
      PuzzleStepRow,
      PrefetchHooks Function()
    >;
typedef $$StreakRowsTableCreateCompanionBuilder = StreakRowsCompanion Function({
  Value<int> id,
  required int current,
  required int best,
  Value<Day?> last,
  Value<Day?> rest,
});
typedef $$StreakRowsTableUpdateCompanionBuilder = StreakRowsCompanion Function({
  Value<int> id,
  Value<int> current,
  Value<int> best,
  Value<Day?> last,
  Value<Day?> rest,
});

class $$StreakRowsTableFilterComposer
    extends Composer<_$AppDatabase, $StreakRowsTable> {
  $$StreakRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get current => $composableBuilder(
    column: $table.current,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get best => $composableBuilder(
    column: $table.best,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get last =>
      $composableBuilder(
        column: $table.last,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get rest =>
      $composableBuilder(
        column: $table.rest,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$StreakRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $StreakRowsTable> {
  $$StreakRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get current => $composableBuilder(
    column: $table.current,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get best => $composableBuilder(
    column: $table.best,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get last => $composableBuilder(
    column: $table.last,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StreakRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StreakRowsTable> {
  $$StreakRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get current =>
      $composableBuilder(column: $table.current, builder: (column) => column);

  GeneratedColumn<int> get best =>
      $composableBuilder(column: $table.best, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get last =>
      $composableBuilder(column: $table.last, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get rest =>
      $composableBuilder(column: $table.rest, builder: (column) => column);
}

class $$StreakRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StreakRowsTable,
          StreakRow,
          $$StreakRowsTableFilterComposer,
          $$StreakRowsTableOrderingComposer,
          $$StreakRowsTableAnnotationComposer,
          $$StreakRowsTableCreateCompanionBuilder,
          $$StreakRowsTableUpdateCompanionBuilder,
          (
            StreakRow,
            BaseReferences<_$AppDatabase, $StreakRowsTable, StreakRow>,
          ),
          StreakRow,
          PrefetchHooks Function()
        > {
  $$StreakRowsTableTableManager(_$AppDatabase db, $StreakRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreakRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreakRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreakRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> current = const Value.absent(),
                Value<int> best = const Value.absent(),
                Value<Day?> last = const Value.absent(),
                Value<Day?> rest = const Value.absent(),
              }) => StreakRowsCompanion(
                id: id,
                current: current,
                best: best,
                last: last,
                rest: rest,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int current,
                required int best,
                Value<Day?> last = const Value.absent(),
                Value<Day?> rest = const Value.absent(),
              }) => StreakRowsCompanion.insert(
                id: id,
                current: current,
                best: best,
                last: last,
                rest: rest,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StreakRowsTable, StreakRow>(table),
                  BaseReferences<_$AppDatabase, $StreakRowsTable, StreakRow>(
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

typedef $$StreakRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StreakRowsTable,
      StreakRow,
      $$StreakRowsTableFilterComposer,
      $$StreakRowsTableOrderingComposer,
      $$StreakRowsTableAnnotationComposer,
      $$StreakRowsTableCreateCompanionBuilder,
      $$StreakRowsTableUpdateCompanionBuilder,
      (StreakRow, BaseReferences<_$AppDatabase, $StreakRowsTable, StreakRow>),
      StreakRow,
      PrefetchHooks Function()
    >;
typedef $$BadgeRowsTableCreateCompanionBuilder = BadgeRowsCompanion Function({
  required String badge,
  required Day day,
  Value<int> rowid,
});
typedef $$BadgeRowsTableUpdateCompanionBuilder = BadgeRowsCompanion Function({
  Value<String> badge,
  Value<Day> day,
  Value<int> rowid,
});

class $$BadgeRowsTableFilterComposer
    extends Composer<_$AppDatabase, $BadgeRowsTable> {
  $$BadgeRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get badge => $composableBuilder(
    column: $table.badge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$BadgeRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $BadgeRowsTable> {
  $$BadgeRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get badge => $composableBuilder(
    column: $table.badge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BadgeRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BadgeRowsTable> {
  $$BadgeRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get badge =>
      $composableBuilder(column: $table.badge, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$BadgeRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BadgeRowsTable,
          BadgeRow,
          $$BadgeRowsTableFilterComposer,
          $$BadgeRowsTableOrderingComposer,
          $$BadgeRowsTableAnnotationComposer,
          $$BadgeRowsTableCreateCompanionBuilder,
          $$BadgeRowsTableUpdateCompanionBuilder,
          (BadgeRow, BaseReferences<_$AppDatabase, $BadgeRowsTable, BadgeRow>),
          BadgeRow,
          PrefetchHooks Function()
        > {
  $$BadgeRowsTableTableManager(_$AppDatabase db, $BadgeRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BadgeRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BadgeRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BadgeRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> badge = const Value.absent(),
            Value<Day> day = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BadgeRowsCompanion(badge: badge, day: day, rowid: rowid),
          createCompanionCallback: ({
            required String badge,
            required Day day,
            Value<int> rowid = const Value.absent(),
          }) => BadgeRowsCompanion.insert(badge: badge, day: day, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BadgeRowsTable, BadgeRow>(table),
                  BaseReferences<_$AppDatabase, $BadgeRowsTable, BadgeRow>(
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

typedef $$BadgeRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BadgeRowsTable,
      BadgeRow,
      $$BadgeRowsTableFilterComposer,
      $$BadgeRowsTableOrderingComposer,
      $$BadgeRowsTableAnnotationComposer,
      $$BadgeRowsTableCreateCompanionBuilder,
      $$BadgeRowsTableUpdateCompanionBuilder,
      (BadgeRow, BaseReferences<_$AppDatabase, $BadgeRowsTable, BadgeRow>),
      BadgeRow,
      PrefetchHooks Function()
    >;
typedef $$ClassicRoundRowsTableCreateCompanionBuilder =
    ClassicRoundRowsCompanion Function({
      Value<int> id,
      required Day day,
      required bool ofDay,
      required String exercise,
      required Level level,
      required int score,
      required int rightCount,
      required int wrongCount,
    });
typedef $$ClassicRoundRowsTableUpdateCompanionBuilder =
    ClassicRoundRowsCompanion Function({
      Value<int> id,
      Value<Day> day,
      Value<bool> ofDay,
      Value<String> exercise,
      Value<Level> level,
      Value<int> score,
      Value<int> rightCount,
      Value<int> wrongCount,
    });

class $$ClassicRoundRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassicRoundRowsTable> {
  $$ClassicRoundRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get ofDay => $composableBuilder(
    column: $table.ofDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Level, Level, String> get level =>
      $composableBuilder(
        column: $table.level,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightCount => $composableBuilder(
    column: $table.rightCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClassicRoundRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassicRoundRowsTable> {
  $$ClassicRoundRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ofDay => $composableBuilder(
    column: $table.ofDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightCount => $composableBuilder(
    column: $table.rightCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClassicRoundRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassicRoundRowsTable> {
  $$ClassicRoundRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get ofDay =>
      $composableBuilder(column: $table.ofDay, builder: (column) => column);

  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Level, String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get rightCount => $composableBuilder(
    column: $table.rightCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => column,
  );
}

class $$ClassicRoundRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassicRoundRowsTable,
          ClassicRoundRow,
          $$ClassicRoundRowsTableFilterComposer,
          $$ClassicRoundRowsTableOrderingComposer,
          $$ClassicRoundRowsTableAnnotationComposer,
          $$ClassicRoundRowsTableCreateCompanionBuilder,
          $$ClassicRoundRowsTableUpdateCompanionBuilder,
          (
            ClassicRoundRow,
            BaseReferences<
              _$AppDatabase,
              $ClassicRoundRowsTable,
              ClassicRoundRow
            >,
          ),
          ClassicRoundRow,
          PrefetchHooks Function()
        > {
  $$ClassicRoundRowsTableTableManager(
    _$AppDatabase db,
    $ClassicRoundRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassicRoundRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassicRoundRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassicRoundRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<bool> ofDay = const Value.absent(),
                Value<String> exercise = const Value.absent(),
                Value<Level> level = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> rightCount = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
              }) => ClassicRoundRowsCompanion(
                id: id,
                day: day,
                ofDay: ofDay,
                exercise: exercise,
                level: level,
                score: score,
                rightCount: rightCount,
                wrongCount: wrongCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Day day,
                required bool ofDay,
                required String exercise,
                required Level level,
                required int score,
                required int rightCount,
                required int wrongCount,
              }) => ClassicRoundRowsCompanion.insert(
                id: id,
                day: day,
                ofDay: ofDay,
                exercise: exercise,
                level: level,
                score: score,
                rightCount: rightCount,
                wrongCount: wrongCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassicRoundRowsTable, ClassicRoundRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClassicRoundRowsTable,
                    ClassicRoundRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClassicRoundRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassicRoundRowsTable,
      ClassicRoundRow,
      $$ClassicRoundRowsTableFilterComposer,
      $$ClassicRoundRowsTableOrderingComposer,
      $$ClassicRoundRowsTableAnnotationComposer,
      $$ClassicRoundRowsTableCreateCompanionBuilder,
      $$ClassicRoundRowsTableUpdateCompanionBuilder,
      (
        ClassicRoundRow,
        BaseReferences<_$AppDatabase, $ClassicRoundRowsTable, ClassicRoundRow>,
      ),
      ClassicRoundRow,
      PrefetchHooks Function()
    >;
typedef $$ClassicLevelRowsTableCreateCompanionBuilder =
    ClassicLevelRowsCompanion Function({
      required String exercise,
      required Level level,
      Value<int> rowid,
    });
typedef $$ClassicLevelRowsTableUpdateCompanionBuilder =
    ClassicLevelRowsCompanion Function({
      Value<String> exercise,
      Value<Level> level,
      Value<int> rowid,
    });

class $$ClassicLevelRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassicLevelRowsTable> {
  $$ClassicLevelRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Level, Level, String> get level =>
      $composableBuilder(
        column: $table.level,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ClassicLevelRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassicLevelRowsTable> {
  $$ClassicLevelRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClassicLevelRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassicLevelRowsTable> {
  $$ClassicLevelRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Level, String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);
}

class $$ClassicLevelRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassicLevelRowsTable,
          ClassicLevelRow,
          $$ClassicLevelRowsTableFilterComposer,
          $$ClassicLevelRowsTableOrderingComposer,
          $$ClassicLevelRowsTableAnnotationComposer,
          $$ClassicLevelRowsTableCreateCompanionBuilder,
          $$ClassicLevelRowsTableUpdateCompanionBuilder,
          (
            ClassicLevelRow,
            BaseReferences<
              _$AppDatabase,
              $ClassicLevelRowsTable,
              ClassicLevelRow
            >,
          ),
          ClassicLevelRow,
          PrefetchHooks Function()
        > {
  $$ClassicLevelRowsTableTableManager(
    _$AppDatabase db,
    $ClassicLevelRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassicLevelRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassicLevelRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassicLevelRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> exercise = const Value.absent(),
                Value<Level> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassicLevelRowsCompanion(
                exercise: exercise,
                level: level,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exercise,
                required Level level,
                Value<int> rowid = const Value.absent(),
              }) => ClassicLevelRowsCompanion.insert(
                exercise: exercise,
                level: level,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassicLevelRowsTable, ClassicLevelRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClassicLevelRowsTable,
                    ClassicLevelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClassicLevelRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassicLevelRowsTable,
      ClassicLevelRow,
      $$ClassicLevelRowsTableFilterComposer,
      $$ClassicLevelRowsTableOrderingComposer,
      $$ClassicLevelRowsTableAnnotationComposer,
      $$ClassicLevelRowsTableCreateCompanionBuilder,
      $$ClassicLevelRowsTableUpdateCompanionBuilder,
      (
        ClassicLevelRow,
        BaseReferences<_$AppDatabase, $ClassicLevelRowsTable, ClassicLevelRow>,
      ),
      ClassicLevelRow,
      PrefetchHooks Function()
    >;
typedef $$ClassicSkillRowsTableCreateCompanionBuilder =
    ClassicSkillRowsCompanion Function({
      required String exercise,
      required double skill,
      Value<int> rowid,
    });
typedef $$ClassicSkillRowsTableUpdateCompanionBuilder =
    ClassicSkillRowsCompanion Function({
      Value<String> exercise,
      Value<double> skill,
      Value<int> rowid,
    });

class $$ClassicSkillRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassicSkillRowsTable> {
  $$ClassicSkillRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClassicSkillRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassicSkillRowsTable> {
  $$ClassicSkillRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get skill => $composableBuilder(
    column: $table.skill,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClassicSkillRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassicSkillRowsTable> {
  $$ClassicSkillRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<double> get skill =>
      $composableBuilder(column: $table.skill, builder: (column) => column);
}

class $$ClassicSkillRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassicSkillRowsTable,
          ClassicSkillRow,
          $$ClassicSkillRowsTableFilterComposer,
          $$ClassicSkillRowsTableOrderingComposer,
          $$ClassicSkillRowsTableAnnotationComposer,
          $$ClassicSkillRowsTableCreateCompanionBuilder,
          $$ClassicSkillRowsTableUpdateCompanionBuilder,
          (
            ClassicSkillRow,
            BaseReferences<
              _$AppDatabase,
              $ClassicSkillRowsTable,
              ClassicSkillRow
            >,
          ),
          ClassicSkillRow,
          PrefetchHooks Function()
        > {
  $$ClassicSkillRowsTableTableManager(
    _$AppDatabase db,
    $ClassicSkillRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassicSkillRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassicSkillRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassicSkillRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> exercise = const Value.absent(),
                Value<double> skill = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassicSkillRowsCompanion(
                exercise: exercise,
                skill: skill,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exercise,
                required double skill,
                Value<int> rowid = const Value.absent(),
              }) => ClassicSkillRowsCompanion.insert(
                exercise: exercise,
                skill: skill,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassicSkillRowsTable, ClassicSkillRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClassicSkillRowsTable,
                    ClassicSkillRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClassicSkillRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassicSkillRowsTable,
      ClassicSkillRow,
      $$ClassicSkillRowsTableFilterComposer,
      $$ClassicSkillRowsTableOrderingComposer,
      $$ClassicSkillRowsTableAnnotationComposer,
      $$ClassicSkillRowsTableCreateCompanionBuilder,
      $$ClassicSkillRowsTableUpdateCompanionBuilder,
      (
        ClassicSkillRow,
        BaseReferences<_$AppDatabase, $ClassicSkillRowsTable, ClassicSkillRow>,
      ),
      ClassicSkillRow,
      PrefetchHooks Function()
    >;
typedef $$ClassicSwapRowsTableCreateCompanionBuilder =
    ClassicSwapRowsCompanion Function({
      required Day day,
      required String exercise,
      Value<int> rowid,
    });
typedef $$ClassicSwapRowsTableUpdateCompanionBuilder =
    ClassicSwapRowsCompanion Function({
      Value<Day> day,
      Value<String> exercise,
      Value<int> rowid,
    });

class $$ClassicSwapRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ClassicSwapRowsTable> {
  $$ClassicSwapRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClassicSwapRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClassicSwapRowsTable> {
  $$ClassicSwapRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClassicSwapRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClassicSwapRowsTable> {
  $$ClassicSwapRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);
}

class $$ClassicSwapRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClassicSwapRowsTable,
          ClassicSwapRow,
          $$ClassicSwapRowsTableFilterComposer,
          $$ClassicSwapRowsTableOrderingComposer,
          $$ClassicSwapRowsTableAnnotationComposer,
          $$ClassicSwapRowsTableCreateCompanionBuilder,
          $$ClassicSwapRowsTableUpdateCompanionBuilder,
          (
            ClassicSwapRow,
            BaseReferences<
              _$AppDatabase,
              $ClassicSwapRowsTable,
              ClassicSwapRow
            >,
          ),
          ClassicSwapRow,
          PrefetchHooks Function()
        > {
  $$ClassicSwapRowsTableTableManager(
    _$AppDatabase db,
    $ClassicSwapRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClassicSwapRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClassicSwapRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClassicSwapRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<Day> day = const Value.absent(),
                Value<String> exercise = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClassicSwapRowsCompanion(
                day: day,
                exercise: exercise,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required Day day,
                required String exercise,
                Value<int> rowid = const Value.absent(),
              }) => ClassicSwapRowsCompanion.insert(
                day: day,
                exercise: exercise,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClassicSwapRowsTable, ClassicSwapRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClassicSwapRowsTable,
                    ClassicSwapRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClassicSwapRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClassicSwapRowsTable,
      ClassicSwapRow,
      $$ClassicSwapRowsTableFilterComposer,
      $$ClassicSwapRowsTableOrderingComposer,
      $$ClassicSwapRowsTableAnnotationComposer,
      $$ClassicSwapRowsTableCreateCompanionBuilder,
      $$ClassicSwapRowsTableUpdateCompanionBuilder,
      (
        ClassicSwapRow,
        BaseReferences<_$AppDatabase, $ClassicSwapRowsTable, ClassicSwapRow>,
      ),
      ClassicSwapRow,
      PrefetchHooks Function()
    >;
typedef $$SavedValuesTableCreateCompanionBuilder =
    SavedValuesCompanion Function({
      required String name,
      required String value,
      Value<int> rowid,
    });
typedef $$SavedValuesTableUpdateCompanionBuilder =
    SavedValuesCompanion Function({
      Value<String> name,
      Value<String> value,
      Value<int> rowid,
    });

class $$SavedValuesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedValuesTable> {
  $$SavedValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedValuesTable> {
  $$SavedValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedValuesTable> {
  $$SavedValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SavedValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedValuesTable,
          SavedValue,
          $$SavedValuesTableFilterComposer,
          $$SavedValuesTableOrderingComposer,
          $$SavedValuesTableAnnotationComposer,
          $$SavedValuesTableCreateCompanionBuilder,
          $$SavedValuesTableUpdateCompanionBuilder,
          (
            SavedValue,
            BaseReferences<_$AppDatabase, $SavedValuesTable, SavedValue>,
          ),
          SavedValue,
          PrefetchHooks Function()
        > {
  $$SavedValuesTableTableManager(_$AppDatabase db, $SavedValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SavedValuesCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SavedValuesCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedValuesTable, SavedValue>(table),
                  BaseReferences<_$AppDatabase, $SavedValuesTable, SavedValue>(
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

typedef $$SavedValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedValuesTable,
      SavedValue,
      $$SavedValuesTableFilterComposer,
      $$SavedValuesTableOrderingComposer,
      $$SavedValuesTableAnnotationComposer,
      $$SavedValuesTableCreateCompanionBuilder,
      $$SavedValuesTableUpdateCompanionBuilder,
      (
        SavedValue,
        BaseReferences<_$AppDatabase, $SavedValuesTable, SavedValue>,
      ),
      SavedValue,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DailyRunRowsTableTableManager get dailyRunRows =>
      $$DailyRunRowsTableTableManager(_db, _db.dailyRunRows);
  $$DailyScoresTableTableManager get dailyScores =>
      $$DailyScoresTableTableManager(_db, _db.dailyScores);
  $$ChallengeScoresTableTableManager get challengeScores =>
      $$ChallengeScoresTableTableManager(_db, _db.challengeScores);
  $$AnswersTableTableManager get answers =>
      $$AnswersTableTableManager(_db, _db.answers);
  $$AreaRowsTableTableManager get areaRows =>
      $$AreaRowsTableTableManager(_db, _db.areaRows);
  $$PuzzleRowsTableTableManager get puzzleRows =>
      $$PuzzleRowsTableTableManager(_db, _db.puzzleRows);
  $$PuzzleStepRowsTableTableManager get puzzleStepRows =>
      $$PuzzleStepRowsTableTableManager(_db, _db.puzzleStepRows);
  $$StreakRowsTableTableManager get streakRows =>
      $$StreakRowsTableTableManager(_db, _db.streakRows);
  $$BadgeRowsTableTableManager get badgeRows =>
      $$BadgeRowsTableTableManager(_db, _db.badgeRows);
  $$ClassicRoundRowsTableTableManager get classicRoundRows =>
      $$ClassicRoundRowsTableTableManager(_db, _db.classicRoundRows);
  $$ClassicLevelRowsTableTableManager get classicLevelRows =>
      $$ClassicLevelRowsTableTableManager(_db, _db.classicLevelRows);
  $$ClassicSkillRowsTableTableManager get classicSkillRows =>
      $$ClassicSkillRowsTableTableManager(_db, _db.classicSkillRows);
  $$ClassicSwapRowsTableTableManager get classicSwapRows =>
      $$ClassicSwapRowsTableTableManager(_db, _db.classicSwapRows);
  $$SavedValuesTableTableManager get savedValues =>
      $$SavedValuesTableTableManager(_db, _db.savedValues);
}
