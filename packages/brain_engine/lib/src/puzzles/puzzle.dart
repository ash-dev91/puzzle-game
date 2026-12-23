import 'package:brain_engine/src/puzzles/area.dart';

/// The puzzles. Each area has two.
enum Puzzle {
  /// Balance the scales.
  scales(Area.logic, 'logic'),

  /// Rebuild a scrambled picture.
  picture(Area.logic, 'picture'),

  /// Find the missing number.
  missing(Area.calculation, 'calc'),

  /// Cross a grid so that the numbers add up.
  path(Area.calculation, 'path'),

  /// Repeat the shapes.
  shapes(Area.memory, 'memory'),

  /// Type a number from memory.
  number(Area.memory, 'number'),

  /// Count what flies past.
  sky(Area.visual, 'visual'),

  /// Name what a small light shows.
  spotlight(Area.visual, 'spotlight');

  new(this.area, this.key);

  /// The area this puzzle trains.
  final Area area;

  /// The short name used in question keys and saved data. Never change it.
  final String key;

  /// The puzzle whose [Puzzle.key] is [key].
  static Puzzle fromKey(String key) =>
      values.firstWhere((puzzle) => puzzle.key == key);

  /// The two puzzles of [area], the older one first.
  static List<Puzzle> of(Area area) => [
    for (final puzzle in values)
      if (puzzle.area == area) puzzle,
  ];
}
