import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:meta/meta.dart';

/// A version of the question rules.
///
/// Add one, starting on a future date, whenever a change alters the questions
/// of any day. Phones with an older game then still get the same test until
/// that date. The saved test files show when that happens.
enum Rules {
  /// Four puzzles.
  v1,

  /// Eight puzzles, where each area alternates between its two.
  v2;

  /// The first day of [v2].
  static final Day _secondStart = Day(2026, 12, 24);

  /// The newest rules, which every new challenge uses.
  static const Rules newest = v2;

  /// The number that a challenge code holds.
  int get version => index + 1;

  /// The rules of the daily test on [day].
  static Rules on(Day day) => day < _secondStart ? v1 : v2;
}

/// What the 20 questions of a test grow from: a date, or a random number for
/// a challenge between friends.
@immutable
class TestSeed {
  /// The daily test of [day].
  factory day(Day day) => TestSeed._(day, day - _firstDay);

  /// A challenge test from a [number] below [numberCount].
  const new random(this.number) : day = null;

  /// The seed that a code holds as [number].
  factory fromCode({required bool isDay, required int number}) =>
      isDay ? TestSeed.day(_firstDay + number) : TestSeed.random(number);

  /// Reads the text of [toString].
  factory parse(String text) => text.startsWith(_challenge)
      ? TestSeed.random(int.parse(text.substring(_challenge.length)))
      : TestSeed.day(Day.parse(text));

  const new _(this.day, this.number);

  /// Reads a seed as [TestSeed.parse] does, or gives null if there is no such
  /// test.
  static TestSeed? tryParse(String text) {
    if (text.startsWith(_challenge)) {
      final number = int.tryParse(text.substring(_challenge.length));
      return number != null && number >= 0 && number < numberCount
          ? TestSeed.random(number)
          : null;
    }
    final day = Day.tryParse(text);
    return day == null ? null : TestSeed.day(day);
  }

  static const _challenge = 'challenge-';
  static final Day _firstDay = Day(2020, 1, 1);

  /// How many different challenge tests there are.
  static const int numberCount = 1 << 22;

  /// The date of a daily test, or null for a challenge test.
  final Day? day;

  /// The number that a code holds.
  final int number;

  /// The version of the question rules for this test.
  Rules get rules => switch (day) {
    final day? => Rules.on(day),
    null => Rules.newest,
  };

  /// The puzzle that [area] has in this test.
  ///
  /// Each area takes turns, and every test has two older and two newer
  /// puzzles.
  Puzzle puzzleFor(Area area) {
    final both = Puzzle.testedIn(area);
    final isNew = rules != Rules.v1 && (number + area.index).isOdd;
    return isNew ? both.last : both.first;
  }

  /// The text used in question keys and saved data.
  @override
  String toString() => day == null ? '$_challenge$number' : '$day';

  @override
  bool operator ==(Object other) =>
      other is TestSeed &&
      other.number == number &&
      (other.day == null) == (day == null);

  @override
  int get hashCode => Object.hash(number, day == null);
}
