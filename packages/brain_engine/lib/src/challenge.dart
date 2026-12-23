import 'package:brain_engine/src/daily_test.dart';
import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/score.dart';
import 'package:meta/meta.dart';

/// What the 20 questions of a test grow from: a date, or a random number for
/// a challenge between friends.
@immutable
class TestSeed {
  /// The daily test of [day].
  factory day(Day day) => TestSeed._(day, day - _firstDay);

  /// A challenge test from a [number] below [numberCount].
  const new random(this.number) : day = null;

  /// Reads the text of [toString].
  factory parse(String text) => text.startsWith(_challenge)
      ? TestSeed.random(int.parse(text.substring(_challenge.length)))
      : TestSeed.day(Day.parse(text));

  const new _(this.day, this.number);

  static const _challenge = 'challenge-';
  static final Day _firstDay = Day(2020, 1, 1);

  /// How many different challenge tests there are.
  static const int numberCount = 1 << 22;

  /// The date of a daily test, or null for a challenge test.
  final Day? day;

  /// The number that a code holds.
  final int number;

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

/// A short code that a player sends to a friend. It holds the questions of a
/// test and the player's four scores, and nothing about the player.
///
/// Anyone can make a code with false scores, so never use one for a
/// leaderboard.
@immutable
class ChallengeCode {
  /// Creates a code for a finished test.
  const new({
    required this.seed,
    required this.scores,
    this.rules = rulesVersion,
  });

  /// The code for [result] in the test of [seed].
  factory of(TestSeed seed, TestResult result) =>
      ChallengeCode(seed: seed, scores: result.rounded);

  /// Leaves out I, L, O and U, which are easy to misread.
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static const _misread = {'I': '1', 'L': '1', 'O': '0'};
  static const _length = 12;

  /// Bits for the rules version, the kind of seed, the seed and one score.
  static const _rulesBits = 4;
  static const _numberBits = 22;
  static const _scoreBits = 7;

  /// The version of the question rules, such as `v1`.
  final String rules;

  /// The questions.
  final TestSeed seed;

  /// The sender's score in each area, from 0 to 100.
  final Map<Area, int> scores;

  /// Whether this version of the game can make the same questions.
  bool get isPlayable => rules == rulesVersion;

  /// Reads a code as a player typed it, or gives null if it has a mistake.
  static ChallengeCode? tryParse(String typed) {
    final digits = <int>[];
    for (final typedLetter in typed.toUpperCase().split('')) {
      final letter = _misread[typedLetter] ?? typedLetter;
      if (letter.trim().isEmpty || letter == '-') continue;
      final digit = _alphabet.indexOf(letter);
      if (digit < 0) return null;
      digits.add(digit);
    }
    if (digits.length != _length) return null;
    if (_checkDigit(digits.take(_length - 1)) != digits.last) return null;

    var bits = digits
        .take(_length - 1)
        .fold(0, (bits, digit) => bits << 5 | digit);
    int read(int count) {
      final value = bits & (1 << count) - 1;
      bits >>= count;
      return value;
    }

    final scores = {
      for (final area in Area.values.reversed) area: read(_scoreBits),
    };
    if (scores.values.any((score) => score > 100)) return null;
    final number = read(_numberBits);
    final isDay = read(1) == 0;
    return ChallengeCode(
      rules: 'v${read(_rulesBits)}',
      seed: isDay
          ? TestSeed.day(TestSeed._firstDay + number)
          : TestSeed.random(number),
      scores: scores,
    );
  }

  /// A check digit that notices any single wrong letter and any two letters
  /// that are swapped. Each place has a different weight in the field of 32
  /// numbers.
  static int _checkDigit(Iterable<int> digits) {
    int twice(int value) => value < 16 ? value << 1 : value << 1 ^ 0x25;
    return digits.fold(0, (sum, digit) => twice(sum ^ digit));
  }

  /// The code as the player sees it, such as `10AB-CDEF-GH12`.
  @override
  String toString() {
    var bits = int.parse(rules.substring(1));
    bits = bits << 1 | (seed.day == null ? 1 : 0);
    bits = bits << _numberBits | seed.number;
    for (final area in Area.values) {
      bits = bits << _scoreBits | scores[area]!;
    }
    final digits = [
      for (var place = _length - 2; place >= 0; place--) bits >> place * 5 & 31,
    ];
    final letters = [
      ...digits,
      _checkDigit(digits),
    ].map((digit) => _alphabet[digit]).join();
    return '${letters.substring(0, 4)}-${letters.substring(4, 8)}-'
        '${letters.substring(8)}';
  }
}

/// How a player did against a friend.
enum Duel {
  /// The player's overall score is higher.
  won,

  /// The rounded overall scores are equal.
  draw,

  /// The friend's overall score is higher.
  lost;

  /// Compares the rounded scores, because a code holds only those.
  factory between(Map<Area, int> mine, Map<Area, int> theirs) =>
      switch (overall(mine) - overall(theirs)) {
        > 0 => won,
        < 0 => lost,
        _ => draw,
      };

  /// The average of four rounded scores, as a whole percent.
  static int overall(Map<Area, int> scores) =>
      (scores.values.reduce((a, b) => a + b) / scores.length).round();
}
