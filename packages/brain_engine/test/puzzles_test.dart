import 'package:brain_engine/brain_engine.dart';
import 'package:test/test.dart';

import 'support/solvers.dart';

const _perStep = 10000;

Iterable<T> _questions<T extends Question>(Puzzle puzzle, int step) sync* {
  for (var i = 0; i < _perStep; i++) {
    yield makeQuestion(puzzle, step, 'test|${puzzle.key}|$step|$i') as T;
  }
}

void main() {
  for (var step = firstStep; step <= lastStep; step++) {
    group('step $step', () {
      test('Calculation has exactly one answer', () {
        final seen = <String>{};
        for (final question in _questions<CalculationQuestion>(
          Puzzle.missing,
          step,
        )) {
          if (!seen.add(question.describe())) continue;
          final fits = [
            for (var value = 0; value <= 999; value++)
              if (sumHolds(question.tokens, value)) value,
          ];
          expect(fits, [question.answer], reason: question.describe());
        }
        expect(seen.length, greaterThan(40));
      });

      test('Logic has exactly one answer', () {
        final seen = <String>{};
        for (final question in _questions<LogicQuestion>(Puzzle.scales, step)) {
          if (!seen.add(question.describe())) continue;
          switch (question) {
            case OrderQuestion():
              final heaviestFirst = possibleOrders(question).single;
              expect(
                question.answer,
                question.lightestFirst ? heaviestFirst.reversed : heaviestFirst,
                reason: question.describe(),
              );
              expect(question.choices, unorderedEquals(question.answer));
            case WeighQuestion():
              expect(possibleWeights(question), {
                question.answer,
              }, reason: question.describe());
              expect(question.answer, inInclusiveRange(1, 12));
          }
        }
        expect(seen.length, greaterThan(200));
      }, timeout: const Timeout(Duration(minutes: 2)));

      test('Memory follows its rules', () {
        const lengths = [3, 4, 4, 5, 5, 6, 7, 7, 5, 8, 6, 7];
        for (final question in _questions<MemoryQuestion>(
          Puzzle.shapes,
          step,
        )) {
          final shapes = question.sequence;
          expect(shapes, hasLength(lengths[step - 1]));
          for (var i = 1; i < shapes.length; i++) {
            expect(shapes[i], isNot(shapes[i - 1]));
          }
          final most = Shape.values
              .map((shape) => shapes.where((used) => used == shape).length)
              .reduce((a, b) => a > b ? a : b);
          expect(most, step == 8 ? 3 : lessThanOrEqualTo(2));
          expect(question.backwards, const [9, 11, 12].contains(step));
          expect(
            question.answer,
            question.backwards ? shapes.reversed : shapes,
          );
        }
      });

      test('Visual shows the right number and nothing overlaps', () {
        const fewest = [3, 4, 4, 5, 4, 5, 5, 6, 6, 7, 5, 2];
        const most = [4, 6, 7, 8, 7, 8, 9, 10, 10, 11, 9, 6];
        const others = [1, 2, 4, 5, 6, 8, 9, 10, 8, 10, 12, null];
        for (final question in _questions<VisualQuestion>(Puzzle.sky, step)) {
          final why = question.describe();
          expect(
            question.answer,
            inInclusiveRange(fewest[step - 1], most[step - 1]),
            reason: why,
          );
          final extra = others[step - 1];
          if (extra != null) {
            expect(question.flyers.length - question.answer, extra);
          }
          for (final kind in question.kinds) {
            expect(question.flyers.any((one) => one.kind == kind), isTrue);
          }
          if (question.onlyLeft) {
            expect(question.kinds, isNot(contains(FlyerKind.balloon)));
          }
          expect(
            question.showMs,
            lessThanOrEqualTo(question.crossMs + VisualQuestion.launchWindowMs),
          );
          _expectClearLanes(question, why);
        }
      });
    });
  }

  test('Memory lights each shape in turn and is dark in between', () {
    const question = MemoryQuestion(
      step: 1,
      limitMs: 5400,
      sequence: [Shape.star, Shape.moon],
      backwards: false,
      flashMs: 700,
    );
    expect(question.litAt(0), isNull);
    expect(question.litAt(600), 0);
    expect(question.litAt(1299), 0);
    expect(question.litAt(1300), isNull);
    expect(question.litAt(1450), 1);
    expect(question.litAt(question.showMs), isNull);
  });

  test('uses the time limits from the plan', () {
    List<double> limits(Puzzle puzzle) => [
      for (var step = firstStep; step <= lastStep; step++)
        makeQuestion(puzzle, step, 'limits').limitMs / 1000,
    ];
    expect(limits(Puzzle.scales), [
      12,
      12,
      15,
      18,
      15,
      18,
      22,
      22,
      28,
      30,
      36,
      40,
    ]);
    expect(limits(Puzzle.missing), [
      10,
      10,
      11,
      12,
      10,
      12,
      14,
      15,
      18,
      20,
      22,
      25,
    ]);
    expect(limits(Puzzle.shapes), [
      6.6,
      7.8,
      7.8,
      9,
      9,
      10.2,
      11.4,
      11.4,
      9,
      12.6,
      10.2,
      11.4,
    ]);
    expect(limits(Puzzle.sky), List.filled(12, 6));
  });
}

void _expectClearLanes(VisualQuestion question, String why) {
  final gap = VisualQuestion.gapMs(question.crossMs);
  for (var lane = 0; lane < VisualQuestion.lanes; lane++) {
    final inLane = question.flyers.where((one) => one.lane == lane).toList();
    for (var i = 1; i < inLane.length; i++) {
      final wait = inLane[i].startMs - inLane[i - 1].startMs;
      expect(wait, greaterThanOrEqualTo(gap), reason: why);
      expect(inLane[i].goesLeft, inLane[i - 1].goesLeft, reason: why);
    }
  }
}
