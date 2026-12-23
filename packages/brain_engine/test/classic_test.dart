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

  test('each area has one exercise', () {
    expect({for (final one in Exercise.values) one.area}, {...Area.values});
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

  group('A round', () {
    ClassicRound play(Exercise exercise, List<bool> answers) => answers.fold(
      ClassicRound.start(exercise),
      (round, right) => round.after(right: right),
    );

    test('gets harder with right answers and easier with wrong ones', () {
      final round = play(Exercise.sums, [true, true, true, false, true]);
      expect(round.step, 3);
      expect(round.rightCount, 4);
      expect(round.wrongCount, 1);
      expect(round.rightInARow, 1);
      expect(play(Exercise.sums, [false, false]).step, firstStep);
      expect(play(Exercise.sums, List.filled(30, true)).step, lastStep);
    });

    test('gives more points for harder questions', () {
      // Steps 1, 2 and 3 are worth 1, 1.1 and 1.2 of 20 questions.
      expect(play(Exercise.sums, [true, true, true]).score, 165);
      expect(play(Exercise.sums, [false, false]).score, 0);
      expect(play(Exercise.sums, List.filled(99, true)).score, 1000);
    });
  });

  test('the brain knows its strongest and weakest areas', () {
    ClassicRound round(Exercise exercise, int right) =>
        List.filled(right, true).fold(
          ClassicRound.start(exercise),
          (round, right) => round.after(right: right),
        );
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
      ClassicBrain([for (final one in Exercise.values) ClassicRound.start(one)])
          .strongest,
      isNull,
    );
  });
}
