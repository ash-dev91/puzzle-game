import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/puzzles/logic.dart';
import 'package:brain_engine/src/puzzles/shape.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// All scales are level. How many squares weigh as much as one shape?
class WeightsTask extends ClassicTask {
  /// Creates a question.
  const new({
    required super.step,
    required this.scales,
    required this.asked,
    required this.answer,
  });

  /// Makes a random question at [step]. One pair of scales is made here, and
  /// more of them come from the daily test.
  factory generate(int step, SeededRandom random) {
    if (step > _alone) {
      final question = LogicQuestion.generate(
        _dailySteps[step - _alone - 1],
        random,
      ) as WeighQuestion;
      return WeightsTask(
        step: step,
        scales: question.scales,
        asked: question.asked,
        answer: question.answer,
      );
    }
    final asked = random.pick(LogicQuestion.unknownShapes);
    final (weight, scales) = _one(step, asked, random);
    return WeightsTask(
      step: step,
      scales: [if (random.coin()) scales else scales.mirrored],
      asked: asked,
      answer: weight,
    );
  }

  /// Up to this step there is one pair of scales.
  static const int _alone = 4;

  /// The steps of the daily test for the steps after that. The first four have
  /// two pairs of scales, and the last four have three, except for one.
  static const List<int> _dailySteps = [5, 6, 8, 9, 7, 10, 11, 12];

  /// The weight of [shape], and the scales that show it.
  static (int, Scales) _one(int step, Shape shape, SeededRandom random) {
    final extra = random.between(1, 4);
    switch (step) {
      case 1:
        final weight = random.between(1, 6);
        return (
          weight,
          Scales(
            Pan(shapes: [shape], squares: extra),
            Pan(squares: weight + extra),
          ),
        );
      case 2:
        final weight = random.between(2, 8);
        return (
          weight,
          Scales(Pan(shapes: [shape, shape]), Pan(squares: 2 * weight)),
        );
      case 3:
        final weight = random.between(2, 8);
        return (
          weight,
          Scales(
            Pan(shapes: [shape, shape], squares: extra),
            Pan(squares: 2 * weight + extra),
          ),
        );
      default:
        final weight = random.between(3, 9);
        return (
          weight,
          Scales(
            Pan(shapes: [shape, shape, shape], squares: extra),
            Pan(shapes: [shape], squares: 2 * weight + extra),
          ),
        );
    }
  }

  /// The scales, from top to bottom. All of them are level.
  final List<Scales> scales;

  /// The shape whose weight is asked for.
  final Shape asked;

  /// Its weight in squares, from 1 to 12.
  final int answer;

  /// The weight of every shape on the scales, with the asked one at the end.
  Map<Shape, int> get weights {
    final others = {
      for (final one in scales) ...[...one.left.shapes, ...one.right.shapes],
    }..remove(asked);
    Map<Shape, int>? fill(Map<Shape, int> known, List<Shape> open) {
      if (open.isEmpty) {
        final all = {...known, asked: answer};
        final isLevel = scales.every(
          (one) => one.left.weight(all) == one.right.weight(all),
        );
        return isLevel ? all : null;
      }
      for (var weight = 1; weight <= 12; weight++) {
        final all = fill({...known, open.first: weight}, open.sublist(1));
        if (all != null) return all;
      }
      return null;
    }

    return fill(const {}, [...others])!;
  }

  @override
  Exercise get exercise => Exercise.weights;

  @override
  String describe() =>
      'weights|$step|${scales.map((one) => one.describe()).join(' ')}|'
      '${asked.name}|$answer';
}
