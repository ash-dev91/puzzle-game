import 'dart:convert';
import 'dart:io';

import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Loads the game's own fonts, which tests leave out.
Future<void> loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font
        in (family['fonts']! as List).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
  // The phone's own font, which the Google button uses.
  final flutter = Platform.environment['FLUTTER_ROOT'];
  final roboto = File(
    '$flutter/bin/cache/artifacts/material_fonts/Roboto-Medium.ttf',
  );
  final bytes = roboto.readAsBytesSync();
  await (FontLoader(
    'Roboto',
  )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
}

/// A player who has played for ten days, up to [lastDay] (January 5, 2027 in
/// the tests).
Progress weekOfProgress({Day? lastDay}) {
  final today = lastDay ?? Day(2027, 1, 5);
  const usedMs = {
    Area.logic: 1,
    Area.calculation: 1,
    Area.memory: 1,
    Area.visual: 1,
  };
  const scores = {
    Area.logic: 92.0,
    Area.calculation: 78.0,
    Area.memory: 64.0,
    Area.visual: 71.0,
  };
  const growth = {
    Area.logic: 58.0,
    Area.calculation: 30.0,
    Area.memory: 21.0,
    Area.visual: 27.0,
  };
  return Progress.fresh().copyWith(
    areas: {
      for (final MapEntry(key: area, value: grown) in growth.entries)
        area: AreaProgress(
          area: area,
          growth: grown,
          step: 6,
          highestStep: 6,
          level: area == Area.logic ? Level.master : Level.junior,
        ),
    },
    bestPractice: const {
      Puzzle.scales: 612,
      Puzzle.picture: 455,
      Puzzle.missing: 288,
    },
    lastPractice: {Area.logic: today},
    results: {
      for (final (back, lower) in const [
        (0, 0),
        (1, 6),
        (2, 3),
        (4, 9),
        (5, 16),
        (6, 20),
        (9, 25),
        (10, 12),
      ])
        today + -back: TestResult(
          scores: {
            for (final MapEntry(key: area, value: score) in scores.entries)
              area: score - lower * (area.index + 1) / 2,
          },
          usedMs: usedMs,
        ),
    },
    badges: {Badge.firstLight: today + -10, Badge.quickThinker: today + -1},
    streak: Streak(current: 6, best: 9, last: today, rest: today + -3),
  );
}

/// Puts [progress] in the save file.
Future<void> saveProgress(AppDatabase database, Progress progress) async {
  for (final MapEntry(key: day, value: result) in progress.results.entries) {
    await database.saveResult(day, result, progress);
  }
}

/// A Classic round with [right] right answers and one wrong one.
RoundResult classicRound(
  Exercise exercise,
  int right, [
  Level level = Level.junior,
]) {
  var round = ClassicRound.start(exercise, level);
  for (var i = 0; i < right; i++) {
    if (i == 6) round = round.after(right: false);
    round = round.after(right: true);
  }
  return round.result;
}

/// Gives the player some medals in the Classic mode.
void playSomeClassic(ProviderContainer app) {
  final keeper = app.read(progressProvider.notifier);
  for (final round in [
    classicRound(Exercise.balls, 30),
    classicRound(Exercise.balls, 12, Level.master),
    classicRound(Exercise.stars, 9),
    classicRound(Exercise.windows, 9),
    classicRound(Exercise.sums, 30),
    classicRound(Exercise.sums, 30, Level.master),
    classicRound(Exercise.sums, 7, Level.genius),
    classicRound(Exercise.web, 5),
  ]) {
    keeper.finishRound(round, day: null);
  }
}

/// The four rounds of each of [count] days up to [last], with about [score]
/// points in each round.
Iterable<(Day, RoundResult)> classicDays(
  int count, {
  required Day last,
  int score = 400,
}) sync* {
  var classic = const ClassicProgress();
  for (var ago = count - 1; ago >= 0; ago--) {
    final day = last + -ago;
    for (final (place, exercise) in classic.exercisesOn(day).indexed) {
      final round = RoundResult(
        exercise: exercise,
        level: Level.junior,
        // Some days are better than others.
        score: score + (ago * 37 + place * 53) % 90 - 45,
        rightCount: 12,
        wrongCount: 1,
      );
      yield (day, round);
      classic = classic.afterRound(round, day: day);
    }
  }
}

/// Plays Classic on [count] days up to yesterday.
void playClassicDays(ProviderContainer app, int count, {int score = 400}) {
  final keeper = app.read(progressProvider.notifier);
  for (final (day, round) in classicDays(
    count,
    last: keeper.today + -1,
    score: score,
  )) {
    keeper.finishRound(round, day: day);
  }
}

/// Plays days until every exercise is open, always with the first exercise of
/// each area.
void openAllExercises(ProviderContainer app) {
  final keeper = app.read(progressProvider.notifier);
  for (var day = keeper.today + -30; day < keeper.today; day += 1) {
    if (app.read(progressProvider).classic.nextUnlock == null) return;
    for (final area in Exercise.areasInOrder) {
      keeper.finishRound(
        RoundResult(
          exercise: Exercise.of(area).first,
          level: Level.junior,
          score: 500,
          rightCount: 12,
          wrongCount: 1,
        ),
        day: day,
      );
    }
  }
}
