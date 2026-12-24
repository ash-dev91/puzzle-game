import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

const Tint r = Tint.red;
const Tint b = Tint.blue;
const Tint g = Tint.green;

/// Different questions of [puzzle] at [step].
Iterable<T> _questions<T extends Question>(Puzzle puzzle, int step) sync* {
  final seen = <String>{};
  for (var i = 0; i < 400; i++) {
    final question = makeQuestion(puzzle, step, 'test|${puzzle.key}|$step|$i');
    if (seen.add(question.describe())) yield question as T;
  }
}

void main() {
  test('tests and trials keep their two puzzles in each area', () {
    for (final area in Area.values) {
      expect(Puzzle.testedIn(area), hasLength(2));
    }
    expect(Puzzle.testedIn(Area.logic), [Puzzle.scales, Puzzle.picture]);
    expect(Puzzle.testedIn(Area.visual), [Puzzle.sky, Puzzle.spotlight]);
    for (var number = 0; number < 100; number++) {
      for (final area in Area.values) {
        expect(TestSeed.random(number).puzzleFor(area).isOnlyPractice, isFalse);
      }
    }
  });

  group('Colour flood', () {
    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step needs exactly the moves it says', () {
        const sides = [3, 4, 4, 4, 5, 5, 5, 6, 6, 6, 6, 6];
        const least = [3, 4, 4, 5, 6, 6, 7, 7, 8, 8, 9, 9];
        const spare = [2, 2, 1, 2, 2, 1, 1, 1, 1, 1, 1, 0];
        final questions = _questions<FloodQuestion>(Puzzle.flood, step);
        for (final (i, question) in questions.indexed) {
          final why = question.describe();
          expect(question.start, hasLength(question.side * question.side));
          expect(question.side, sides[step - 1]);
          expect(question.answer, hasLength(least[step - 1]));
          expect(question.moves, least[step - 1] + spare[step - 1]);
          expect(question.tints, containsAll({...question.start}));
          var tiles = question.start;
          for (final tint in question.answer) {
            expect(FloodQuestion.isSolved(tiles), isFalse, reason: why);
            tiles = FloodQuestion.filled(tiles, question.side, tint);
          }
          expect(FloodQuestion.isSolved(tiles), isTrue, reason: why);
          // A slow search that knows nothing about patches.
          if (i < 8) {
            expect(_leastFills(question), least[step - 1], reason: why);
          }
        }
      });
    }

    test('fills only what touches the corner by a side', () {
      const tiles = [r, b, r, b, r, g, b, g, r];
      expect(FloodQuestion.patch(tiles, 3), {0});
      final blue = FloodQuestion.filled(tiles, 3, b);
      expect(blue, [b, b, r, b, r, g, b, g, r]);
      expect(FloodQuestion.patch(blue, 3), {0, 1, 3, 6});
    });
  });

  group('Candy jars', () {
    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step can be sorted', () {
        const fewest = [3, 4, 5, 6, 7, 7, 9, 9, 12, 14, 15, 17];
        const most = [4, 7, 7, 8, 10, 10, 11, 13, 13, 16, 16, 19];
        final questions = _questions<CandyQuestion>(Puzzle.candy, step);
        for (final (i, question) in questions.indexed) {
          final why = question.describe();
          final candies = [for (final jar in question.start) ...jar];
          for (final tint in {...candies}) {
            expect(
              candies.where((one) => one == tint),
              hasLength(question.height),
            );
          }
          expect(
            question.answer.length,
            inInclusiveRange(fewest[step - 1], most[step - 1]),
          );
          var jars = question.start;
          for (final (from, to) in question.answer) {
            expect(question.isSolved(jars), isFalse, reason: why);
            expect(question.moveCount(jars, from, to), isPositive);
            jars = question.moved(jars, from, to);
          }
          expect(question.isSolved(jars), isTrue, reason: why);
          // A search without the shortcuts of the game is only quick enough
          // for the smaller boards.
          if (step <= 6 && i < 20) {
            expect(_leastPours(question), question.answer.length, reason: why);
          }
        }
      });
    }

    test('moves a whole block, as far as it fits', () {
      const question = CandyQuestion(
        step: 1,
        limitMs: 1000,
        height: 3,
        start: [],
        answer: [],
      );
      const jars = [
        [b, r, r],
        [b, r],
        [b],
        <Tint>[],
      ];
      expect(question.moveCount(jars, 0, 1), 1);
      expect(question.moveCount(jars, 0, 2), 0);
      expect(question.moveCount(jars, 0, 3), 2);
      expect(question.moveCount(jars, 1, 0), 0);
      expect(question.moveCount(jars, 3, 0), 0);
      expect(question.moveCount(jars, 2, 2), 0);
      expect(question.moved(jars, 0, 1), [
        [b, r],
        [b, r, r],
        [b],
        <Tint>[],
      ]);
      expect(question.isSolved(jars), isFalse);
      // One colour, but not all of it.
      expect(
        question.isSolved(const [
          [b, b],
          [b],
        ]),
        isFalse,
      );
    });
  });

  group('Untangle the stars', () {
    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step starts tangled and has an answer', () {
        const stars = [4, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 11];
        const lines = [4, 6, 7, 8, 9, 10, 11, 12, 13, 15, 16, 18];
        final questions = _questions<UntangleQuestion>(Puzzle.untangle, step);
        for (final question in questions) {
          final why = question.describe();
          expect(question.start, hasLength(stars[step - 1]));
          expect({...question.start}, hasLength(stars[step - 1]));
          expect(question.answer, hasLength(stars[step - 1]));
          expect({...question.lines}, hasLength(lines[step - 1]));
          for (var star = 0; star < question.start.length; star++) {
            expect(
              question.lines.where((one) => one.$1 == star || one.$2 == star),
              hasLength(greaterThan(1)),
              reason: why,
            );
          }
          expect(_crossings(question, question.start), isNotEmpty);
          expect(
            UntangleQuestion.crossed(question.start, question.lines),
            _crossings(question, question.start),
            reason: why,
          );
          expect(_crossings(question, question.answer), isEmpty, reason: why);
          expect(question.isSolved(question.answer), isTrue, reason: why);
          for (final (x, y) in [...question.start, ...question.answer]) {
            expect(x, inInclusiveRange(0, UntangleQuestion.side));
            expect(y, inInclusiveRange(0, UntangleQuestion.side));
          }
        }
      });
    }

    test('even the easiest ones all look different', () {
      final questions = _questions<UntangleQuestion>(Puzzle.untangle, 1);
      final pictures = {
        for (final question in questions)
          ([for (final (x, y) in question.start) '$x,$y']..sort()).join(' '),
      };
      expect(pictures, hasLength(400));
    });

    test('lines that touch or lie on each other also count', () {
      Set<int> crossed(List<Spot> spots, List<(int, int)> lines) =>
          UntangleQuestion.crossed(spots, lines);
      const apart = [(0, 1), (2, 3)];
      // An end on the other line, on one line together, and side by side.
      expect(crossed([(0, 0), (10, 0), (5, 0), (5, 9)], apart), {0, 1});
      expect(crossed([(0, 0), (10, 0), (5, 0), (15, 0)], apart), {0, 1});
      expect(crossed([(0, 0), (10, 0), (11, 0), (15, 0)], apart), isEmpty);
      expect(crossed([(0, 0), (10, 0), (0, 1), (10, 1)], apart), isEmpty);
      // Two lines from one star.
      const joined = [(0, 1), (0, 2)];
      expect(crossed([(0, 0), (10, 0), (5, 0)], joined), {0, 1});
      expect(crossed([(0, 0), (10, 0), (-5, 0)], joined), isEmpty);
      expect(crossed([(0, 0), (10, 0), (10, 5)], joined), isEmpty);
    });
  });

  group('Light the lamps', () {
    for (var step = firstStep; step <= lastStep; step++) {
      test('step $step can be lit by turning', () {
        const counts = [9, 9, 12, 12, 16, 16, 20, 20, 25, 25, 30, 30];
        const turned = [3, 5, 6, 9, 10, 14, 15, 19, 20, 25, 27, 30];
        final questions = _questions<LampsQuestion>(Puzzle.lamps, step);
        for (final question in questions) {
          final why = question.describe();
          expect(question.answer, hasLength(counts[step - 1]));
          expect(question.isSolved(question.answer), isTrue, reason: why);
          expect(question.isSolved(question.start), isFalse, reason: why);
          _expectOneTree(question);
          var wrong = 0;
          for (var i = 0; i < question.start.length; i++) {
            final (from, to) = (question.start[i], question.answer[i]);
            if (from != to) wrong++;
            expect([
              for (var turns = 0; turns < 4; turns++)
                LampsQuestion.turned(from, turns),
            ], contains(to));
            expect(to, isNot(15), reason: 'turning a cross does nothing');
          }
          expect(wrong, turned[step - 1]);
        }
      });
    }

    test('turns to the right', () {
      expect(LampsQuestion.turned(1, 1), 2);
      expect(LampsQuestion.turned(8, 1), 1);
      expect(LampsQuestion.turned(11, 2), 14);
      expect(LampsQuestion.turned(5, 4), 5);
    });

    test('is solved once every lamp is lit, even with a spare wire', () {
      const question = LampsQuestion(
        step: 1,
        limitMs: 1000,
        columns: 3,
        battery: 1,
        // A lamp, the battery and a lamp, above three wires.
        start: [4, 10, 8, 5, 5, 5],
        answer: [2, 10, 8, 5, 5, 5],
      );
      expect(question.isSolved(question.start), isFalse);
      expect(question.isSolved(question.answer), isTrue);
    });

    test('power needs both ends of a wire, and stops at the edge', () {
      // Right of the battery is a piece that doesn't reach back.
      expect(LampsQuestion.lit([2, 2, 8], 3, 0), {0});
      expect(LampsQuestion.lit([2, 10, 8], 3, 0), {0, 1, 2});
      // The end of one row doesn't touch the start of the next.
      expect(LampsQuestion.lit([0, 2, 8, 0], 2, 1), {1});
    });
  });
}

/// Tries every colour on the tiles themselves, one move at a time.
int _leastFills(FloodQuestion question) {
  var edge = [question.start];
  final seen = <String>{};
  for (var moves = 0; ; moves++) {
    final next = <List<Tint>>[];
    for (final tiles in edge) {
      if (FloodQuestion.isSolved(tiles)) return moves;
      for (final tint in question.tints) {
        final filled = FloodQuestion.filled(tiles, question.side, tint);
        if (seen.add(filled.map((one) => one.index).join())) next.add(filled);
      }
    }
    edge = next;
  }
}

/// Tries every move, one at a time.
int _leastPours(CandyQuestion question) {
  var edge = [question.start];
  final seen = <String>{};
  for (var moves = 0; ; moves++) {
    final next = <List<List<Tint>>>[];
    for (final jars in edge) {
      if (question.isSolved(jars)) return moves;
      for (var from = 0; from < jars.length; from++) {
        for (var to = 0; to < jars.length; to++) {
          if (question.moveCount(jars, from, to) == 0) continue;
          final moved = question.moved(jars, from, to);
          if (seen.add('$moved')) next.add(moved);
        }
      }
    }
    edge = next;
  }
}

/// Works out where lines without a shared star meet, with decimals.
Set<int> _crossings(UntangleQuestion question, List<Spot> spots) {
  final found = <int>{};
  for (final (i, (a, b)) in question.lines.indexed) {
    for (final (j, (c, d)) in question.lines.indexed) {
      if (j <= i || {a, b, c, d}.length < 4) continue;
      final (ax, ay) = spots[a];
      final (cx, cy) = spots[c];
      final (rx, ry) = (spots[b].$1 - ax, spots[b].$2 - ay);
      final (sx, sy) = (spots[d].$1 - cx, spots[d].$2 - cy);
      final cross = rx * sy - ry * sx;
      if (cross == 0) continue;
      final t = ((cx - ax) * sy - (cy - ay) * sx) / cross;
      final u = ((cx - ax) * ry - (cy - ay) * rx) / cross;
      if (t >= 0 && t <= 1 && u >= 0 && u <= 1) found.addAll([i, j]);
    }
  }
  return found;
}

/// Checks that the answer joins all pieces without a loop or a loose end.
void _expectOneTree(LampsQuestion question) {
  final LampsQuestion(:answer, :columns, :rows) = question;
  final group = [for (var i = 0; i < answer.length; i++) i];
  var wires = 0;
  void join(int a, int b) {
    wires++;
    final (from, to) = (group[a], group[b]);
    for (var i = 0; i < group.length; i++) {
      if (group[i] == from) group[i] = to;
    }
  }

  for (var i = 0; i < answer.length; i++) {
    final (row, column) = (i ~/ columns, i % columns);
    final (right, down) = (answer[i] & 2 != 0, answer[i] & 4 != 0);
    if (row == 0) expect(answer[i] & 1, 0);
    if (column == 0) expect(answer[i] & 8, 0);
    if (column == columns - 1) {
      expect(right, isFalse);
    } else {
      expect(answer[i + 1] & 8 != 0, right);
      if (right) join(i, i + 1);
    }
    if (row == rows - 1) {
      expect(down, isFalse);
    } else {
      expect(answer[i + columns] & 1 != 0, down);
      if (down) join(i, i + columns);
    }
  }
  expect(wires, answer.length - 1);
  expect({...group}, hasLength(1));
}
