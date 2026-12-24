import 'dart:math';

import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/daily_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/flow/trial_game.dart';
import 'package:brain_crown/main.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/game_tester.dart';

/// Plays 60 days at full speed through the same code as the screens. Each
/// evening the game is opened again from its save file, and compared with a
/// second reckoning that is written from the plan alone.
void main() {
  // The game asks the phone for its language.
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (name, skill, seed) in const [
    ('strong', 9.0, 1),
    ('average', 6.0, 2),
    ('beginner', 3.0, 3),
  ]) {
    test('60 days of a $name player', () async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final player = _Player(skill, Random(seed));
      final plan = _Reckoning();
      final start = Day(2027, 1, 4);

      for (var number = 0; number < 60; number++) {
        final day = start + number;
        final clock = TestClock(
          DateTime(day.year, day.month, day.dayOfMonth, 9),
        );
        var app = await _open(database, clock);

        // Every 5th day has no test, and two misses in a row end the streak.
        final skipsTest = number % 5 == 4 || number == 40;
        if (!skipsTest) {
          if (number % 7 == 3) {
            // Close the game after a few answers, with a question on screen.
            _playSome(app, player, answers: 6);
            app = await _reopen(app, database, clock);
          }
          plan.test(day, player.playTest(app));
        }
        if (number % 3 != 2) {
          for (final area in Area.values) {
            final puzzle = Puzzle.of(area)[number % 2];
            plan.practice(day, puzzle, player.playPractice(app, puzzle));
          }
        }
        for (final area in Area.values) {
          final trial = app.read(progressProvider).areas[area]!.openTrial;
          expect(trial != null, plan.hasTrial(area), reason: '$day $area');
          if (trial != null) plan.trial(area, player.playTrial(app, area));
        }

        app = await _reopen(app, database, clock);
        plan.check(app.read(progressProvider), day);
        app.dispose();
      }
      printOnFailure(plan.toString());
      expect(plan.testCount, greaterThan(40));
      if (skill > 5) expect(plan.levels[Area.logic], greaterThan(0));
    });
  }
}

Future<ProviderContainer> _open(AppDatabase database, TestClock clock) =>
    openGame(database, clock: clock.call);

/// Opens the save file again, after every write is done.
Future<ProviderContainer> _reopen(
  ProviderContainer app,
  AppDatabase database,
  TestClock clock,
) async {
  await pumpEventQueue();
  app.dispose();
  return await _open(database, clock);
}

void _playSome(ProviderContainer app, _Player player, {required int answers}) {
  final open = app.listen(dailyGameProvider, (_, _) {});
  final game = app.read(dailyGameProvider.notifier);
  for (var i = 0; i < answers; i++) {
    if (open.read().stage != GameStage.playing) game.begin();
    player.answers.add(player.answer(open.read().question));
    game
      ..answer(player.answers.last)
      ..next();
  }
  if (open.read().stage != GameStage.playing) game.begin();
  open.close();
}

/// Answers like a person: easy steps are mostly right and hard ones mostly
/// wrong.
class _Player {
  new(this.skill, this.random);

  final double skill;
  final Random random;

  /// Answers of a daily test that was cut short.
  List<Outcome> answers = [];

  Outcome answer(Question question) {
    final chance = 1 / (1 + exp((question.step - skill) * 0.6));
    return Outcome(
      puzzle: question.puzzle,
      step: question.step,
      right: random.nextDouble() < chance,
      usedMs: (question.limitMs * (0.05 + 0.9 * random.nextDouble())).round(),
      limitMs: question.limitMs,
    );
  }

  List<Outcome> _play(
    ProviderSubscription<GameState> open,
    Game game,
    List<Outcome> given,
  ) {
    while (open.read().stage != GameStage.finished) {
      if (open.read().stage != GameStage.playing) game.begin();
      given.add(answer(open.read().question));
      game
        ..answer(given.last)
        ..next();
    }
    open.close();
    return given;
  }

  List<Outcome> playTest(ProviderContainer app) {
    final given = _play(
      app.listen(dailyGameProvider, (_, _) {}),
      app.read(dailyGameProvider.notifier),
      answers,
    );
    answers = [];
    return given;
  }

  List<Outcome> playPractice(ProviderContainer app, Puzzle puzzle) => _play(
    app.listen(practiceGameProvider(puzzle), (_, _) {}),
    app.read(practiceGameProvider(puzzle).notifier),
    [],
  );

  List<Outcome> playTrial(ProviderContainer app, Area area) => _play(
    app.listen(trialGameProvider(area), (_, _) {}),
    app.read(trialGameProvider(area).notifier),
    [],
  );
}

/// The plan's rules once more, written as plainly as possible and without any
/// code of the game.
class _Reckoning {
  static const _ceilings = [30.0, 70.0, 100.0];
  static const _testGains = [4.0, 2.0, 1.2];
  static const _practiceGains = [1.5, 0.75, 0.45];

  final Map<Area, double> growth = {for (final area in Area.values) area: 0.0};
  final Map<Area, int> steps = {for (final area in Area.values) area: 2};
  final Map<Area, int> highest = {for (final area in Area.values) area: 2};
  final Map<Area, int> levels = {for (final area in Area.values) area: 0};
  final Map<Area, bool> resting = {for (final area in Area.values) area: false};
  final puzzleSteps = <Puzzle, int>{};
  final best = <Puzzle, double>{};
  final practised = <Area, Day>{};
  final scores = <Day, Map<Area, double>>{};
  final crowns = <Area>{};
  final badges = <String>{};
  final streaks = <int>[];
  int quick = 0;

  int get testCount => scores.length;

  static double _speed(Outcome one) =>
      min(1, max(0, (one.limitMs - one.usedMs) / (0.75 * one.limitMs)));

  static double _score(Outcome one, num points) =>
      one.right ? points * (0.7 + 0.3 * _speed(one)) : 0;

  void _countQuick(List<Outcome> answers) {
    for (final one in answers) {
      quick = one.right && one.usedMs <= one.limitMs / 4 ? quick + 1 : 0;
      if (quick >= 10) badges.add('quick_thinker');
    }
  }

  void _grow(Area area, double amount) =>
      growth[area] = min(_ceilings[levels[area]!], growth[area]! + amount);

  void test(Day day, List<Outcome> answers) {
    expect(answers, hasLength(20));
    _countQuick(answers);
    final today = <Area, double>{};
    for (final area in Area.values) {
      final own = answers.where((one) => one.area == area).toList();
      expect([for (final one in own) one.step], [1, 3, 5, 7, 9]);
      var total = 0.0;
      for (final (i, points) in const [10, 15, 20, 25, 30].indexed) {
        total += _score(own[i], points);
      }
      today[area] = total;
      _grow(area, _testGains[levels[area]!] * total / 100);
      final puzzle = own.first.puzzle;
      final start = _startOf(puzzle);
      if (own.any((one) => one.right && one.step > start)) {
        puzzleSteps[puzzle] = start + 1;
      }
      if (own.any((one) => one.right && one.step > steps[area]!)) {
        steps[area] = steps[area]! + 1;
        highest[area] = max(highest[area]!, steps[area]!);
      }
      resting[area] = false;
    }
    scores[day] = today;
    final top = today.values.reduce(max);
    if (top > 0) {
      crowns.add(today.entries.firstWhere((one) => one.value == top).key);
    }
    _countStreak();

    final yesterday = scores[day + -1];
    final low = today.values.reduce(min);
    badges.addAll([
      'first_light',
      if (streaks.last >= 7) 'full_week',
      if (streaks.last >= 30) 'full_month',
      if (low >= 60 && top - low <= 5) 'all_rounder',
      if (crowns.length == 4) 'four_crowns',
    ]);
    if (yesterday != null) {
      final weakest = yesterday.values.reduce(min);
      final area = yesterday.entries
          .firstWhere((one) => one.value == weakest)
          .key;
      if (today[area]! - weakest >= 20) badges.add('comeback');
    }
    _checkFull();
  }

  /// A new puzzle starts halfway between step 2 and the step of its area.
  int _startOf(Puzzle puzzle) =>
      puzzleSteps[puzzle] ?? ((2 + steps[puzzle.area]!) / 2).floor();

  void _checkFull() {
    if (growth.values.every((one) => one >= 100)) badges.add('full_colour');
  }

  /// Counts the whole streak again from the first day.
  void _countStreak() {
    int? last;
    int? rest;
    var streak = 0;
    streaks.clear();
    for (final day in scores.keys) {
      final d = day.number;
      if (last == null || d - last == 1) {
        streak++;
      } else if (d - last == 2 && (rest == null || d - 1 - rest >= 7)) {
        rest = d - 1;
        streak++;
      } else {
        streak = 1;
        rest = null;
      }
      last = d;
      streaks.add(streak);
    }
  }

  void practice(Day day, Puzzle puzzle, List<Outcome> answers) {
    final area = puzzle.area;
    expect({for (final one in answers) one.puzzle}, {puzzle});
    expect(answers, hasLength(8));
    _countQuick(answers);
    var points = 0.0;
    var step = _startOf(puzzle);
    var isFlawless = true;
    highest[area] = max(highest[area]!, step);
    var row = 0;
    for (final one in answers) {
      expect(one.step, step, reason: 'the step that practice follows');
      points += _score(one, 10 * one.step);
      if (!one.right) {
        step = max(1, step - 1);
        row = 0;
        isFlawless = false;
      } else if (++row == 2 || (isFlawless && one.usedMs <= one.limitMs / 4)) {
        step = min(12, step + 1);
        row = 0;
      }
      highest[area] = max(highest[area]!, step);
    }
    steps[area] = step;
    puzzleSteps[puzzle] = step;
    if (practised[area] != day) {
      final rights = answers.where((one) => one.right).length;
      _grow(area, _practiceGains[levels[area]!] * rights / 8);
    }
    practised[area] = day;
    best[puzzle] = max(best[puzzle] ?? 0, points);
    resting[area] = false;
    _checkFull();
  }

  bool hasTrial(Area area) => switch (levels[area]!) {
    0 => growth[area]! >= 30 && highest[area]! >= 5 && !resting[area]!,
    1 => growth[area]! >= 70 && highest[area]! >= 9 && !resting[area]!,
    _ => false,
  };

  void trial(Area area, List<Outcome> answers) {
    expect(answers, hasLength(5));
    expect(answers.map((one) => one.step).toSet(), {
      if (levels[area] == 0) 6 else 10,
    });
    if (answers.where((one) => one.right).length >= 4) {
      levels[area] = levels[area]! + 1;
    } else {
      resting[area] = true;
    }
  }

  void check(Progress saved, Day day) {
    for (final area in Area.values) {
      final own = saved.areas[area]!;
      expect(own.growth, closeTo(growth[area]!, 1e-6), reason: '$day $area');
      expect(own.step, steps[area], reason: '$day $area');
      expect(own.highestStep, highest[area], reason: '$day $area');
      expect(own.level.index, levels[area], reason: '$day $area');
      expect(own.trialResting, resting[area], reason: '$day $area');
    }
    expect(saved.steps, puzzleSteps, reason: '$day');
    for (final puzzle in Puzzle.values) {
      final points = best[puzzle] ?? 0;
      expect(
        saved.bestPractice[puzzle] ?? 0,
        closeTo(points, 1e-6),
        reason: '$day $puzzle',
      );
      expect(Medal.of(points)?.name, switch (points) {
        >= 600 => 'gold',
        >= 400 => 'silver',
        >= 150 => 'bronze',
        _ => null,
      });
    }
    final sorted = [...levels.values]..sort();
    expect(saved.level.index, sorted[1], reason: '$day overall level');
    expect(saved.results.length, scores.length, reason: '$day');
    if (streaks.isNotEmpty) {
      expect(saved.streak.current, streaks.last, reason: '$day streak');
      expect(saved.streak.best, streaks.reduce(max), reason: '$day best');
    }
    expect(
      {for (final badge in saved.badges.keys) badge.key},
      badges,
      reason: '$day badges',
    );
  }

  @override
  String toString() => 'growth $growth, levels $levels, badges $badges';
}
