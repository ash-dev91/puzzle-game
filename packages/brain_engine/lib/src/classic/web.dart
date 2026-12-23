import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// A spider climbs down a thread and crosses every side thread it meets.
/// Where does it come out?
class WebTask extends ClassicTask {
  /// Creates a question.
  const new({
    required super.step,
    required this.threads,
    required this.crossings,
    required this.start,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (threads, count, leastCrossed) = _rules[step - 1];
    while (true) {
      final crossings = <int>[];
      while (crossings.length < count) {
        final next = random.between(0, threads - 2);
        // Two in a row between the same threads would cancel each other out.
        if (crossings.isEmpty || crossings.last != next) crossings.add(next);
      }
      final task = WebTask(
        step: step,
        threads: threads,
        crossings: crossings,
        start: random.between(0, threads - 1),
      );
      final isWhole = {...crossings}.length == threads - 1;
      if (isWhole && task.crossed >= leastCrossed) return task;
    }
  }

  /// The threads that hang down, the side threads between them, and how many
  /// of those the spider crosses at least.
  static const List<(int, int, int)> _rules = [
    (4, 4, 2),
    (4, 4, 2),
    (4, 5, 3),
    (4, 5, 3),
    (5, 7, 3),
    (5, 8, 4),
    (5, 9, 4),
    (5, 9, 5),
    (6, 10, 4),
    (6, 11, 5),
    (6, 12, 5),
    (6, 13, 6),
  ];

  /// How many threads hang down.
  final int threads;

  /// The side threads from top to bottom. Each number is the thread on its
  /// left, counted from 0.
  final List<int> crossings;

  /// The thread where the spider starts, counted from 0.
  final int start;

  /// The thread the spider is on: at the top, and after each side thread.
  List<int> get route {
    final route = [start];
    for (final left in crossings) {
      final now = route.last;
      route.add(
        now == left
            ? left + 1
            : now == left + 1
            ? left
            : now,
      );
    }
    return route;
  }

  /// The thread where the spider comes out, counted from 0.
  int get answer => route.last;

  /// How many side threads the spider crosses.
  int get crossed {
    final route = this.route;
    var count = 0;
    for (var i = 1; i < route.length; i++) {
      if (route[i] != route[i - 1]) count++;
    }
    return count;
  }

  @override
  Exercise get exercise => Exercise.web;

  @override
  String describe() =>
      'web|$step|$threads|${crossings.join(' ')}|$start|$answer';
}
