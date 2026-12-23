import 'dart:math';

import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Five balls bounce. Which one goes highest?
class BallsTask extends ClassicTask {
  /// Creates a question with [balls] from left to right.
  const new({required super.step, required this.balls});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (gap, hasOwnPace) = _rules[step - 1];
    final highest = random.between(820, 1000);
    final second = highest - gap;
    final heights = random.shuffled([
      highest,
      second,
      // From the middle steps on, a third ball comes close too.
      if (step > 4)
        second - random.between(10, gap)
      else
        random.between(380, second - 20),
      for (var i = 0; i < count - 3; i++) random.between(380, second - 20),
    ]);
    return BallsTask(
      step: step,
      balls: [
        for (final height in heights)
          Ball(
            height: height,
            flightMs:
                (_longestFlightMs *
                        sqrt(height / 1000) *
                        (hasOwnPace ? random.between(75, 125) / 100 : 1))
                    .round(),
            startMs: random.between(0, _longestFlightMs),
          ),
      ],
    );
  }

  /// How many balls there are.
  static const int count = 5;

  static const int _longestFlightMs = 1300;

  /// How far the second ball stays below the highest one, in thousandths of
  /// the room, and whether each ball has its own pace. Without its own pace a
  /// higher ball also takes longer, as real ones do.
  static const List<(int, bool)> _rules = [
    (250, false),
    (210, false),
    (180, false),
    (150, false),
    (130, false),
    (110, false),
    (95, false),
    (80, false),
    (100, true),
    (85, true),
    (70, true),
    (55, true),
  ];

  /// The balls from left to right.
  final List<Ball> balls;

  /// The place of the ball that goes highest, counted from 0.
  int get answer {
    var best = 0;
    for (var i = 1; i < balls.length; i++) {
      if (balls[i].height > balls[best].height) best = i;
    }
    return best;
  }

  @override
  Exercise get exercise => Exercise.balls;

  @override
  String describe() => 'balls|$step|${balls.join(' ')}|$answer';
}

/// A ball that keeps bouncing to the same height.
class Ball {
  /// Creates a ball.
  const new({
    required this.height,
    required this.flightMs,
    required this.startMs,
  });

  /// How long a ball rests on the floor between two bounces.
  static const int restMs = 110;

  /// How high it goes, in thousandths of the room.
  final int height;

  /// How long it is in the air in one bounce.
  final int flightMs;

  /// How far into its bounce the ball starts.
  final int startMs;

  double _bounceMs(double ms) => (ms + startMs) % (flightMs + restMs);

  /// How far the ball is through its flight after [ms], from 0 to 1. Null
  /// while it rests on the floor.
  double? flightAt(double ms) {
    final since = _bounceMs(ms);
    return since < flightMs ? since / flightMs : null;
  }

  /// How far the ball is through its rest on the floor after [ms], from 0 to
  /// 1. It is 0 while the ball flies.
  double restAt(double ms) => max(0, _bounceMs(ms) - flightMs) / restMs;

  /// How high the ball is after [ms], as a part of the room from 0 to 1.
  double heightAt(double ms) {
    final flight = flightAt(ms);
    if (flight == null) return 0;
    return height / 1000 * 4 * flight * (1 - flight);
  }

  @override
  String toString() => '$height/$flightMs/$startMs';
}
