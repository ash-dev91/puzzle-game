import 'package:brain_engine/src/puzzles/area.dart';

/// The puzzles. Each area has two in its tests, and some have more to practise.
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
  spotlight(Area.visual, 'spotlight'),

  /// Fill a board with one colour.
  flood(Area.logic, 'flood', isOnlyPractice: true),

  /// Sort candies by colour.
  candy(Area.logic, 'candy', isOnlyPractice: true),

  /// Move stars until no lines cross.
  untangle(Area.visual, 'untangle', isOnlyPractice: true),

  /// Turn wires until every lamp is lit.
  lamps(Area.visual, 'lamps', isOnlyPractice: true);

  new(this.area, this.key, {this.isOnlyPractice = false});

  /// The area this puzzle trains.
  final Area area;

  /// The short name used in question keys and saved data. Never change it.
  final String key;

  /// Whether the puzzle never comes up in the daily test, a challenge or a
  /// trial. Taking one into the daily test needs new `Rules`.
  final bool isOnlyPractice;

  /// The puzzle whose [Puzzle.key] is [key].
  static Puzzle fromKey(String key) =>
      values.firstWhere((puzzle) => puzzle.key == key);

  /// All puzzles of [area], the older ones first.
  static List<Puzzle> of(Area area) => [
    for (final puzzle in values)
      if (puzzle.area == area) puzzle,
  ];

  /// The two puzzles that [area] has in tests, the older one first.
  static List<Puzzle> testedIn(Area area) => [
    for (final puzzle in of(area))
      if (!puzzle.isOnlyPractice) puzzle,
  ];
}
