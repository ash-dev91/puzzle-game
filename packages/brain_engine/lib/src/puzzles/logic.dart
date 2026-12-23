import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/puzzles/shape.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:meta/meta.dart';

/// Everything on one side of a pair of scales.
@immutable
class Pan {
  /// Creates a pan holding [shapes] and a number of [squares].
  const new({this.shapes = const [], this.squares = 0});

  /// The shapes with an unknown weight.
  final List<Shape> shapes;

  /// How many squares, each weighing exactly 1.
  final int squares;

  /// The total weight, given the weight of each shape.
  int weight(Map<Shape, int> weights) =>
      squares + shapes.fold(0, (sum, shape) => sum + weights[shape]!);

  /// The pan as text, for example `circle+circle+3`.
  String describe() => [
    ...shapes.map((shape) => shape.name),
    if (squares > 0) '$squares',
  ].join('+');
}

/// Which side of the scales is lower.
enum Tilt {
  /// The left side is heavier.
  left,

  /// Both sides weigh the same.
  level,

  /// The right side is heavier.
  right;

  /// The tilt of the same scales seen from the other side.
  Tilt get mirrored => switch (this) {
    left => right,
    level => level,
    right => left,
  };
}

/// One pair of scales.
@immutable
class Scales {
  /// Creates scales with two pans.
  const new(this.left, this.right, {this.tilt = Tilt.level});

  /// What sits on the left.
  final Pan left;

  /// What sits on the right.
  final Pan right;

  /// Which side is lower.
  final Tilt tilt;

  /// The same scales with the sides swapped.
  Scales get mirrored => Scales(right, left, tilt: tilt.mirrored);

  /// The scales as text, for example `circle>star`.
  String describe() {
    final sign = switch (tilt) {
      Tilt.left => '>',
      Tilt.level => '=',
      Tilt.right => '<',
    };
    return '${left.describe()}$sign${right.describe()}';
  }
}

/// Balance the scales.
sealed class LogicQuestion extends Question {
  const new({
    required super.step,
    required super.limitMs,
    required this.scales,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) =>
      step <= 4 ? OrderQuestion._(step, random) : WeighQuestion._(step, random);

  static const List<int> _limitsMs = [
    12000, 12000, 15000, 18000, 15000, 18000, //
    22000, 22000, 28000, 30000, 36000, 40000,
  ];

  /// The shapes whose weight the player works out. A square is the unit of
  /// weight, so it is never one of them.
  static const List<Shape> unknownShapes = [
    Shape.circle,
    Shape.triangle,
    Shape.star,
    Shape.heart,
    Shape.moon,
  ];

  /// The scales shown, from top to bottom.
  final List<Scales> scales;

  @override
  Puzzle get puzzle => Puzzle.scales;
}

/// Put the shapes in order of weight.
class OrderQuestion extends LogicQuestion {
  /// Creates a question from ready-made parts.
  const new({
    required super.step,
    required super.limitMs,
    required super.scales,
    required this.answer,
    required this.choices,
    required this.lightestFirst,
  });

  factory _(int step, SeededRandom random) {
    final count = step <= 2 ? 3 : 4;
    final heavyToLight = random
        .shuffled(LogicQuestion.unknownShapes)
        .take(count)
        .toList();
    final pairs = [
      for (var i = 0; i + 1 < count; i++)
        Scales(
          Pan(shapes: [heavyToLight[i]]),
          Pan(shapes: [heavyToLight[i + 1]]),
          tilt: Tilt.left,
        ),
    ];
    final scales = switch (step) {
      1 => _onOneSide(pairs, random),
      2 => random.shuffled(_onBothSides(pairs, random)),
      3 => _onBothSides(pairs, random),
      _ => _mixedUp(_onBothSides(pairs, random), random),
    };
    final lightestFirst = step == 4;
    return OrderQuestion(
      step: step,
      limitMs: LogicQuestion._limitsMs[step - 1],
      scales: List.unmodifiable(scales),
      answer: List.unmodifiable(
        lightestFirst ? heavyToLight.reversed : heavyToLight,
      ),
      choices: List.unmodifiable(random.shuffled(heavyToLight)),
      lightestFirst: lightestFirst,
    );
  }

  /// The shapes in the right order.
  final List<Shape> answer;

  /// The same shapes in the order the buttons are laid out.
  final List<Shape> choices;

  /// Whether the player starts with the lightest shape.
  final bool lightestFirst;

  @override
  String describe() =>
      'logic|$step|${scales.map((one) => one.describe()).join(' ')}|'
      '${choices.map((shape) => shape.name).join(' ')}|'
      '${answer.map((shape) => shape.name).join(' ')}';

  static List<Scales> _onOneSide(List<Scales> pairs, SeededRandom random) =>
      random.coin() ? pairs : [for (final pair in pairs) pair.mirrored];

  /// Mirrors some of the scales, but never all or none of them.
  static List<Scales> _onBothSides(List<Scales> pairs, SeededRandom random) {
    final mirror = random.shuffled([
      true,
      false,
      for (var i = 2; i < pairs.length; i++) random.coin(),
    ]);
    return [
      for (final (i, pair) in pairs.indexed)
        if (mirror[i]) pair.mirrored else pair,
    ];
  }

  /// Any order that doesn't list the shapes from end to end.
  static List<Scales> _mixedUp(List<Scales> pairs, SeededRandom random) {
    final [first, middle, last] = pairs;
    final outer = random.shuffled([first, last]);
    return random.coin() ? [middle, ...outer] : [...outer, middle];
  }
}

/// Work out how many squares balance one shape.
class WeighQuestion extends LogicQuestion {
  /// Creates a question from ready-made parts.
  const new({
    required super.step,
    required super.limitMs,
    required super.scales,
    required this.asked,
    required this.answer,
  });

  factory _(int step, SeededRandom random) {
    final [first, second, third, ...] = random.shuffled(
      LogicQuestion.unknownShapes,
    );
    while (true) {
      final made = _make(step, random, first, second, third);
      final weights = made.weights.values;
      final fits =
          weights.every((weight) => weight >= 1 && weight <= 12) &&
          weights.toSet().length == weights.length;
      if (!fits) continue;
      return WeighQuestion(
        step: step,
        limitMs: LogicQuestion._limitsMs[step - 1],
        scales: List.unmodifiable(
          random
              .shuffled(made.scales)
              .map((one) => random.coin() ? one : one.mirrored),
        ),
        asked: made.asked,
        answer: made.weights[made.asked]!,
      );
    }
  }

  /// The shape whose weight is asked for.
  final Shape asked;

  /// Its weight in squares, from 1 to 12.
  final int answer;

  @override
  String describe() =>
      'logic|$step|${scales.map((one) => one.describe()).join(' ')}|'
      '${asked.name}|$answer';

  /// Letters follow the plan: a is the circle, b the triangle, c the star.
  static ({List<Scales> scales, Map<Shape, int> weights, Shape asked}) _make(
    int step,
    SeededRandom random,
    Shape a,
    Shape b,
    Shape c,
  ) {
    final between = random.between;
    final wa = between(1, 9);
    switch (step) {
      case 5:
        final k = between(1, 5);
        return (
          scales: [
            _level([a], 0, [], wa),
            _level([b], 0, [a], k),
          ],
          weights: {a: wa, b: wa + k},
          asked: b,
        );
      case 6:
        final k = between(0, 5);
        return (
          scales: [
            _level([a], 0, [], wa),
            _level([b], 0, [a, a], k),
          ],
          weights: {a: wa, b: 2 * wa + k},
          asked: b,
        );
      case 7:
        final k = between(1, 6);
        return (
          scales: [
            _level([a], 0, [], wa),
            _level([b], 0, [a], k),
            _level([c], 0, [a, b], 0),
          ],
          weights: {a: wa, b: wa + k, c: 2 * wa + k},
          asked: c,
        );
      case 8:
        final (k, m) = (between(1, 3), between(1, 5));
        return (
          scales: [
            _level([a], k, [], wa + k),
            _level([b], m, [a, a], 0),
          ],
          weights: {a: wa, b: 2 * wa - m},
          asked: b,
        );
      case 9:
        final (k, wb) = (between(1, 6), between(1, 6));
        return (
          scales: [
            _level([a, b], 0, [], 2 * wb + k),
            _level([a], 0, [b], k),
          ],
          weights: {a: wb + k, b: wb},
          asked: a,
        );
      case 10:
        final k = between(1, 6);
        return (
          scales: [
            _level([a, a, b], 0, [], 3 * wa + k),
            _level([b], 0, [a], k),
          ],
          weights: {a: wa, b: wa + k},
          asked: b,
        );
      case 11:
        final (wb, wc) = (between(1, 6), between(1, 6));
        return (
          scales: [
            _level([a, b], 0, [], wa + wb),
            _level([b, c], 0, [], wb + wc),
            _level([a, c], 0, [], wa + wc),
          ],
          weights: {a: wa, b: wb, c: wc},
          asked: a,
        );
      case 12:
        final (k, wc) = (between(1, 4), between(1, 8));
        return (
          scales: [
            _level([a, a], 0, [b, c], 0),
            _level([b], 0, [a], k),
            _level([a, b, c], 0, [], 3 * wc + 3 * k),
          ],
          weights: {a: wc + k, b: wc + 2 * k, c: wc},
          asked: b,
        );
      default:
        throw ArgumentError.value(step, 'step');
    }
  }

  static Scales _level(
    List<Shape> left,
    int leftSquares,
    List<Shape> right,
    int rightSquares,
  ) => Scales(
    Pan(shapes: left, squares: leftSquares),
    Pan(shapes: right, squares: rightSquares),
  );
}
