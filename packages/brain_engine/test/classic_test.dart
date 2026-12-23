import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

const _perStep = 3000;

/// Many random questions of one kind.
Iterable<T> _tasks<T extends ClassicTask>(Exercise exercise, int step) sync* {
  for (var i = 0; i < _perStep; i++) {
    final random = SeededRandom.fromKey('test|${exercise.key}|$step|$i');
    yield ClassicTask.generate(exercise, step, random) as T;
  }
}

/// Works out a sum by the usual rules, one sign after another.
int _workOut(String sum) {
  final parts = sum.split(' ');
  var value = int.parse(parts.first);
  for (var i = 1; i < parts.length; i += 2) {
    final next = int.parse(parts[i + 1]);
    switch (parts[i]) {
      case '+':
        value += next;
      case '−':
        value -= next;
      case '×':
        value *= next;
      case '÷':
        expect(value % next, 0, reason: sum);
        value ~/= next;
      default:
        fail('Unknown sign in $sum');
    }
  }
  return value;
}

void main() {
  final steps = [for (var step = firstStep; step <= lastStep; step++) step];

  test('each area has two exercises', () {
    expect({...Exercise.areasInOrder}, {...Area.values});
    for (final area in Area.values) {
      expect(Exercise.of(area), hasLength(2));
    }
    for (final exercise in Exercise.values) {
      expect(Exercise.fromKey(exercise.key), exercise);
    }
    expect(Exercise.fromKey('chess'), isNull);
  });

  test('questions rarely come back', () {
    for (final exercise in Exercise.values) {
      for (final step in steps) {
        final different = {
          for (final task in _tasks(exercise, step).take(200)) task.describe(),
        };
        expect(
          different.length,
          greaterThan(25),
          reason: '$exercise step $step',
        );
      }
    }
  });

  test('one ball goes clearly higher than the others', () {
    var lastGap = 1000;
    for (final step in steps) {
      final answers = <int>{};
      late int gap;
      for (final task in _tasks<BallsTask>(Exercise.balls, step)) {
        expect(task.balls, hasLength(BallsTask.count));
        final heights = [for (final ball in task.balls) ball.height]..sort();
        expect(heights.first, greaterThanOrEqualTo(380));
        expect(heights.last, lessThanOrEqualTo(1000));
        expect(task.balls[task.answer].height, heights.last);
        gap = heights.last - heights[BallsTask.count - 2];
        answers.add(task.answer);
      }
      // The pace changes at step 9, so the gap may grow there once.
      if (step != 9) expect(gap, lessThan(lastGap));
      expect(gap, greaterThanOrEqualTo(55));
      expect(answers, hasLength(BallsTask.count));
      lastGap = gap;
    }
  });

  test('a ball reaches its height once in every bounce', () {
    const ball = Ball(height: 640, flightMs: 900, startMs: 300);
    final heights = [
      for (var ms = 0.0; ms < 900 + Ball.restMs; ms++) ball.heightAt(ms),
    ];
    expect(heights.reduce((a, b) => a > b ? a : b), closeTo(0.64, 0.0001));
    expect(heights.every((one) => one >= 0), isTrue);
    expect(ball.heightAt(600), 0);
    expect(ball.flightAt(600 + Ball.restMs / 2), isNull);
    expect(ball.restAt(600 + Ball.restMs / 2), 0.5);
    expect(ball.flightAt(600.0 + Ball.restMs), 0);
  });

  test('windows light up one after another', () {
    const sides = [3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5];
    const counts = [3, 3, 4, 4, 5, 5, 6, 7, 7, 7, 8, 9];
    for (final step in steps) {
      for (final task in _tasks<WindowsTask>(Exercise.windows, step)) {
        expect(task.side, sides[step - 1]);
        expect({...task.lit}, hasLength(counts[step - 1]));
        expect(
          task.lit.every((one) => one >= 0 && one < task.side * task.side),
          isTrue,
        );
        expect(
          task.showMs,
          greaterThan(WindowsTask.lampAt(task.lit.length - 1)),
        );
      }
    }
  });

  test('every sum has the answer it says', () {
    const most = [10, 9, 18, 9, 45, 81, 9, 108, 73, 78, 130, 91];
    for (final step in steps) {
      for (final task in _tasks<SumTask>(Exercise.sums, step)) {
        expect(task.answer, _workOut(task.sum), reason: task.sum);
        expect(task.answer, inInclusiveRange(1, most[step - 1]));
      }
    }
  });

  test('a spider crosses every side thread it meets', () {
    const task = WebTask(
      step: 1,
      threads: 4,
      crossings: [0, 2, 1, 0],
      start: 0,
    );
    expect(task.route, [0, 1, 1, 2, 2]);
    expect(task.crossed, 2);
    expect(task.answer, 2);
  });

  test('webs get larger, and no side thread is wasted', () {
    var lastCount = 0;
    for (final step in steps) {
      final answers = <int>{};
      late int count;
      for (final task in _tasks<WebTask>(Exercise.web, step)) {
        count = task.crossings.length;
        expect({...task.crossings}, hasLength(task.threads - 1));
        for (var i = 1; i < count; i++) {
          expect(task.crossings[i], isNot(task.crossings[i - 1]));
        }
        expect(task.crossed, greaterThanOrEqualTo(2));
        // No two spiders come out at the same place.
        expect({
          for (var start = 0; start < task.threads; start++)
            WebTask(
              step: step,
              threads: task.threads,
              crossings: task.crossings,
              start: start,
            ).answer,
        }, hasLength(task.threads));
        answers.add(task.answer);
      }
      expect(count, greaterThanOrEqualTo(lastCount));
      expect(answers.length, greaterThan(3));
      lastCount = count;
    }
  });

  test('stars never overlap, and one of the keys is right', () {
    for (final step in steps) {
      final keys = <String>{};
      for (final task in _tasks<StarsTask>(Exercise.stars, step)) {
        keys.add(task.choices.join(' '));
        expect(task.choices, contains(task.answer));
        expect(task.planets.length, step < 9 ? 0 : greaterThan(1));
        final all = [...task.stars, ...task.planets];
        for (final (i, a) in all.indexed) {
          expect(a.x, inInclusiveRange(40, 960));
          expect(a.y, inInclusiveRange(40, 960));
          for (final b in all.skip(i + 1)) {
            expect(
              (a.x - b.x).abs() > 100 || (a.y - b.y).abs() > 80,
              isTrue,
              reason: '$a and $b',
            );
          }
        }
      }
      expect(keys, hasLength(1));
    }
  });

  test('shapes show one after another', () {
    const lengths = [3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8];
    for (final step in steps) {
      for (final task in _tasks<ShapesTask>(Exercise.shapes, step)) {
        expect(task.sequence, hasLength(lengths[step - 1]));
        for (var i = 1; i < task.sequence.length; i++) {
          expect(task.sequence[i], isNot(task.sequence[i - 1]));
        }
      }
    }
    const task = ShapesTask(
      step: 1,
      sequence: [Shape.star, Shape.moon],
      eachMs: 500,
    );
    expect(task.shownAt(ShapesTask.leadInMs - 1), isNull);
    expect(task.shownAt(ShapesTask.leadInMs + 499), 0);
    expect(task.shownAt(ShapesTask.leadInMs + 500), 1);
    expect(task.shownAt(task.showMs + 1), isNull);
  });

  test('clocks say their times', () {
    expect(ClocksTask.timeOf(60), '1:00');
    expect(ClocksTask.timeOf(12 * 60 + 59), '12:59');
    expect(ClocksTask.timeOf(13 * 60 + 5), '1:05');
    const units = [30, 30, 15, 15, 5, 5, 5, 5, 1, 1, 1, 1];
    for (final step in steps) {
      for (final task in _tasks<ClocksTask>(Exercise.clocks, step)) {
        expect(task.answer, inInclusiveRange(10, 180));
        expect(task.answer % units[step - 1], 0);
        expect(task.start % units[step - 1], 0);
        expect(task.start, inInclusiveRange(60, 779));
        // Only the last steps run past 12:59.
        expect(task.end > 779, step > 10, reason: '$task');
      }
    }
  });

  group('Sliding tiles', () {
    test('slide in line with the hole', () {
      expect(SliderTask.canSlide(SliderTask.solved, 0), isFalse);
      expect(SliderTask.canSlide(SliderTask.solved, 8), isFalse);
      expect(SliderTask.after(SliderTask.solved, 5), [
        0, 1, 2, 3, 4, 8, 6, 7, 5, //
      ]);
      // Two tiles move at once.
      final row = SliderTask.after(SliderTask.solved, 6);
      expect(row, [0, 1, 2, 3, 4, 5, 8, 6, 7]);
      expect(SliderTask.after(row, 0), [8, 1, 2, 0, 4, 5, 3, 6, 7]);
    });

    test('can always be finished in the moves of their step', () {
      for (final step in steps) {
        for (final task in _tasks<SliderTask>(Exercise.slider, step).take(60)) {
          final taps = SliderTask.solve(task.tiles);
          expect(taps, hasLength(step + 2));
          final end = taps.fold(task.tiles, SliderTask.after);
          expect(SliderTask.isSolved(end), isTrue);
        }
      }
    });
  });

  group('A round', () {
    ClassicRound play(
      Exercise exercise,
      List<bool> answers, [
      Level level = Level.junior,
    ]) => answers.fold(
      ClassicRound.start(exercise, level),
      (round, right) => round.after(right: right),
    );

    test('gets harder with right answers and easier with wrong ones', () {
      final round = play(Exercise.sums, [true, true, true, false, true]);
      expect(round.step, 3);
      expect(round.rightCount, 4);
      expect(round.wrongCount, 1);
      expect(round.rightInARow, 1);
      expect(play(Exercise.sums, [false, false]).step, firstStep);
    });

    test('stays within the steps of its level', () {
      for (final level in Level.values) {
        final first = 1 + 4 * level.index;
        expect(play(Exercise.sums, [], level).step, first);
        expect(play(Exercise.sums, [false], level).step, first);
        expect(
          play(Exercise.sums, List.filled(30, true), level).step,
          first + 3,
        );
      }
    });

    test('gives more points for harder questions', () {
      // Steps 1, 2 and 3 are worth 1, 1.1 and 1.2 of 22 questions.
      expect(play(Exercise.sums, [true, true, true]).score, 90);
      expect(play(Exercise.sums, [false, false]).score, 0);
      for (final (level, most) in [
        (Level.junior, 600),
        (Level.master, 800),
        (Level.genius, 1000),
      ]) {
        expect(play(Exercise.sums, List.filled(99, true), level).score, most);
      }
    });

    test('wins medals by the most points of its level', () {
      expect(Level.junior.medalFor(299), isNull);
      expect(Level.junior.medalFor(300), Medal.bronze);
      expect(Level.junior.medalFor(420), Medal.silver);
      expect(Level.junior.medalFor(510), Medal.gold);
      expect(Level.master.pointsFor(Medal.gold), 680);
      expect(Level.genius.pointsFor(Medal.gold), 850);
      expect(Level.junior.medalAfter(300), Medal.silver);
      expect(Level.junior.medalAfter(510), isNull);
    });
  });

  test('the brain knows its strongest and weakest areas', () {
    RoundResult round(Exercise exercise, int right) => List.filled(right, true)
        .fold(
          ClassicRound.start(exercise),
          (round, right) => round.after(right: right),
        )
        .result;
    final brain = ClassicBrain([
      round(Exercise.balls, 5),
      round(Exercise.windows, 9),
      round(Exercise.sums, 2),
      round(Exercise.web, 0),
    ]);
    expect(brain.fromWeakest, [
      Area.logic,
      Area.calculation,
      Area.visual,
      Area.memory,
    ]);
    expect(brain.strongest, Area.memory);
    expect(brain.total, brain.scores.values.reduce((a, b) => a + b));
    expect(
      ClassicBrain([
        for (final one in Exercise.values) ClassicRound.start(one).result,
      ]).strongest,
      isNull,
    );
  });

  group('Progress', () {
    final day = Day(2027, 1, 5);
    RoundResult round(Exercise exercise, int score, [Level? level]) =>
        RoundResult(
          exercise: exercise,
          level: level ?? Level.junior,
          score: score,
          rightCount: 5,
          wrongCount: 1,
        );

    test('a day has one exercise from each area', () {
      const progress = ClassicProgress();
      final pairs = <String>{};
      for (var i = 0; i < 60; i++) {
        final exercises = progress.exercisesOn(day + i);
        expect([for (final one in exercises) one.area], Exercise.areasInOrder);
        expect(progress.exercisesOn(day + i), exercises);
        pairs.add(exercises.map((one) => one.key).join(' '));
      }
      // Both exercises of an area come within two days.
      final first = Day(2027, 1, 1);
      for (var i = (first - Day(2026, 1, 1)) % 2; i < 60; i += 2) {
        expect({
          ...progress.exercisesOn(first + i),
          ...progress.exercisesOn(first + (i + 1)),
        }, hasLength(8));
      }
      expect(pairs.length, greaterThan(8));
    });

    test('an exercise that was played stays in its day', () {
      const empty = ClassicProgress();
      final planned = empty.exercisesOn(day).first;
      final other = Exercise.of(planned.area)
          .firstWhere((one) => one != planned);
      final progress = empty.afterRound(round(other, 100), day: day);
      expect(progress.exercisesOn(day).first, other);
      expect(
        progress.exercisesOn(day + 2).first,
        empty.exercisesOn(day + 2).first,
      );
    });

    test('a day is finished after four rounds', () {
      var progress = const ClassicProgress();
      for (final exercise in progress.exercisesOn(day)) {
        expect(progress.isFinished(day), isFalse);
        progress = progress.afterRound(round(exercise, 100), day: day);
      }
      expect(progress.isFinished(day), isTrue);
      expect(progress.finishedDays, {day});
      // A round by itself doesn't count for a day.
      expect(
        progress.afterRound(round(Exercise.web, 100)).roundsOn(day),
        hasLength(4),
      );
    });

    test('gold opens the next level and moves the player there', () {
      const web = Exercise.web;
      var progress = const ClassicProgress().choosing(web, Level.junior);
      expect(progress.isOpen(web, Level.master), isFalse);
      progress = progress.afterRound(round(web, 509));
      expect(progress.levelOf(web), Level.junior);
      final gold = round(web, 510);
      expect(progress.openedBy(gold), Level.master);
      progress = progress.afterRound(gold);
      expect(progress.isOpen(web, Level.master), isTrue);
      expect(progress.isOpen(web, Level.genius), isFalse);
      expect(progress.levelOf(web), Level.master);
      expect(progress.levelOf(Exercise.sums), Level.junior);
      // The player may go back, and gold doesn't move them a second time.
      progress = progress.choosing(web, Level.junior);
      expect(progress.openedBy(gold), isNull);
      progress = progress.afterRound(round(web, 100));
      expect(progress.levelOf(web), Level.junior);
      expect(progress.bestOf(web, Level.junior), 510);
      expect(progress.medalOf(web, Level.junior), Medal.gold);
      expect(progress.medalOf(web, Level.master), isNull);
    });
  });
}
