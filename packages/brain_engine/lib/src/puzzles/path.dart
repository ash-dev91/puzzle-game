import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Cross a grid of numbers so that they add up to a target.
///
/// The path runs from the top left corner to the bottom right one. Both
/// corners count, and no number is used twice.
class PathQuestion extends Question {
  /// Creates a question. [numbers] are in rows from the top.
  const new({
    required super.step,
    required super.limitMs,
    required this.columns,
    required this.numbers,
    required this.anyDirection,
    required this.target,
    required this.answer,
  });

  /// Makes a random question at [step], where one path fits.
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    final paths = _allPaths(rule.columns, rule.rows, rule.anyDirection);
    while (true) {
      final numbers = rule.numbers(random);
      final byTotal = <int, List<List<int>>>{};
      for (final path in paths) {
        final total = path.fold(0, (sum, place) => sum + numbers[place]);
        byTotal.putIfAbsent(total, () => []).add(path);
      }
      final fits = [
        for (final MapEntry(key: total, value: paths) in byTotal.entries)
          if (paths.length == 1 && total > 0) (total, paths.single),
      ];
      // With few fitting totals, the answer would often be the largest or the
      // smallest total, which is easier to find.
      if (fits.length < 3) continue;
      final (target, answer) = random.pick(fits);
      return PathQuestion(
        step: step,
        limitMs: rule.seconds * 1000,
        columns: rule.columns,
        numbers: List.unmodifiable(numbers),
        anyDirection: rule.anyDirection,
        target: target,
        answer: List.unmodifiable(answer),
      );
    }
  }

  static const List<_PathRule> _rules = [
    _PathRule(3, 3, 1, 4, seconds: 16),
    _PathRule(3, 3, 1, 6, seconds: 16),
    _PathRule(3, 3, 1, 9, seconds: 18),
    _PathRule(3, 4, 1, 9, seconds: 22),
    _PathRule(3, 3, 2, 15, seconds: 22),
    _PathRule(4, 4, 1, 9, seconds: 28),
    _PathRule(3, 3, 1, 9, seconds: 28, anyDirection: true),
    _PathRule(3, 4, 1, 12, seconds: 30, minusCount: 4),
    _PathRule(3, 4, 1, 9, seconds: 34, anyDirection: true),
    _PathRule(4, 4, 2, 15, seconds: 38, minusCount: 5),
    _PathRule(4, 4, 1, 9, seconds: 42, anyDirection: true),
    _PathRule(3, 4, 2, 15, seconds: 45, anyDirection: true, minusCount: 4),
  ];

  /// Numbers in a row.
  final int columns;

  /// The numbers in rows from the top. Some can be below zero.
  final List<int> numbers;

  /// Whether the path may also go up and left.
  final bool anyDirection;

  /// What the numbers on the path add up to.
  final int target;

  /// The one path that fits, as places in [numbers].
  final List<int> answer;

  /// Numbers in a column.
  int get rows => numbers.length ~/ columns;

  @override
  Puzzle get puzzle => Puzzle.path;

  /// Whether the path may go straight from place [from] to place [to].
  bool canStep(int from, int to) =>
      _steps(from, columns, rows, anyDirection).contains(to);

  /// What the numbers at [path] add up to.
  int totalOf(List<int> path) =>
      path.fold(0, (sum, place) => sum + numbers[place]);

  @override
  String describe() =>
      'path|$step|$columns×$rows|${numbers.join(' ')}|'
      '${anyDirection ? 'any' : 'right and down'}|$target|${answer.join(' ')}';

  static List<int> _steps(int from, int columns, int rows, bool anyDirection) {
    final (row, column) = (from ~/ columns, from % columns);
    return [
      if (column < columns - 1) from + 1,
      if (row < rows - 1) from + columns,
      if (anyDirection && column > 0) from - 1,
      if (anyDirection && row > 0) from - columns,
    ];
  }

  static List<List<int>> _allPaths(int columns, int rows, bool anyDirection) {
    final end = columns * rows - 1;
    final found = <List<int>>[];
    void walk(List<int> path) {
      if (path.last == end) {
        found.add([...path]);
        return;
      }
      for (final next in _steps(path.last, columns, rows, anyDirection)) {
        if (!path.contains(next)) walk([...path, next]);
      }
    }

    walk([0]);
    return found;
  }
}

class _PathRule {
  const new(
    this.columns,
    this.rows,
    this.smallest,
    this.largest, {
    required this.seconds,
    this.anyDirection = false,
    this.minusCount = 0,
  });

  final int columns;
  final int rows;
  final int smallest;
  final int largest;
  final int seconds;
  final bool anyDirection;

  /// How many numbers are below zero. The two corners never are.
  final int minusCount;

  List<int> numbers(SeededRandom random) {
    final count = columns * rows;
    final minus = random
        .shuffled([for (var i = 1; i < count - 1; i++) i])
        .take(minusCount)
        .toSet();
    return [
      for (var i = 0; i < count; i++)
        random.between(smallest, largest) * (minus.contains(i) ? -1 : 1),
    ];
  }
}
