import 'package:brain_crown/data/account/sync_memory.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/settings.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class _DayConverter extends TypeConverter<Day, String> {
  const new();

  @override
  Day fromSql(String fromDb) => Day.parse(fromDb);

  @override
  String toSql(Day value) => '$value';
}

class _AreaConverter extends TypeConverter<Area, String> {
  const new();

  @override
  Area fromSql(String fromDb) => Area.fromKey(fromDb);

  @override
  String toSql(Area value) => value.key;
}

class _SeedConverter extends TypeConverter<TestSeed, String> {
  const new();

  @override
  TestSeed fromSql(String fromDb) => TestSeed.parse(fromDb);

  @override
  String toSql(TestSeed value) => '$value';
}

/// Where an answer was given.
enum AnswerMode { daily, practice, trial, challenge }

/// Daily tests that were started.
class DailyRunRows extends Table {
  TextColumn get day => text().map(const _DayConverter())();
  IntColumn get openIndex => integer().nullable()();
  IntColumn get replacedIndex => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

/// One area of a finished daily test. The crown is worked out from these.
class DailyScores extends Table {
  TextColumn get day => text().map(const _DayConverter())();
  TextColumn get area => text().map(const _AreaConverter())();
  RealColumn get score => real()();
  IntColumn get usedMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {day, area};
}

/// One area of a finished challenge test.
class ChallengeScores extends Table {
  /// The question seed, such as `challenge-12345`, or the date of a daily test
  /// that was played later for a friend.
  TextColumn get seed => text().map(const _SeedConverter())();
  TextColumn get area => text().map(const _AreaConverter())();
  RealColumn get score => real()();
  IntColumn get usedMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {seed, area};
}

/// Every answer ever given.
class Answers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get mode => textEnum<AnswerMode>()();
  TextColumn get day => text().map(const _DayConverter())();

  /// The [Puzzle.key], such as `logic`.
  TextColumn get puzzle => text()();
  TextColumn get area => text().map(const _AreaConverter())();
  IntColumn get step => integer()();
  BoolColumn get right => boolean()();
  IntColumn get usedMs => integer()();
  IntColumn get limitMs => integer()();
}

/// Long-term progress in each area.
class AreaRows extends Table {
  TextColumn get area => text().map(const _AreaConverter())();
  RealColumn get growth => real()();
  IntColumn get step => integer()();
  IntColumn get highestStep => integer()();
  TextColumn get level => textEnum<Level>()();
  BoolColumn get trialResting => boolean()();
  TextColumn get lastPractice => text().map(const _DayConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {area};
}

/// The best practice in each puzzle.
class PuzzleRows extends Table {
  TextColumn get puzzle => text()();
  RealColumn get bestScore => real()();

  @override
  Set<Column<Object>> get primaryKey => {puzzle};
}

/// The difficulty step at which the next practice of a puzzle starts.
class PuzzleStepRows extends Table {
  TextColumn get puzzle => text()();
  IntColumn get step => integer()();

  @override
  Set<Column<Object>> get primaryKey => {puzzle};
}

/// The streak, in a single row.
class StreakRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get current => integer()();
  IntColumn get best => integer()();
  TextColumn get last => text().map(const _DayConverter()).nullable()();
  TextColumn get rest => text().map(const _DayConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class BadgeRows extends Table {
  TextColumn get badge => text()();
  TextColumn get day => text().map(const _DayConverter())();

  @override
  Set<Column<Object>> get primaryKey => {badge};
}

/// Every finished round of the Classic mode.
class ClassicRoundRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text().map(const _DayConverter())();

  /// Whether it was one of the four rounds of its day.
  BoolColumn get ofDay => boolean()();

  /// The [Exercise.key], such as `balls`.
  TextColumn get exercise => text()();
  TextColumn get level => textEnum<Level>()();
  IntColumn get score => integer()();
  IntColumn get rightCount => integer()();
  IntColumn get wrongCount => integer()();
}

/// The level a player chose for a Classic exercise.
class ClassicLevelRows extends Table {
  TextColumn get exercise => text()();
  TextColumn get level => textEnum<Level>()();

  @override
  Set<Column<Object>> get primaryKey => {exercise};
}

/// How good a player is at each Classic exercise.
class ClassicSkillRows extends Table {
  TextColumn get exercise => text()();
  RealColumn get skill => real()();

  @override
  Set<Column<Object>> get primaryKey => {exercise};
}

/// The exercise a player swapped in on a day of the Classic mode.
class ClassicSwapRows extends Table {
  TextColumn get day => text().map(const _DayConverter())();
  TextColumn get exercise => text()();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

/// Settings and small counters.
class SavedValues extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

@DriftDatabase(
  tables: [
    DailyRunRows,
    DailyScores,
    ChallengeScores,
    Answers,
    AreaRows,
    PuzzleRows,
    PuzzleStepRows,
    StreakRows,
    BadgeRows,
    ClassicRoundRows,
    ClassicLevelRows,
    ClassicSkillRows,
    ClassicSwapRows,
    SavedValues,
  ],
)
class AppDatabase extends _$AppDatabase {
  new([QueryExecutor? executor]) : super(executor ?? _openFile());

  /// The save file lives in the app's private folder, which phone backups
  /// include.
  static QueryExecutor _openFile() => driftDatabase(
    name: 'brain_crown',
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
  );

  static const _quickRun = 'quick_run';
  static const _sound = 'sound';
  static const _vibration = 'vibration';
  static const _lessMotion = 'less_motion';
  static const _reminder = 'reminder';
  static const _lastReminder = 'last_reminder';
  static const _isWelcomed = 'welcomed';
  static const _sync = 'sync';
  static const _name = 'name';
  static const _language = 'language';

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(challengeScores);
      if (from < 3) {
        await migrator.createTable(classicRoundRows);
        await migrator.createTable(classicLevelRows);
      }
      if (from < 4) await migrator.createTable(classicSwapRows);
      if (from < 5) {
        // Classic skills are worked out from the saved rounds when they load.
        await migrator.createTable(classicSkillRows);
        await migrator.createTable(puzzleStepRows);
        await _findPuzzleSteps();
      }
    },
  );

  /// Works out the step of each puzzle that was practised before steps were
  /// saved, from the last answer.
  Future<void> _findPuzzleSteps() async {
    for (final row in await select(puzzleRows).get()) {
      final last =
          await (select(answers)
                ..where(
                  (one) =>
                      one.mode.equalsValue(AnswerMode.practice) &
                      one.puzzle.equals(row.puzzle),
                )
                ..orderBy([(one) => OrderingTerm.desc(one.id)])
                ..limit(1))
              .getSingleOrNull();
      if (last == null) continue;
      await into(puzzleStepRows).insert(
        PuzzleStepRowsCompanion.insert(
          puzzle: row.puzzle,
          step: last.right || last.step == firstStep
              ? last.step
              : last.step - 1,
        ),
      );
    }
  }

  Future<Progress> loadProgress() async {
    final savedAreas = {
      for (final row in await select(areaRows).get()) row.area: row,
    };
    final bestScores = {
      for (final row in await select(puzzleRows).get())
        row.puzzle: row.bestScore,
    };
    final steps = {
      for (final row in await select(puzzleStepRows).get())
        row.puzzle: row.step,
    };
    final scores = <Day, List<DailyScore>>{};
    for (final row in await select(dailyScores).get()) {
      (scores[row.day] ??= []).add(row);
    }
    final challenges = <TestSeed, List<ChallengeScore>>{};
    for (final row in await select(challengeScores).get()) {
      (challenges[row.seed] ??= []).add(row);
    }
    final savedBadges = await select(badgeRows).get();
    final savedStreak = await select(streakRows).getSingleOrNull();
    final values = await _loadValues();
    return Progress(
      name: values[_name],
      areas: {
        for (final area in Area.values)
          area: switch (savedAreas[area]) {
            null => AreaProgress(area: area),
            final row => AreaProgress(
              area: area,
              growth: row.growth,
              step: row.step,
              highestStep: row.highestStep,
              level: row.level,
              trialResting: row.trialResting,
            ),
          },
      },
      bestPractice: {
        for (final puzzle in Puzzle.values) puzzle: ?bestScores[puzzle.key],
      },
      lastPractice: {
        for (final area in Area.values) area: ?savedAreas[area]?.lastPractice,
      },
      steps: {for (final puzzle in Puzzle.values) puzzle: ?steps[puzzle.key]},
      results: {
        for (final MapEntry(key: day, value: rows) in scores.entries)
          day: TestResult(
            scores: {for (final row in rows) row.area: row.score},
            usedMs: {for (final row in rows) row.area: row.usedMs},
          ),
      },
      challenges: {
        for (final MapEntry(key: seed, value: rows) in challenges.entries)
          seed: TestResult(
            scores: {for (final row in rows) row.area: row.score},
            usedMs: {for (final row in rows) row.area: row.usedMs},
          ),
      },
      badges: {
        for (final row in savedBadges) ?Badge.fromKey(row.badge): row.day,
      },
      streak: savedStreak == null
          ? const Streak()
          : Streak(
              current: savedStreak.current,
              best: savedStreak.best,
              last: savedStreak.last,
              rest: savedStreak.rest,
            ),
      quickRun: int.parse(values[_quickRun] ?? '0'),
      run: await _loadRun(finished: scores.keys.toSet()),
      classic: await _loadClassic(),
    );
  }

  Future<ClassicProgress> _loadClassic() async {
    final rows = await (select(
      classicRoundRows,
    )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    final chosen = await select(classicLevelRows).get();
    final skills = await select(classicSkillRows).get();
    final swaps = await select(classicSwapRows).get();
    var progress = const ClassicProgress();
    for (final row in rows) {
      final exercise = Exercise.fromKey(row.exercise);
      if (exercise == null) continue;
      progress = progress.afterRound(
        RoundResult(
          exercise: exercise,
          level: row.level,
          score: row.score,
          rightCount: row.rightCount,
          wrongCount: row.wrongCount,
        ),
        day: row.ofDay ? row.day : null,
      );
    }
    return ClassicProgress(
      days: progress.days,
      best: progress.best,
      chosen: {
        for (final row in chosen) ?Exercise.fromKey(row.exercise): row.level,
      },
      swaps: {
        for (final row in swaps) row.day: ?Exercise.fromKey(row.exercise),
      },
      skills: {
        ...progress.skills,
        for (final row in skills) ?Exercise.fromKey(row.exercise): row.skill,
      },
    );
  }

  /// The latest started test, unless it is already finished.
  Future<TestRun?> _loadRun({required Set<Day> finished}) async {
    final latest =
        await (select(dailyRunRows)
              ..orderBy([(row) => OrderingTerm.desc(row.day)])
              ..limit(1))
            .getSingleOrNull();
    if (latest == null || finished.contains(latest.day)) return null;
    final rows =
        await (select(answers)
              ..where(
                (row) =>
                    row.mode.equalsValue(AnswerMode.daily) &
                    row.day.equalsValue(latest.day),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    return TestRun(
      seed: TestSeed.day(latest.day),
      openIndex: latest.openIndex,
      replacedIndex: latest.replacedIndex,
      outcomes: [...rows.map(_outcomeOf)],
    );
  }

  static Outcome _outcomeOf(Answer row) => Outcome(
    puzzle: Puzzle.fromKey(row.puzzle),
    step: row.step,
    right: row.right,
    usedMs: row.usedMs,
    limitMs: row.limitMs,
  );

  /// Every answer ever given, from the oldest to the newest.
  Future<PlayerLog> loadLog() async {
    final rows = await (select(
      answers,
    )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
    return PlayerLog([
      for (final row in rows)
        LoggedAnswer(
          day: row.day,
          mode: row.mode.name,
          outcome: _outcomeOf(row),
        ),
    ]);
  }

  Future<void> saveRun(TestRun run) =>
      into(dailyRunRows).insertOnConflictUpdate(
        DailyRunRowsCompanion.insert(
          day: run.day,
          openIndex: Value(run.openIndex),
          replacedIndex: Value(run.replacedIndex),
        ),
      );

  /// Saves one answer, together with everything it changed.
  Future<void> saveAnswer(
    Outcome outcome, {
    required AnswerMode mode,
    required Day day,
    required Progress progress,
  }) => transaction(() async {
    await into(answers).insert(
      AnswersCompanion.insert(
        mode: mode,
        day: day,
        puzzle: outcome.puzzle.key,
        area: outcome.area,
        step: outcome.step,
        right: outcome.right,
        usedMs: outcome.usedMs,
        limitMs: outcome.limitMs,
      ),
    );
    if (progress.run case final run? when mode == AnswerMode.daily) {
      await saveRun(run);
    }
    await _saveValue(_quickRun, '${progress.quickRun}');
    await _saveBadges(progress);
  });

  /// Saves the scores of a finished daily test and all progress.
  Future<void> saveResult(Day day, TestResult result, Progress progress) =>
      transaction(() async {
        await _saveScores(day, result);
        await saveProgress(progress);
      });

  Future<void> _saveScores(Day day, TestResult result) async {
    for (final area in Area.values) {
      await into(dailyScores).insertOnConflictUpdate(
        DailyScoresCompanion.insert(
          day: day,
          area: area,
          score: result.scores[area]!,
          usedMs: result.usedMs[area]!,
        ),
      );
    }
  }

  /// Saves the scores of a finished challenge test.
  Future<void> saveChallenge(TestSeed seed, TestResult result) =>
      transaction(() async {
        for (final area in Area.values) {
          await into(challengeScores).insertOnConflictUpdate(
            ChallengeScoresCompanion.insert(
              seed: seed,
              area: area,
              score: result.scores[area]!,
              usedMs: result.usedMs[area]!,
            ),
          );
        }
      });

  /// Saves a finished round of the Classic mode, together with everything it
  /// changed.
  Future<void> saveRound(
    RoundResult round, {
    required Day day,
    required bool ofDay,
    required Progress progress,
  }) => transaction(() async {
    await into(classicRoundRows).insert(_roundRow(round, day, ofDay: ofDay));
    await saveClassicLevels(progress.classic);
    if (ofDay) await saveProgress(progress);
  });

  static ClassicRoundRowsCompanion _roundRow(
    RoundResult round,
    Day day, {
    required bool ofDay,
  }) => ClassicRoundRowsCompanion.insert(
    day: day,
    ofDay: ofDay,
    exercise: round.exercise.key,
    level: round.level,
    score: round.score,
    rightCount: round.rightCount,
    wrongCount: round.wrongCount,
  );

  /// Saves which level the player chose for each Classic exercise, and how
  /// good they are at it.
  Future<void> saveClassicLevels(
    ClassicProgress classic,
  ) => transaction(() async {
    await delete(classicLevelRows).go();
    for (final MapEntry(key: exercise, value: level)
        in classic.chosen.entries) {
      await into(classicLevelRows).insert(
        ClassicLevelRowsCompanion.insert(exercise: exercise.key, level: level),
      );
    }
    for (final MapEntry(key: exercise, value: skill)
        in classic.skills.entries) {
      await into(classicSkillRows).insertOnConflictUpdate(
        ClassicSkillRowsCompanion.insert(exercise: exercise.key, skill: skill),
      );
    }
  });

  /// Saves that the player swapped in [exercise] on [day].
  Future<void> saveSwap(Exercise exercise, Day day) => into(classicSwapRows)
      .insertOnConflictUpdate(
        ClassicSwapRowsCompanion.insert(day: day, exercise: exercise.key),
      );

  /// Empties the save file.
  Future<void> eraseAll() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });

  /// Replaces the progress [before] with [after], which came together with the
  /// progress of an account.
  Future<void> saveMerged({
    required Progress before,
    required Progress after,
    required SyncMemory memory,
  }) => transaction(() async {
    for (final MapEntry(key: day, value: result) in after.results.entries) {
      if (result != before.results[day]) await _saveScores(day, result);
    }
    for (final MapEntry(key: seed, value: result) in after.challenges.entries) {
      if (result != before.challenges[seed]) await saveChallenge(seed, result);
    }
    await _saveMergedRounds(before.classic, after.classic);
    await saveClassicLevels(after.classic);
    for (final MapEntry(key: day, value: exercise)
        in after.classic.swaps.entries) {
      await saveSwap(exercise, day);
    }
    await saveProgress(after);
    await saveName(after.name);
    await saveSync(memory);
  });

  Future<void> _saveMergedRounds(
    ClassicProgress before,
    ClassicProgress after,
  ) async {
    List<Object> facts(List<RoundResult> rounds) => [
      for (final round in rounds) ...[
        round.exercise,
        round.level,
        round.score,
        round.rightCount,
        round.wrongCount,
      ],
    ];
    for (final MapEntry(key: day, value: rounds) in after.days.entries) {
      if (listEquals(facts(before.roundsOn(day)), facts(rounds))) continue;
      await (delete(classicRoundRows)
            ..where((row) => row.day.equalsValue(day) & row.ofDay.equals(true)))
          .go();
      for (final round in rounds) {
        await into(classicRoundRows).insert(_roundRow(round, day, ofDay: true));
      }
    }
    // The rounds that won the most points may be on another phone, or not
    // count for their day any more. A round without answers stands for them.
    final saved = (await _loadClassic()).best;
    for (final MapEntry(key: (exercise, level), value: score)
        in after.best.entries) {
      if (score <= (saved[(exercise, level)] ?? -1)) continue;
      final round = RoundResult(
        exercise: exercise,
        level: level,
        score: score,
        rightCount: 0,
        wrongCount: 0,
      );
      await into(classicRoundRows)
          .insert(_roundRow(round, const Day.fromNumber(0), ofDay: false));
    }
  }

  /// Empties the progress and what is known about the account. The settings
  /// stay.
  Future<void> eraseProgress() => transaction(() async {
    for (final table in allTables) {
      if (table != savedValues) await delete(table).go();
    }
    await _saveValue(_quickRun, '0');
    await saveName(null);
    await saveSync(null);
  });

  Future<void> saveName(String? name) => _saveOrForget(_name, name);

  Future<SyncMemory?> loadSync() async => switch (await (select(
    savedValues,
  )..where((row) => row.name.equals(_sync))).getSingleOrNull()) {
    null => null,
    final row => SyncMemory.parse(row.value),
  };

  Future<void> saveSync(SyncMemory? memory) =>
      _saveOrForget(_sync, memory?.toString());

  Future<void> _saveOrForget(String name, String? value) => value == null
      ? (delete(savedValues)..where((row) => row.name.equals(name))).go()
      : _saveValue(name, value);

  /// Saves areas, best points, steps, streak and badges.
  Future<void> saveProgress(Progress progress) => transaction(() async {
    for (final area in progress.areas.values) {
      await into(areaRows).insertOnConflictUpdate(
        AreaRowsCompanion.insert(
          area: area.area,
          growth: area.growth,
          step: area.step,
          highestStep: area.highestStep,
          level: area.level,
          trialResting: area.trialResting,
          lastPractice: Value(progress.lastPractice[area.area]),
        ),
      );
    }
    for (final MapEntry(key: puzzle, value: score)
        in progress.bestPractice.entries) {
      await into(puzzleRows).insertOnConflictUpdate(
        PuzzleRowsCompanion.insert(puzzle: puzzle.key, bestScore: score),
      );
    }
    for (final MapEntry(key: puzzle, value: step) in progress.steps.entries) {
      await into(puzzleStepRows).insertOnConflictUpdate(
        PuzzleStepRowsCompanion.insert(puzzle: puzzle.key, step: step),
      );
    }
    final streak = progress.streak;
    await into(streakRows).insertOnConflictUpdate(
      StreakRowsCompanion.insert(
        id: const Value(1),
        current: streak.current,
        best: streak.best,
        last: Value(streak.last),
        rest: Value(streak.rest),
      ),
    );
    await _saveBadges(progress);
  });

  Future<Settings> loadSettings() async {
    final values = await _loadValues();
    bool read(String name, {required bool byDefault}) => switch (values[name]) {
      null => byDefault,
      final saved => saved == 'on',
    };
    const usual = Settings();
    // Off is saved as a word.
    final reminder = int.tryParse(values[_reminder] ?? '');
    // Saves from before the welcome pages have no such value.
    final hasPlayed = await (select(answers)..limit(1)).getSingleOrNull();
    return Settings(
      sound: read(_sound, byDefault: usual.sound),
      vibration: read(_vibration, byDefault: usual.vibration),
      lessMotion: read(_lessMotion, byDefault: usual.lessMotion),
      reminder: reminder,
      lastReminder:
          int.tryParse(values[_lastReminder] ?? '') ??
          reminder ??
          usual.lastReminder,
      isWelcomed: read(_isWelcomed, byDefault: hasPlayed != null),
      language: Language.fromCode(values[_language]) ?? Language.ofPhone(),
    );
  }

  Future<void> saveSettings(Settings settings) => transaction(() async {
    String write({required bool on}) => on ? 'on' : 'off';
    await _saveValue(_sound, write(on: settings.sound));
    await _saveValue(_vibration, write(on: settings.vibration));
    await _saveValue(_lessMotion, write(on: settings.lessMotion));
    await _saveValue(_reminder, '${settings.reminder ?? 'off'}');
    await _saveValue(_lastReminder, '${settings.lastReminder}');
    await _saveValue(_isWelcomed, write(on: settings.isWelcomed));
    await _saveValue(_language, settings.language.code);
  });

  Future<Map<String, String>> _loadValues() async => {
    for (final row in await select(savedValues).get()) row.name: row.value,
  };

  Future<void> _saveValue(String name, String value) => into(savedValues)
      .insertOnConflictUpdate(
        SavedValuesCompanion.insert(name: name, value: value),
      );

  Future<void> _saveBadges(Progress progress) async {
    for (final MapEntry(key: badge, value: day) in progress.badges.entries) {
      await into(badgeRows).insertOnConflictUpdate(
        BadgeRowsCompanion.insert(badge: badge.key, day: day),
      );
    }
  }
}
