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

/// Every way to give each of the [shapes] a weight from 1 to 20.
Iterable<Map<Shape, int>> _allWeights(List<Shape> shapes) sync* {
  if (shapes.isEmpty) {
    yield const {};
    return;
  }
  for (final rest in _allWeights(shapes.sublist(1))) {
    for (var weight = 1; weight <= 20; weight++) {
      yield {...rest, shapes.first: weight};
    }
  }
}

void main() {
  final steps = [for (var step = firstStep; step <= lastStep; step++) step];

  test('each area has four exercises, and two of them open later', () {
    expect({...Exercise.areasInOrder}, {...Area.values});
    for (final area in Area.values) {
      expect(
        [for (final exercise in Exercise.of(area)) exercise.opensAt],
        [0, 0, 200, 400],
      );
    }
    expect(Exercise.steps, [200, 400]);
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

  test('one kind of leaf falls most', () {
    const gaps = [3, 2, 3, 2, 2, 1, 2, 2, 1, 1, 1, 1];
    for (final step in steps) {
      final answers = <LeafKind>{};
      final first = <bool>{};
      for (final task in _tasks<LeavesTask>(Exercise.leaves, step)) {
        final counts = [for (final kind in task.kinds) task.countOf(kind)]
          ..sort();
        expect(counts.first, greaterThan(0));
        expect(
          counts.last - counts[counts.length - 2],
          gaps[step - 1],
          reason: '$task',
        );
        expect(task.countOf(task.answer), counts.last);
        expect(task.showMs, inInclusiveRange(2700, 6700));
        for (final leaf in task.leaves) {
          expect(leaf.x - leaf.swing.abs(), greaterThan(-50));
          expect(leaf.x + leaf.swing.abs(), lessThan(1050));
        }
        answers.add(task.answer);
        first.add(task.leaves.first.kind == task.answer);
      }
      expect(answers, hasLength(LeafKind.values.length));
      expect(first, hasLength(2));
    }
  });

  test('phone numbers get longer', () {
    const lengths = [4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9];
    for (final step in steps) {
      for (final task in _tasks<PhoneTask>(Exercise.phone, step)) {
        expect(task.digits, hasLength(lengths[step - 1]));
        expect(task.digits, isNot(startsWith('0')));
      }
    }
  });

  test('boxes stand on each other in colours to choose from', () {
    const counts = [3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9];
    for (final step in steps) {
      for (final task in _tasks<BoxesTask>(Exercise.boxes, step)) {
        expect(task.boxes, hasLength(counts[step - 1]));
        expect(task.rows.reduce((a, b) => a + b), counts[step - 1]);
        // No row is wider than the one it stands on.
        for (var row = 1; row < task.rows.length; row++) {
          expect(task.rows[row], lessThanOrEqualTo(task.rows[row - 1]));
        }
        expect(task.boxes.every(task.colours.contains), isTrue);
        expect({...task.boxes}.length, greaterThanOrEqualTo(2));
        for (final tint in Tint.values) {
          expect(
            task.boxes.where((box) => box == tint).length,
            lessThanOrEqualTo(3),
          );
        }
      }
    }
  });

  test('one alien has the answer', () {
    const counts = [3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5];
    for (final step in steps) {
      final places = <int>{};
      for (final task in _tasks<AliensTask>(Exercise.aliens, step)) {
        expect(task.numbers, hasLength(counts[step - 1]));
        expect({...task.numbers}, hasLength(counts[step - 1]));
        expect(task.numbers.every((number) => number > 0), isTrue);
        expect(task.answer, _workOut(task.sum), reason: '$task');
        places.add(task.place);
        // Half a sum isn't enough for a large answer.
        if (task.answer > 20) {
          expect(
            task.numbers.where((one) => one % 10 == task.answer % 10),
            hasLength(2),
          );
        }
      }
      expect(places, hasLength(counts[step - 1]));
    }
  });

  test('the numbers on a train never add up to less than 1', () {
    const counts = [3, 3, 3, 4, 4, 5, 5, 5, 6, 6, 7, 7];
    const minus = [0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 3];
    for (final step in steps) {
      for (final task in _tasks<TrainTask>(Exercise.train, step)) {
        expect(task.numbers, hasLength(counts[step - 1]));
        expect(
          task.numbers.where((number) => number < 0),
          hasLength(minus[step - 1]),
        );
        var total = 0;
        for (final number in task.numbers) {
          total += number;
          expect(total, greaterThan(0));
        }
        expect(task.answer, total);
        expect(task.answer, lessThan(1000));
      }
    }
  });

  test('every wagon passes, and the last one stops in the middle', () {
    const task = TrainTask(step: 1, numbers: [3, 5, 2], eachMs: 1000);
    const middle = TrainTask.wagonsInSight / 2;
    for (var wagon = 0; wagon < 3; wagon++) {
      // From beyond the right edge until it has passed the middle.
      expect(task.placeOf(wagon, 0), greaterThan(TrainTask.wagonsInSight));
      expect(task.placeOf(wagon, task.showMs * 1.0), lessThan(middle - 0.9));
    }
    expect(task.placeOf(3, task.showMs * 1.0), closeTo(middle, 0.001));
    expect(task.placeOf(3, task.showMs * 2.0), closeTo(middle, 0.001));
  });

  test('the scales have one answer', () {
    const counts = [1, 1, 1, 1, 2, 2, 2, 2, 3, 2, 3, 3];
    for (final step in steps) {
      for (final task in _tasks<WeightsTask>(
        Exercise.weights,
        step,
      ).take(300)) {
        expect(task.scales, hasLength(counts[step - 1]), reason: '$task');
        expect(task.answer, inInclusiveRange(1, 12));
        expect(task.scales.every((one) => one.tilt == Tilt.level), isTrue);
        final shapes = {
          for (final scales in task.scales)
            for (final pan in [scales.left, scales.right]) ...pan.shapes,
        }.toList();
        final fits = _allWeights(shapes)
            .where(
              (weights) => task.scales.every(
                (one) => one.left.weight(weights) == one.right.weight(weights),
              ),
            )
            .toList();
        expect(fits, [task.weights], reason: '$task');
        expect(task.weights.keys.last, task.asked);
        expect(task.weights.values.last, task.answer);
      }
    }
  });

  test('one picture breaks the rule, and no other one stands out', () {
    /// How often each value comes, from the rarest.
    List<int> split(Iterable<Object?> values) {
      final counts = <Object?, int>{};
      for (final value in values) {
        counts[value] = (counts[value] ?? 0) + 1;
      }
      return [...counts.values]..sort();
    }

    for (final step in steps) {
      final answers = <int>{};
      final rules = <OddRule>{};
      for (final task in _tasks<OddTask>(Exercise.odd, step)) {
        final OddTask(:pictures, :rule, :answer) = task;
        expect(pictures, hasLength(OddTask.count));
        answers.add(answer);
        rules.add(rule);
        final odd = pictures[answer];
        // What each rule looks at.
        final traits = {
          'shape': [for (final one in pictures) one.form],
          'colour': [for (final one in pictures) one.tint],
          'mirror': [for (final one in pictures) one.isMirrored],
        };
        final own = switch (rule) {
          OddRule.shape => 'shape',
          OddRule.colour => 'colour',
          OddRule.turned => 'mirror',
          _ => null,
        };
        for (final MapEntry(key: trait, value: values) in traits.entries) {
          if (trait == own) {
            expect(split(values), [1, 4], reason: '$task');
            final [a, b, ...] = [...values]..removeAt(answer);
            expect(a, b);
            expect(values[answer], isNot(a));
          } else {
            // Nobody could take another picture for the odd one.
            expect(split(values), isNot([1, 4]), reason: '$task');
          }
        }
        switch (rule) {
          case OddRule.pairs || OddRule.mirrored:
            Object pair(OddPicture one) => (one.form, one.tint, one.isMirrored);
            final pairs = [for (final one in pictures) pair(one)];
            expect(split(pairs), [1, 2, 2], reason: '$task');
            expect(pairs.where((one) => one == pair(odd)), hasLength(1));
          case OddRule.dots:
            for (final one in pictures) {
              expect(one.dots == one.form.corners, one != odd);
            }
          case _:
            expect(pictures.every((one) => one.dots == 0), isTrue);
        }
        // A picture that looks the same in a mirror can't break that rule.
        if (rule == OddRule.turned || rule == OddRule.mirrored) {
          expect(odd.form.hasSides, isTrue);
          expect({for (final one in pictures) one.turn}.length, greaterThan(3));
        }
      }
      expect(answers, hasLength(OddTask.count));
      expect(rules, hasLength(step <= 4 ? 2 : 1));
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

    /// The [progress] after all four rounds of [day], with the same points in
    /// each.
    ClassicProgress playDay(ClassicProgress progress, Day day, int score) =>
        progress
            .exercisesOn(day)
            .fold(
              progress,
              (progress, exercise) =>
                  progress.afterRound(round(exercise, score), day: day),
            );

    test('a day has one exercise from each area, and never the same twice', () {
      var progress = const ClassicProgress();
      final firsts = <String>{};
      for (var i = 0; i < 60; i++) {
        final exercises = progress.exercisesOn(day + i);
        expect([for (final one in exercises) one.area], Exercise.areasInOrder);
        expect(progress.exercisesOn(day + i), exercises);
        // Nobody plays every day.
        if (i % 7 != 3) {
          final next = playDay(progress, day + i, 100);
          expect(next.exercisesOn(day + i), exercises);
          expect({
            ...exercises,
            ...next.exercisesOn(day + (i + 1)),
          }, hasLength(8));
          progress = next;
        }
        firsts.add(
          const ClassicProgress()
              .exercisesOn(day + i)
              .map((one) => one.key)
              .join(' '),
        );
      }
      // New players don't all start with the same four.
      expect(firsts.length, greaterThan(8));
    });

    test('the brain rating grows towards the average of a day', () {
      var progress = const ClassicProgress();
      expect(progress.rating, 0);
      expect(progress.nextUnlock, 200);
      final unlocked = <int, int>{};
      for (var i = 0; i < 14; i++) {
        final before = progress.rating;
        progress = playDay(progress, day + i, 480);
        expect(progress.rating, closeTo(before + 0.15 * (480 - before), 1e-9));
        expect(progress.ratingBefore(day + i), before);
        expect(progress.ratingBefore(day + (i + 1)), progress.rating);
        final news = progress.unlockedOn(day + i);
        if (news.isNotEmpty) {
          expect({for (final one in news) one.area}, hasLength(4));
          unlocked[i + 1] = news.first.opensAt;
          // They are the exercises of the next day.
          expect({...progress.exercisesOn(day + (i + 1))}, {...news});
          expect(news.every(progress.isUnlocked), isTrue);
        }
      }
      expect(unlocked, {4: 200, 12: 400});
      expect(progress.nextUnlock, isNull);
      expect(Exercise.values.every(progress.isUnlocked), isTrue);
      expect(progress.ratings, hasLength(14));
      // A bad day doesn't take anything away.
      final rating = progress.rating;
      progress = playDay(progress, day + 20, 0);
      expect(progress.rating, rating);
      expect(progress.unlockedOn(day + 20), isEmpty);
      // An older day that is saved later still comes in its place.
      expect(
        [...playDay(progress, day + 16, 900).ratings.keys],
        [for (var i = 0; i < 14; i++) day + i, day + 16, day + 20],
      );
    });

    test('all four exercises of an area take turns once they are open', () {
      var progress = const ClassicProgress();
      for (var i = 0; i < 15; i++) {
        progress = playDay(progress, day + i, 600);
      }
      final gaps = <int>{};
      final last = <Exercise, int>{};
      for (var i = 15; i < 215; i++) {
        progress = playDay(progress, day + i, 600);
        for (final one in progress.exercisesOn(day + i)) {
          if (last[one] case final before?) gaps.add(i - before);
          last[one] = i;
        }
      }
      expect(last, hasLength(16));
      expect(gaps, everyElement(greaterThan(2)));
      expect(gaps, everyElement(lessThan(15)));
      expect(gaps.length, greaterThan(2));
    });

    test('one card a day can be swapped', () {
      const empty = ClassicProgress();
      final planned = empty.exercisesOn(day);
      final other = empty.swapsFor(planned[1], day).single;
      expect(other.area, planned[1].area);
      expect(other, isNot(planned[1]));
      final swapped = empty.swapping(other, day);
      expect(swapped.exercisesOn(day), [
        planned[0],
        other,
        planned[2],
        planned[3],
      ]);
      for (final exercise in swapped.exercisesOn(day)) {
        expect(swapped.swapsFor(exercise, day), isEmpty);
      }
      expect(swapped.swapsFor(planned.first, day + 1), hasLength(1));
      // A card that was played stays, and the others can still be swapped.
      final played = empty.afterRound(round(planned.first, 100), day: day);
      expect(played.swapsFor(planned.first, day), isEmpty);
      expect(played.swapsFor(planned[1], day), hasLength(1));
    });

    test('an exercise that was played stays in its day', () {
      const empty = ClassicProgress();
      final planned = empty.exercisesOn(day).first;
      final other = empty.swapsFor(planned, day).single;
      final progress = empty.afterRound(round(other, 100), day: day);
      expect(progress.exercisesOn(day).first, other);
      expect(progress.exercisesOn(day + 1).first, planned);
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

    test('a round starts at the step that the last ones showed', () {
      const web = Exercise.web;
      int start(ClassicProgress progress) =>
          progress.startRound(web, progress.levelOf(web)).step;
      var progress = const ClassicProgress();
      expect(start(progress), 1);
      progress = progress.afterRound(round(web, 0));
      expect(progress.skills[web], 1);
      expect(start(progress), 1);
      // Every good round moves it up, and bad ones move it down again.
      for (var i = 0; i < 4; i++) {
        progress = progress.afterRound(round(web, 450));
      }
      expect(start(progress), 4);
      for (var i = 0; i < 4; i++) {
        progress = progress.afterRound(round(web, 100));
      }
      expect(start(progress), 1);
      // Another exercise has its own.
      expect(progress.skills.keys, [web]);
      // Gold is the start of the next level, whatever came before it.
      progress = progress.afterRound(round(web, 510));
      expect(progress.skills[web], 5);
      expect(progress.startRound(web, Level.junior).step, 4);
      expect(progress.startRound(web, Level.master).step, 5);
      expect(progress.startRound(web, Level.genius).step, 9);
      // A strong player loses nothing with gold in an easy level.
      progress = progress.afterRound(round(web, 1000, Level.genius));
      expect(progress.skills[web], 12);
      expect(progress.afterRound(round(web, 520)).skills[web], 12);
    });

    test('a level that is too hard gives way until it fits again', () {
      const web = Exercise.web;
      var progress = const ClassicProgress().afterRound(round(web, 510));
      expect(progress.levelOf(web), Level.master);
      progress = progress.afterRound(round(web, 240, Level.master));
      expect(progress.levelOf(web), Level.master);
      progress = progress.afterRound(round(web, 0, Level.master));
      expect(progress.levelOf(web), Level.junior);
      expect(progress.highestOpen(web), Level.master);
      // The player can still choose it, and then it stays.
      final chosen = progress
          .choosing(web, Level.master)
          .afterRound(round(web, 0, Level.master));
      expect(chosen.levelOf(web), Level.master);
      // Going back to the level that fits frees the choice again.
      expect(chosen.choosing(web, Level.junior).chosen, isEmpty);
      // Gold in the lower level leads up again.
      progress = progress.afterRound(round(web, 510));
      expect(progress.levelOf(web), Level.master);
    });

    test('players end up at questions that fit them', () {
      /// Plays 20 rounds. The player gets every question up to step [ability]
      /// right and all others wrong.
      ClassicProgress play(Exercise exercise, int ability) {
        var progress = const ClassicProgress();
        for (var i = 0; i < 20; i++) {
          final level = progress.levelOf(exercise);
          var one = progress.startRound(exercise, level);
          for (var n = 0; n < exercise.fullRound(level); n++) {
            one = one.after(right: one.step <= ability);
          }
          progress = progress.afterRound(one.result);
        }
        return progress;
      }

      for (final exercise in Exercise.values) {
        final starts = [
          for (final ability in [1, 3, 6, 12])
            switch (play(exercise, ability)) {
              final progress =>
                progress.startRound(exercise, progress.levelOf(exercise)).step,
            },
        ];
        expect(starts, [...starts]..sort(), reason: exercise.key);
        for (final (i, ability) in [1, 3, 6, 12].indexed) {
          expect(
            starts[i],
            inInclusiveRange(ability - 3, ability + 1),
            reason: '${exercise.key} $ability: $starts',
          );
        }
      }
    });
  });
}
