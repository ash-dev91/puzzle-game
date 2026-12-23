import 'package:brain_engine/src/scoring/growth.dart';
import 'package:brain_engine/src/scoring/practice.dart';

/// What a level means in the Classic mode, where each exercise has its own.
extension ClassicLevel on Level {
  static const int _steps = 4;

  /// The difficulty step of the first question in a round.
  int get firstTaskStep => 1 + _steps * index;

  /// The hardest difficulty step in a round.
  int get lastTaskStep => _steps * (index + 1);

  /// The most points in one round: 600, 800 or 1000. A higher level can fill
  /// more of the brain.
  int get mostPoints => 600 + 200 * index;

  /// The points that win [medal] in one round.
  int pointsFor(Medal medal) =>
      mostPoints *
      switch (medal) {
        Medal.bronze => 50,
        Medal.silver => 70,
        Medal.gold => 85,
      } ~/
      100;

  /// The medal for a round with [points], or null below bronze.
  Medal? medalFor(int points) => Medal.values.reversed
      .where((medal) => points >= pointsFor(medal))
      .firstOrNull;

  /// The next medal to win after a round with [points], or null after gold.
  Medal? medalAfter(int points) =>
      Medal.values.where((medal) => points < pointsFor(medal)).firstOrNull;
}
