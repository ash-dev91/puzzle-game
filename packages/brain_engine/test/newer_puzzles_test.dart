import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

const _perStep = 10000;

/// Every different question among many random ones.
Iterable<T> _questions<T extends Question>(Puzzle puzzle, int step) sync* {
  final seen = <String>{};
  for (var i = 0; i < _perStep; i++) {
    final question = makeQuestion(puzzle, step, 'test|${puzzle.key}|$step|$i');
    if (seen.add(question.describe())) yield question as T;
  }
}

void main() {
  test('questions rarely come back', () {
    for (final puzzle in Puzzle.values) {
      for (var step = firstStep; step <= lastStep; step++) {
        final different = {
          for (var i = 0; i < 1000; i++)
            makeQuestion(puzzle, step, 'often|$i').describe(),
        };
        // A picture of four pieces has few ways to be scrambled.
        final isSmall = puzzle == Puzzle.picture && step == 1;
        expect(
          different.length,
          greaterThan(isSmall ? 40 : 60),
          reason: '$puzzle step $step',
        );
      }
    }
  });

  group('Scrambled picture', () {
    final distances = {
      for (final (columns, rows, depth) in [(2, 3, 3), (3, 3, 6)])
        columns: _neighbourDistances(columns, rows, depth),
    };

    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step needs exactly the swaps it says', () {
        const sizes = [4, 6, 6, 9, 9, 9, 6, 9, 9, 9, 9, 9];
        const least = [2, 2, 3, 3, 4, 5, 3, 3, 4, 4, 5, 6];
        final questions = _questions<PictureQuestion>(Puzzle.picture, step);
        for (final question in questions.take(2500)) {
          final why = question.describe();
          expect(question.start, hasLength(sizes[step - 1]));
          expect({...question.start}, hasLength(sizes[step - 1]));
          expect(question.leastSwaps, least[step - 1]);
          expect(question.neighboursOnly, step >= 7);
          expect(
            question.neighboursOnly
                ? distances[question.columns]![question.start.join()]
                : _swapsToSort(question.start),
            question.leastSwaps,
            reason: why,
          );
          // One mistake can be undone, except on the hardest steps.
          expect(question.swaps - question.leastSwaps, step >= 10 ? 0 : 2);
        }
      });
    }

    test('knows which pieces can swap', () {
      const question = PictureQuestion(
        step: 8,
        limitMs: 1000,
        scene: Scene.boat,
        columns: 3,
        start: [1, 0, 2, 3, 4, 5, 6, 7, 8],
        neighboursOnly: true,
        leastSwaps: 1,
        swaps: 1,
      );
      expect(
        [
          for (var place = 0; place < 9; place++)
            if (question.canSwap(4, place)) place,
        ],
        [1, 3, 5, 7],
      );
      // The end of one row and the start of the next don't touch.
      expect(question.canSwap(2, 3), isFalse);
      final solved = PictureQuestion.swapped(question.start, 0, 1);
      expect(PictureQuestion.isSolved(question.start), isFalse);
      expect(PictureQuestion.isSolved(solved), isTrue);
    });
  });

  group('Number path', () {
    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step has exactly one path', () {
        final questions = _questions<PathQuestion>(Puzzle.path, step);
        for (final question in questions.take(2500)) {
          final why = question.describe();
          expect(_countPaths(question), 1, reason: why);
          final path = question.answer;
          expect(path.first, 0);
          expect(path.last, question.numbers.length - 1);
          expect({...path}, hasLength(path.length));
          for (var i = 1; i < path.length; i++) {
            expect(question.canStep(path[i - 1], path[i]), isTrue, reason: why);
          }
          expect(question.totalOf(path), question.target);
          expect(question.target, inInclusiveRange(1, 200));
          expect(question.numbers, isNot(contains(0)));
          expect(question.numbers.first, isPositive);
          expect(question.numbers.last, isPositive);
        }
      });
    }

    test('goes left and up only when the question allows it', () {
      PathQuestion question({required bool anyDirection}) => PathQuestion(
        step: 1,
        limitMs: 1000,
        columns: 3,
        numbers: const [1, 2, 3, 4, 5, 6, 7, 8, 9],
        anyDirection: anyDirection,
        target: 25,
        answer: const [0, 1, 4, 7, 8],
      );
      List<int> steps(PathQuestion question) => [
        for (var place = 0; place < 9; place++)
          if (question.canStep(4, place)) place,
      ];
      expect(steps(question(anyDirection: false)), [5, 7]);
      expect(steps(question(anyDirection: true)), [1, 3, 5, 7]);
      expect(question(anyDirection: true).canStep(2, 3), isFalse);
    });
  });

  group('Phone number', () {
    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step follows its rules', () {
        const lengths = [4, 5, 5, 6, 6, 7, 8, 8, 5, 9, 6, 7];
        for (final question in _questions<NumberQuestion>(
          Puzzle.number,
          step,
        )) {
          final digits = [
            for (final digit in question.digits.split('')) int.parse(digit),
          ];
          expect(digits, hasLength(lengths[step - 1]));
          expect(digits.first, isNot(0));
          for (var i = 1; i < digits.length; i++) {
            expect(digits[i], isNot(digits[i - 1]));
            if (i < 2) continue;
            final steps = (
              digits[i] - digits[i - 1],
              digits[i - 1] - digits[i - 2],
            );
            expect(steps, isNot((1, 1)));
            expect(steps, isNot((-1, -1)));
          }
          for (final digit in {...digits}) {
            expect(digits.where((one) => one == digit).length, lessThan(3));
          }
          expect(question.backwards, const [9, 11, 12].contains(step));
          expect(
            question.answer,
            question.backwards ? digits.reversed.join() : question.digits,
          );
        }
      });
    }

    test('is written in short groups', () {
      expect(
        [
          '4829',
          '48291',
          '482915',
          '4829156',
          '48291563',
          '482915637',
        ].map(NumberQuestion.grouped),
        ['4829', '482 91', '482 915', '482 9156', '4829 1563', '482 915 637'],
      );
    });
  });

  group('Spotlight', () {
    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step hides one of its options, and lights all of it', () {
        final questions = _questions<SpotlightQuestion>(Puzzle.spotlight, step);
        for (final question in questions.take(1000)) {
          expect(question.options, hasLength(9));
          expect({...question.options}, hasLength(9));
          expect(question.options, contains(question.object));
          final alike = question.options.where(
            (one) => one.group == question.object.group,
          );
          expect(alike, hasLength(step < 4 ? 1 : 6));
          expect(question.turn == 0, step < 7);

          // One full round fits into the time.
          final round = question.stops.length * question.paceMs;
          expect(round, lessThan(question.limitMs));
          var last = question.lightAt(0);
          for (var ms = 0; ms <= question.limitMs; ms += 40) {
            final (x, y) = question.lightAt(ms);
            expect(x, inInclusiveRange(5, 95));
            expect(y, inInclusiveRange(5, 95));
            // It never jumps.
            expect((x - last.$1).abs() + (y - last.$2).abs(), lessThan(20));
            last = (x, y);
          }
          for (final (i, stop) in question.stops.indexed) {
            final (x, y) = question.lightAt(i * question.paceMs);
            expect((x.round(), y.round()), stop);
          }
        }
      });
    }

    test('every group has enough objects for a hard question', () {
      for (final group in ObjectGroup.values) {
        expect(
          HiddenObject.values.where((one) => one.group == group).length,
          6,
        );
      }
    });
  });
}

/// Puts each piece in its place in turn, which takes the fewest swaps when any
/// two can swap.
int _swapsToSort(List<int> start) {
  final pieces = [...start];
  var swaps = 0;
  for (var place = 0; place < pieces.length; place++) {
    if (pieces[place] == place) continue;
    final from = pieces.indexOf(place);
    pieces[from] = pieces[place];
    pieces[place] = place;
    swaps++;
  }
  return swaps;
}

/// How many neighbour swaps the finished picture is away from every order of
/// pieces, up to [depth].
Map<String, int> _neighbourDistances(int columns, int rows, int depth) {
  final count = columns * rows;
  final finished = [for (var i = 0; i < count; i++) i].join();
  final distances = {finished: 0};
  var edge = [finished];
  for (var distance = 1; distance <= depth; distance++) {
    final next = <String>[];
    for (final pieces in edge) {
      for (var a = 0; a < count; a++) {
        for (final b in [if (a % columns < columns - 1) a + 1, a + columns]) {
          if (b >= count) continue;
          final letters = pieces.split('');
          final moved =
              ([...letters]
                    ..[a] = letters[b]
                    ..[b] = letters[a])
                  .join();
          if (distances.containsKey(moved)) continue;
          distances[moved] = distance;
          next.add(moved);
        }
      }
    }
    edge = next;
  }
  return distances;
}

/// Counts the paths that add up to the target, from the numbers alone.
int _countPaths(PathQuestion question) {
  final columns = question.columns;
  final rows = question.numbers.length ~/ columns;
  int from(int row, int column, int total, int used) {
    if (row < 0 || row >= rows || column < 0 || column >= columns) return 0;
    final place = row * columns + column;
    if (used & 1 << place != 0) return 0;
    final sum = total + question.numbers[place];
    if (place == question.numbers.length - 1) {
      return sum == question.target ? 1 : 0;
    }
    final now = used | 1 << place;
    return from(row, column + 1, sum, now) +
        from(row + 1, column, sum, now) +
        (question.anyDirection
            ? from(row, column - 1, sum, now) + from(row - 1, column, sum, now)
            : 0);
  }

  return from(0, 0, 0, 0);
}
