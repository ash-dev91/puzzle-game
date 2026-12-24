import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

Outcome _outcome({
  Area area = Area.logic,
  int step = 1,
  bool right = true,
  int usedMs = 0,
  int limitMs = 10000,
}) => Outcome(
  puzzle: Puzzle.of(area).first,
  step: step,
  right: right,
  usedMs: usedMs,
  limitMs: limitMs,
);

TestResult _result(List<double> scores, [List<int>? usedMs]) => TestResult(
  scores: Map.fromIterables(Area.values, scores),
  usedMs: Map.fromIterables(Area.values, usedMs ?? [1, 1, 1, 1]),
);

void main() {
  group('question score', () {
    test('matches the example in the plan', () {
      expect(
        questionScore(points: 20, right: true, usedMs: 6000, limitMs: 15000),
        closeTo(18.8, 1e-9),
      );
    });

    test('is full in the first quarter and 70% at the end', () {
      double at(int usedMs) => questionScore(
        points: 100,
        right: true,
        usedMs: usedMs,
        limitMs: 10000,
      );
      expect(at(0), 100);
      expect(at(2500), 100);
      expect(at(2600), lessThan(100));
      expect(at(10000), closeTo(70, 1e-9));
    });

    test('is nothing for a wrong answer', () {
      expect(
        questionScore(points: 30, right: false, usedMs: 0, limitMs: 10000),
        0,
      );
    });
  });

  group('test result', () {
    test('a perfect test scores 100 everywhere', () {
      final result = TestResult.of([
        for (var i = 0; i < DailyTest.length; i++)
          _outcome(area: DailyTest.areaAt(i)),
      ]);
      expect(result.scores.values, everyElement(closeTo(100, 1e-9)));
      expect(result.overall, closeTo(100, 1e-9));
    });

    test('the crown goes to the most points before rounding', () {
      expect(_result([80.4, 80.1, 80.2, 80.3]).crown, Area.logic);
      expect(_result([10, 20, 90, 30]).crown, Area.memory);
    });

    test('the faster area wins a tie', () {
      expect(_result([50, 80, 80, 10], [1, 900, 800, 1]).crown, Area.memory);
    });

    test('nobody gets a crown when every answer is wrong', () {
      expect(_result([0, 0, 0, 0]).crown, isNull);
    });
  });

  group('growth', () {
    const fresh = AreaProgress(area: Area.logic);

    test('starts at step 2 with an empty area', () {
      expect(fresh.step, 2);
      expect(fresh.growth, 0);
      expect(fresh.level, Level.junior);
    });

    test('adds the amounts from the plan', () {
      double test(Level level, double score) => AreaProgress(
        area: Area.logic,
        level: level,
      ).afterTest(score: score, outcomes: const []).growth;
      expect(test(Level.junior, 100), 4);
      expect(test(Level.junior, 50), 2);
      expect(test(Level.master, 100), 2);
      expect(test(Level.genius, 100), closeTo(1.2, 1e-9));
    });

    test('waits at 30% until the Master trial is passed', () {
      const nearly = AreaProgress(
        area: Area.logic,
        growth: 29,
        highestStep: 5,
        step: 5,
      );
      final full = nearly.afterTest(score: 100, outcomes: const []);
      expect(full.growth, 30);
      expect(full.openTrial, Trial.master);

      // A trial that was started and never passed.
      final started = full.afterTrialStart();
      expect(started.level, Level.junior);
      expect(started.openTrial, isNull);
      expect(
        started.afterTest(score: 0, outcomes: const []).openTrial,
        Trial.master,
      );

      final passed = started.afterTrialPassed(Trial.master);
      expect(passed.level, Level.master);
      expect(passed.growth, 30);
      expect(passed.trialResting, isFalse);
      expect(passed.afterTest(score: 100, outcomes: const []).growth, 32);
    });

    test('a trial never skips a level or starts too early', () {
      const early = AreaProgress(area: Area.logic, growth: 20);
      expect(early.afterTrialStart().trialResting, isFalse);
      expect(early.afterTrialPassed(Trial.genius).level, Level.junior);
    });

    test('keeps the trial shut below the step it needs', () {
      const full = AreaProgress(area: Area.logic, growth: 30, highestStep: 4);
      expect(full.openTrial, isNull);
      const ready = AreaProgress(area: Area.logic, growth: 30, highestStep: 5);
      expect(ready.openTrial, Trial.master);
    });

    test('stops at 100%', () {
      const nearly = AreaProgress(
        area: Area.logic,
        growth: 99.5,
        level: Level.genius,
      );
      expect(nearly.afterTest(score: 100, outcomes: const []).growth, 100);
    });

    test('a harder right answer moves the step up once a test', () {
      final grown = fresh.afterTest(
        score: 50,
        outcomes: [_outcome(step: 3), _outcome(step: 5), _outcome(step: 7)],
      );
      expect(grown.step, 3);
      final same = fresh.afterTest(
        score: 50,
        outcomes: [_outcome(), _outcome(step: 5, right: false)],
      );
      expect(same.step, 2);
    });

    test('the overall level is the one held in three areas', () {
      const junior = Level.junior;
      const master = Level.master;
      const genius = Level.genius;
      expect(Level.overall([master, master, junior, junior]), junior);
      expect(Level.overall([master, genius, junior, master]), master);
      expect(Level.overall([genius, genius, genius, junior]), genius);
    });
  });

  group('practice', () {
    // The slowest answer that still counts.
    PracticeRun play(int step, List<bool> answers, {int usedMs = 10000}) {
      var run = PracticeRun.start(step);
      for (final right in answers) {
        run = run.after(_outcome(step: run.step, right: right, usedMs: usedMs));
      }
      return run;
    }

    test('two right answers in a row move up, one wrong moves down', () {
      expect(play(2, [true]).step, 2);
      expect(play(2, [true, true]).step, 3);
      expect(play(2, [true, true, true]).step, 3);
      expect(play(2, [true, true, true, true]).step, 4);
      expect(play(4, [true, false, true]).step, 3);
      expect(play(4, [false]).step, 3);
    });

    test('quick answers climb faster until the first mistake', () {
      PracticeRun quick(int step, List<bool> answers) =>
          play(step, answers, usedMs: 2500);
      expect(quick(2, [true]).step, 3);
      expect(quick(2, List.filled(8, true)).step, 10);
      expect(quick(2, [true, true, false]).step, 3);
      expect(quick(2, [true, true, false, true]).step, 3);
      expect(quick(2, [true, true, false, true, true]).step, 4);
      expect(quick(12, [true, true]).step, 12);
      expect(quick(5, [true, false]).startStep, 5);
      // Just too slow.
      expect(play(2, [true], usedMs: 2501).step, 2);
    });

    test('a new puzzle starts between a new player and the area', () {
      int start(int step) =>
          AreaProgress(area: Area.logic, step: step).stepOfNewPuzzle;
      expect([1, 2, 3, 4, 8, 12].map(start), [1, 2, 2, 3, 5, 7]);
    });

    test('stays between steps 1 and 12', () {
      expect(play(1, [false, false]).step, 1);
      expect(play(12, [true, true, true, true]).step, 12);
    });

    test('remembers the highest step for the trials', () {
      final run = play(4, [true, true, false, false]);
      expect(run.step, 3);
      expect(run.highestStep, 5);
    });

    test('scores ten points a step', () {
      final run = play(2, List.filled(8, true));
      expect(run.isFinished, isTrue);
      // Without any speed, a right answer earns 70%.
      expect(run.score, closeTo(7.0 * (2 + 2 + 3 + 3 + 4 + 4 + 5 + 5), 1e-9));
      expect(
        play(2, List.filled(8, true), usedMs: 0).score,
        closeTo(10.0 * (2 + 3 + 4 + 5 + 6 + 7 + 8 + 9), 1e-9),
      );
    });

    test('grows the brain only the first time each day', () {
      const area = AreaProgress(area: Area.visual);
      final run = play(2, List.filled(8, true));
      expect(area.afterPractice(run, grows: true).growth, 1.5);
      expect(area.afterPractice(run, grows: false).growth, 0);
      expect(area.afterPractice(run, grows: false).step, 6);
    });

    test('gives medals at 150, 400 and 600', () {
      expect(Medal.of(149.9), isNull);
      expect(Medal.of(150), Medal.bronze);
      expect(Medal.of(400), Medal.silver);
      expect(Medal.of(700), Medal.gold);
      expect(Medal.nextAfter(0), Medal.bronze);
      expect(Medal.nextAfter(400), Medal.gold);
      expect(Medal.nextAfter(600), isNull);
    });
  });

  group('badges', () {
    Set<Badge> earned({
      List<double> today = const [10, 20, 30, 40],
      List<double>? yesterday,
      int streak = 1,
      Set<Area> crowns = const {},
      double growth = 0,
    }) => Badge.afterTest(
      today: _result(today),
      yesterday: yesterday == null ? null : _result(yesterday),
      streak: streak,
      crownsWon: crowns,
      progress: [
        for (final area in Area.values)
          AreaProgress(area: area, growth: growth),
      ],
    );

    test('follow the plan', () {
      expect(earned(), {Badge.firstLight});
      expect(earned(streak: 7), contains(Badge.fullWeek));
      expect(earned(streak: 30), contains(Badge.fullMonth));
      expect(earned(today: [60, 65, 62, 63]), contains(Badge.allRounder));
      expect(
        earned(today: [59, 62, 62, 62]),
        isNot(contains(Badge.allRounder)),
      );
      expect(
        earned(today: [60, 66, 62, 63]),
        isNot(contains(Badge.allRounder)),
      );
      expect(
        earned(today: [30, 0, 0, 0], yesterday: [10, 50, 50, 50]),
        contains(Badge.comeback),
      );
      expect(
        earned(today: [29, 99, 99, 99], yesterday: [10, 50, 50, 50]),
        isNot(contains(Badge.comeback)),
      );
      expect(earned(crowns: {...Area.values}), contains(Badge.fourCrowns));
      expect(earned(growth: 100), contains(Badge.fullColour));
      expect(earned(growth: 99.9), isNot(contains(Badge.fullColour)));
    });

    test('a wrong or slower answer resets the quick run', () {
      expect(Badge.quickRunAfter(4, _outcome(usedMs: 2500)), 5);
      expect(Badge.quickRunAfter(4, _outcome(usedMs: 2501)), 0);
      expect(Badge.quickRunAfter(4, _outcome(right: false)), 0);
    });
  });
}
