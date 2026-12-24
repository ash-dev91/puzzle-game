import 'dart:convert';

import 'package:brain_crown/data/progress.dart';
import 'package:brain_engine/brain_engine.dart';

/// Writes the part of [Progress] that belongs in an account as text, and reads
/// it again. A half-played test stays on its phone.
///
/// Equal progress always gives equal text.
abstract final class ProgressText {
  /// Raise this whenever the text changes, and also when a new area, puzzle,
  /// exercise, level or badge is added. A game that knows only an older version
  /// then leaves the save alone, and can't drop what it doesn't know.
  ///
  /// Version 2 added the steps of the puzzles and the skills in Classic.
  static const int version = 2;

  static String write(Progress progress) => jsonEncode({
    'name': ?progress.name,
    'areas': {
      for (final MapEntry(key: area, value: one) in progress.areas.entries)
        area.key: {
          'growth': one.growth,
          'step': one.step,
          'highestStep': one.highestStep,
          'level': one.level.name,
          'trialResting': one.trialResting,
          if (progress.lastPractice[area] case final day?)
            'lastPractice': '$day',
        },
    }.sorted,
    'practice': {
      for (final MapEntry(key: puzzle, value: score)
          in progress.bestPractice.entries)
        puzzle.key: score,
    }.sorted,
    'steps': {
      for (final MapEntry(key: puzzle, value: step) in progress.steps.entries)
        puzzle.key: step,
    }.sorted,
    'results': _writeResults(progress.results),
    'challenges': _writeResults(progress.challenges),
    'badges': {
      for (final MapEntry(key: badge, value: day) in progress.badges.entries)
        badge.key: '$day',
    }.sorted,
    'streak': {
      'current': progress.streak.current,
      'best': progress.streak.best,
      if (progress.streak.last case final day?) 'last': '$day',
      if (progress.streak.rest case final day?) 'rest': '$day',
    },
    'classic': _writeClassic(progress.classic),
  });

  static Map<String, Object> _writeResults(Map<Object, TestResult> results) => {
    for (final MapEntry(key: test, value: result) in results.entries)
      '$test': {
        for (final area in Area.values)
          area.key: [result.scores[area]!, result.usedMs[area]!],
      },
  }.sorted;

  static Map<String, Object> _writeClassic(ClassicProgress classic) => {
    'days': {
      for (final MapEntry(key: day, value: rounds) in classic.days.entries)
        '$day': [
          for (final round in rounds)
            [
              round.exercise.key,
              round.level.name,
              round.score,
              round.rightCount,
              round.wrongCount,
            ],
        ],
    }.sorted,
    'best': {
      for (final MapEntry(key: (exercise, level), value: score)
          in classic.best.entries)
        '${exercise.key} ${level.name}': score,
    }.sorted,
    'chosen': {
      for (final MapEntry(key: exercise, value: level)
          in classic.chosen.entries)
        exercise.key: level.name,
    }.sorted,
    'swaps': {
      for (final MapEntry(key: day, value: exercise) in classic.swaps.entries)
        '$day': exercise.key,
    }.sorted,
    'skills': {
      for (final MapEntry(key: exercise, value: skill)
          in classic.skills.entries)
        exercise.key: skill,
    }.sorted,
  };

  static Progress read(String text) {
    final all = jsonDecode(text) as Map<String, dynamic>;
    Map<String, dynamic> part(String name) => all[name] as Map<String, dynamic>;
    final areas = part('areas').cast<String, Map<String, dynamic>>();
    final streak = part('streak');
    return Progress(
      name: all['name'] as String?,
      areas: {
        for (final area in Area.values)
          area: switch (areas[area.key]) {
            null => AreaProgress(area: area),
            final one => AreaProgress(
              area: area,
              growth: (one['growth'] as num).toDouble(),
              step: one['step'] as int,
              highestStep: one['highestStep'] as int,
              level: Level.values.byName(one['level'] as String),
              trialResting: one['trialResting'] as bool,
            ),
          },
      },
      lastPractice: {
        for (final area in Area.values)
          area: ?_day(areas[area.key]?['lastPractice']),
      },
      bestPractice: {
        for (final MapEntry(:key, :value) in part('practice').entries)
          Puzzle.fromKey(key): (value as num).toDouble(),
      },
      steps: {
        if (all['steps'] case final Map<String, dynamic> steps)
          for (final MapEntry(:key, :value) in steps.entries)
            Puzzle.fromKey(key): value as int,
      },
      results: {
        for (final MapEntry(:key, :value) in part('results').entries)
          Day.parse(key): _readResult(value as Map<String, dynamic>),
      },
      challenges: {
        for (final MapEntry(:key, :value) in part('challenges').entries)
          TestSeed.parse(key): _readResult(value as Map<String, dynamic>),
      },
      badges: {
        for (final MapEntry(:key, :value) in part('badges').entries)
          Badge.fromKey(key)!: _day(value)!,
      },
      streak: Streak(
        current: streak['current'] as int,
        best: streak['best'] as int,
        last: _day(streak['last']),
        rest: _day(streak['rest']),
      ),
      classic: _readClassic(part('classic')),
    );
  }

  static Day? _day(Object? text) => text == null ? null : Day.parse('$text');

  static TestResult _readResult(Map<String, dynamic> areas) => TestResult(
    scores: {
      for (final area in Area.values)
        area: ((areas[area.key] as List).first as num).toDouble(),
    },
    usedMs: {
      for (final area in Area.values)
        area: (areas[area.key] as List).last as int,
    },
  );

  static ClassicProgress _readClassic(Map<String, dynamic> all) {
    Iterable<MapEntry<String, dynamic>> part(String name) =>
        (all[name] as Map<String, dynamic>).entries;
    return ClassicProgress(
      days: {
        for (final MapEntry(:key, :value) in part('days'))
          Day.parse(key): [
            for (final round in (value as List).cast<List<dynamic>>())
              RoundResult(
                exercise: Exercise.fromKey(round[0] as String)!,
                level: Level.values.byName(round[1] as String),
                score: round[2] as int,
                rightCount: round[3] as int,
                wrongCount: round[4] as int,
              ),
          ],
      },
      best: {
        for (final MapEntry(:key, :value) in part('best'))
          if (key.split(' ') case [final exercise, final level])
            (Exercise.fromKey(exercise)!, Level.values.byName(level)):
                value as int,
      },
      chosen: {
        for (final MapEntry(:key, :value) in part('chosen'))
          Exercise.fromKey(key)!: Level.values.byName(value as String),
      },
      swaps: {
        for (final MapEntry(:key, :value) in part('swaps'))
          Day.parse(key): Exercise.fromKey(value as String)!,
      },
      skills: {
        if (all['skills'] case final Map<String, dynamic> skills)
          for (final MapEntry(:key, :value) in skills.entries)
            Exercise.fromKey(key)!: (value as num).toDouble(),
      },
    );
  }
}

extension<T> on Map<String, T> {
  Map<String, T> get sorted => {
    for (final key in [...keys]..sort()) key: this[key] as T,
  };
}
