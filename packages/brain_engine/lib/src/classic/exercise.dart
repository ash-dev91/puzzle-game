import 'package:brain_engine/src/puzzles/area.dart';

/// The exercises of a day in the Classic mode, in the order they are played.
enum Exercise {
  /// Find the ball that bounces highest.
  balls(Area.visual, 'balls', fullRound: 22),

  /// Remember which windows were lit.
  windows(Area.memory, 'windows', fullRound: 16),

  /// Type the answers to sums.
  sums(Area.calculation, 'sums', fullRound: 20),

  /// Find where a spider comes out of its web.
  web(Area.logic, 'web', fullRound: 15);

  new(this.area, this.key, {required this.fullRound});

  /// The area this exercise trains.
  final Area area;

  /// The short name used in addresses and saved data. Never change it.
  final String key;

  /// How many of the easiest questions are worth a full round. These are
  /// first guesses, to be set from real rounds.
  final int fullRound;
}
