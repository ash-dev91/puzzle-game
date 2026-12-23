import 'package:brain_engine/src/seeded_random.dart';

/// The shapes used by the Logic and Memory puzzles.
enum Shape {
  /// A circle.
  circle,

  /// A triangle.
  triangle,

  /// A square. In Logic this is the unit of weight, never an unknown.
  square,

  /// A star.
  star,

  /// A heart.
  heart,

  /// A crescent moon.
  moon,
}

/// Random shapes to remember. No shape comes twice in a row, and none more than
/// twice in all.
List<Shape> shapesInARow(int length, SeededRandom random) {
  while (true) {
    final result = <Shape>[];
    while (result.length < length) {
      final options = [
        for (final shape in Shape.values)
          if ((result.isEmpty || result.last != shape) &&
              result.where((used) => used == shape).length < 2)
            shape,
      ];
      if (options.isEmpty) break;
      result.add(random.pick(options));
    }
    if (result.length == length) return result;
  }
}
