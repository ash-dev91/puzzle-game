import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:meta/meta.dart';

/// Stars appear for a moment. How many were there?
class StarsTask extends ClassicTask {
  /// Creates a question.
  const new({
    required super.step,
    required this.stars,
    required this.planets,
    required this.holdMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (least, most, holdMs, planets) = _rules[step - 1];
    final count = random.between(least, most);
    final cells = random.shuffled([
      for (var cell = 0; cell < _columns * _rows; cell++) cell,
    ]);
    final spots = [
      for (final cell in cells.take(count + planets))
        SkySpot(
          x: _inside(cell % _columns, _columns, random),
          y: _inside(cell ~/ _columns, _rows, random),
          size: random.between(75, 100),
        ),
    ];
    return StarsTask(
      step: step,
      stars: spots.sublist(0, count),
      planets: spots.sublist(count),
      holdMs: holdMs,
    );
  }

  /// The sky is cut into this many cells, with one thing in each at most, so
  /// that nothing overlaps.
  static const int _columns = 5;
  static const int _rows = 6;

  /// A place in the cell at [index] of [count], in thousandths of the sky.
  static int _inside(int index, int count, SeededRandom random) =>
      (1000 * index + 500 + random.between(-200, 200)) ~/ count;

  /// The fewest and most stars, how long all of them show, and how many
  /// planets are there to ignore.
  static const List<(int, int, int, int)> _rules = [
    (3, 5, 1500, 0),
    (4, 6, 1500, 0),
    (5, 7, 1500, 0),
    (5, 8, 1200, 0),
    (7, 9, 1600, 0),
    (7, 10, 1500, 0),
    (8, 11, 1500, 0),
    (9, 12, 1400, 0),
    (10, 12, 1500, 2),
    (10, 13, 1400, 3),
    (11, 15, 1400, 3),
    (12, 16, 1300, 4),
  ];

  /// The time between two stars that light up.
  static const int popMs = 45;

  /// The stars in the order they light up.
  final List<SkySpot> stars;

  /// Planets, which don't count.
  final List<SkySpot> planets;

  /// How long everything shows after the last star.
  final int holdMs;

  /// How many stars there are.
  int get answer => stars.length;

  /// The numbers to choose from. They are the same for a whole level, so that
  /// they give nothing away.
  List<int> get choices {
    final (first, count) = switch (step) {
      <= 4 => (3, 6),
      <= 8 => (5, 8),
      _ => (9, 8),
    };
    return [for (var i = 0; i < count; i++) first + i];
  }

  @override
  Exercise get exercise => Exercise.stars;

  @override
  int get showMs => popMs * stars.length + holdMs;

  @override
  String describe() =>
      'stars|$step|${stars.join(' ')}|${planets.join(' ')}|$answer';
}

/// Where something is in the sky.
@immutable
class SkySpot {
  /// Creates a place.
  const new({required this.x, required this.y, required this.size});

  /// From the left, in thousandths of the sky.
  final int x;

  /// From the top, in thousandths of the sky.
  final int y;

  /// How large it is, as a percentage of the largest.
  final int size;

  @override
  String toString() => '$x/$y/$size';
}
