import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/growth.dart';

/// The exercises of the Classic mode, in the order in which their areas are
/// played.
enum Exercise {
  /// Find the ball that bounces highest.
  balls(Area.visual, 'balls', fullRounds: (22, 18, 14)),

  /// Count the stars.
  stars(Area.visual, 'stars', fullRounds: (17, 16, 15)),

  /// Find the kind of leaf that fell most.
  leaves(Area.visual, 'leaves', fullRounds: (12, 10, 9)),

  /// Name the object in the dark.
  spot(Area.visual, 'spot', fullRounds: (16, 13, 10)),

  /// Remember which windows were lit.
  windows(Area.memory, 'windows', fullRounds: (16, 12, 9)),

  /// Repeat pictures in their order.
  shapes(Area.memory, 'shapes', fullRounds: (14, 9, 7)),

  /// Remember a phone number.
  phone(Area.memory, 'phone', fullRounds: (15, 11, 7)),

  /// Build a stack of boxes again.
  boxes(Area.memory, 'boxes', fullRounds: (12, 8, 5)),

  /// Type the answers to sums.
  sums(Area.calculation, 'sums', fullRounds: (22, 20, 11)),

  /// Work out the minutes between two clocks.
  clocks(Area.calculation, 'clocks', fullRounds: (12, 9, 6)),

  /// Tap the alien with the answer before it lands.
  aliens(Area.calculation, 'aliens', fullRounds: (24, 20, 10)),

  /// Add up the numbers on a train.
  train(Area.calculation, 'train', fullRounds: (11, 8, 6)),

  /// Find where a spider comes out of its web.
  web(Area.logic, 'web', fullRounds: (16, 11, 8)),

  /// Slide tiles until they make a picture.
  slider(Area.logic, 'slider', fullRounds: (8, 4, 3)),

  /// Work out the weight of a shape.
  weights(Area.logic, 'weights', fullRounds: (15, 8, 4)),

  /// Find the picture that breaks the rule.
  odd(Area.logic, 'odd', fullRounds: (24, 13, 9));

  new(this.area, this.key, {required this._fullRounds});

  /// The exercise whose [Exercise.key] is [key], or null for an unknown one.
  static Exercise? fromKey(String key) =>
      values.where((exercise) => exercise.key == key).firstOrNull;

  /// The exercises that train [area].
  static List<Exercise> of(Area area) => [
    for (final exercise in values)
      if (exercise.area == area) exercise,
  ];

  /// The brain rating that opens the first exercise of an area, the second and
  /// so on.
  static const List<int> _ratings = [0, 0, 200, 400];

  /// The ratings at which new exercises open, from the lowest.
  static final List<int> steps = [
    for (final rating in _ratings)
      if (rating > 0) rating,
  ];

  /// The brain rating from which on this exercise can be played.
  int get opensAt => _ratings[of(area).indexOf(this)];

  /// The areas in the order a day plays them.
  static final List<Area> areasInOrder = [
    ...{for (final exercise in values) exercise.area},
  ];

  /// The area this exercise trains.
  final Area area;

  /// The short name used in addresses and saved data. Never change it.
  final String key;

  final (int, int, int) _fullRounds;

  /// How many of the easiest questions of [level] are worth a full round.
  /// These are first guesses, to be set from real rounds.
  int fullRound(Level level) => switch (level) {
    Level.junior => _fullRounds.$1,
    Level.master => _fullRounds.$2,
    Level.genius => _fullRounds.$3,
  };
}
