import 'package:brain_engine/src/daily_test.dart';
import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/scoring/score.dart';
import 'package:meta/meta.dart';

/// One answer that a player gave.
@immutable
class LoggedAnswer {
  /// Creates an answer.
  const new({required this.day, required this.mode, required this.outcome});

  /// Reads the text of [toString]. Throws a [FormatException] on a mistake.
  factory parse(String line) {
    if (line.split(' ')
        case [
          final day,
          final mode,
          final puzzle,
          final step,
          final mark && ('right' || 'wrong'),
          final usedMs,
          final limitMs,
        ]
        when Puzzle.values.any((one) => one.key == puzzle)) {
      return LoggedAnswer(
        day: Day.parse(day),
        mode: mode,
        outcome: Outcome(
          puzzle: Puzzle.fromKey(puzzle),
          step: int.parse(step),
          right: mark == 'right',
          usedMs: int.parse(usedMs),
          limitMs: int.parse(limitMs),
        ),
      );
    }
    throw FormatException('Not an answer', line);
  }

  /// The mode of an answer in the daily test.
  static const String daily = 'daily';

  /// When it was given.
  final Day day;

  /// Where it was given, such as [daily] or `practice`.
  final String mode;

  /// How it went.
  final Outcome outcome;

  @override
  String toString() =>
      '$day $mode ${outcome.puzzle.key} ${outcome.step} '
      '${outcome.right ? 'right' : 'wrong'} '
      '${outcome.usedMs} ${outcome.limitMs}';
}

/// All answers of one test player, as a small text file. It holds nothing
/// about who the player is.
@immutable
class PlayerLog {
  /// Creates a log of [answers], from the oldest to the newest.
  const new(this.answers);

  /// Reads the text of [toString]. Throws a [FormatException] on a mistake.
  factory parse(String text) {
    final lines = [
      for (final line in text.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    if (lines.isEmpty || lines.first != _title) {
      throw const FormatException('Not a file with answers');
    }
    return PlayerLog([...lines.skip(1).map(LoggedAnswer.parse)]);
  }

  static const _title = 'Brain Crown answers, version 1';

  /// Every answer, from the oldest to the newest.
  final List<LoggedAnswer> answers;

  /// The results of the daily tests that were finished.
  Map<Day, TestResult> get results {
    final byDay = <Day, List<Outcome>>{};
    for (final answer in answers) {
      if (answer.mode != LoggedAnswer.daily) continue;
      byDay.putIfAbsent(answer.day, () => []).add(answer.outcome);
    }
    return {
      for (final MapEntry(key: day, value: outcomes) in byDay.entries)
        if (outcomes.length == DailyTest.length) day: TestResult.of(outcomes),
    };
  }

  /// The average score in each area, or null before the first finished test.
  Map<Area, double>? get averages {
    final all = results.values;
    if (all.isEmpty) return null;
    return {
      for (final area in Area.values)
        area:
            all.fold<double>(0, (sum, one) => sum + one.scores[area]!) /
            all.length,
    };
  }

  /// Whether [other] is an earlier or later file of the same player. Answering
  /// times are in milliseconds, so two players never start the same way.
  bool isSamePlayerAs(PlayerLog other) =>
      answers.isNotEmpty &&
      other.answers.isNotEmpty &&
      '${answers.first}' == '${other.answers.first}';

  @override
  String toString() => [_title, ...answers, ''].join('\n');
}
