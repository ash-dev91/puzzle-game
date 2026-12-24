import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Read a number, then type it from memory.
class NumberQuestion extends Question {
  /// Creates a question that shows [digits].
  const new({
    required super.step,
    required super.limitMs,
    required this.digits,
    required this.backwards,
    required this.readMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    return NumberQuestion(
      step: step,
      limitMs: 3000 + 1000 * rule.length + (rule.backwards ? 2000 : 0),
      digits: digitsToRemember(rule.length, random),
      backwards: rule.backwards,
      readMs: rule.readMs,
    );
  }

  static const List<_NumberRule> _rules = [
    _NumberRule(4, 2400),
    _NumberRule(5, 2800),
    _NumberRule(5, 2200),
    _NumberRule(6, 3000),
    _NumberRule(6, 2400),
    _NumberRule(7, 3000),
    _NumberRule(8, 3400),
    _NumberRule(8, 2600),
    _NumberRule(5, 3000, backwards: true),
    _NumberRule(9, 3200),
    _NumberRule(6, 3200, backwards: true),
    _NumberRule(7, 3600, backwards: true),
  ];

  /// The number as it is shown.
  final String digits;

  /// Whether the player types it from the last digit to the first.
  final bool backwards;

  /// How long the number is on screen.
  final int readMs;

  /// What the player should type.
  String get answer => backwards ? digits.split('').reversed.join() : digits;

  @override
  Puzzle get puzzle => Puzzle.number;

  @override
  int get showMs => readMs;

  /// Splits [digits] into the short groups of a phone number, such as
  /// `482 915 637`.
  static String grouped(String digits) {
    final size = digits.length % 4 == 0 ? 4 : 3;
    // A single digit never stands alone.
    final groups = <String>[];
    var rest = digits;
    while (rest.length > size + 1) {
      groups.add(rest.substring(0, size));
      rest = rest.substring(size);
    }
    return [...groups, rest].join(' ');
  }

  @override
  String describe() =>
      'number|$step|$digits|${backwards ? 'backwards' : 'forwards'}|$readMs';

  /// A random number with no zero at the start, no digit more than twice or
  /// twice in a row, and no three digits that count up or down.
  static String digitsToRemember(int length, SeededRandom random) {
    final digits = <int>[];
    while (digits.length < length) {
      final next = random.between(digits.isEmpty ? 1 : 0, 9);
      final count = digits.length;
      final repeats = digits.where((digit) => digit == next).length == 2;
      final counts =
          count >= 2 &&
          (next - digits[count - 1]).abs() == 1 &&
          next - digits[count - 1] == digits[count - 1] - digits[count - 2];
      if (repeats || counts || (count > 0 && digits.last == next)) continue;
      digits.add(next);
    }
    return digits.join();
  }
}

class _NumberRule {
  const new(this.length, this.readMs, {this.backwards = false});

  final int length;
  final int readMs;
  final bool backwards;
}
