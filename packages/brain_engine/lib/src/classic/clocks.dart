import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Two clocks show two times. How many minutes are between them?
class ClocksTask extends ClassicTask {
  /// Creates a question.
  const new({required super.step, required this.start, required this.answer});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (unit, least, most, passesTwelve) = _rules[step - 1];
    final gap = unit * random.between(least ~/ unit, most ~/ unit);
    final (first, last) = passesTwelve
        ? (_end - gap, _end - unit)
        : (_hour, _end - unit - gap);
    return ClocksTask(
      step: step,
      start: unit * random.between((first + unit - 1) ~/ unit, last ~/ unit),
      answer: gap,
    );
  }

  /// The times fall on whole steps of the first number. Then the least and the
  /// most minutes between the clocks, and whether the second one is always
  /// past one o’clock again.
  static const List<(int, int, int, bool)> _rules = [
    (30, 30, 90, false),
    (30, 60, 180, false),
    (15, 15, 90, false),
    (15, 45, 150, false),
    (5, 10, 55, false),
    (5, 25, 95, false),
    (5, 40, 140, false),
    (5, 65, 175, false),
    (1, 11, 59, false),
    (1, 21, 89, false),
    (1, 35, 115, true),
    (1, 65, 175, true),
  ];

  static const int _hour = 60;

  /// One o’clock, half a day after the first one.
  static const int _end = 13 * _hour;

  /// The time on the first clock, in minutes. One o’clock is 60, and the last
  /// time before it comes round again is 12:59.
  final int start;

  /// The minutes from the first clock to the second.
  final int answer;

  /// The time on the second clock, in minutes from the same start. It may run
  /// past 12:59.
  int get end => start + answer;

  /// A time as a clock says it, such as `1:05`.
  static String timeOf(int minutes) {
    final hour = (minutes ~/ _hour - 1) % 12 + 1;
    return '$hour:${'${minutes % _hour}'.padLeft(2, '0')}';
  }

  @override
  Exercise get exercise => Exercise.clocks;

  @override
  String describe() => 'clocks|$step|${timeOf(start)}|${timeOf(end)}|$answer';
}
