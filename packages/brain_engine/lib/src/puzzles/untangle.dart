import 'dart:math';

import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// A place on a square board, from 0 to [UntangleQuestion.side] both ways.
typedef Spot = (int x, int y);

/// Drag stars until no lines between them cross.
class UntangleQuestion extends Question {
  /// Creates a question.
  const new({
    required super.step,
    required super.limitMs,
    required this.lines,
    required this.start,
    required this.answer,
  });

  /// Makes a random question at [step].
  ///
  /// It draws a picture without crossings first, and then moves its stars to
  /// a ring. So there is always an answer.
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    while (true) {
      final answer = rule.scatter(random);
      final lines = rule.join(answer, random);
      if (lines == null) continue;
      for (var i = 0; i < 30; i++) {
        final start = random.shuffled(_ring(rule.stars, random));
        final crossings = crossed(start, lines).length;
        if (crossings < rule.fewest || crossings > rule.most) continue;
        if (!lines.every((line) => _isClear(start, line, by: 40))) continue;
        return UntangleQuestion(
          step: step,
          limitMs: rule.seconds * 1000,
          lines: List.unmodifiable(lines),
          start: List.unmodifiable(start),
          answer: List.unmodifiable(answer),
        );
      }
    }
  }

  static const List<_UntangleRule> _rules = [
    _UntangleRule(4, 4, crossed: (2, 2), seconds: 14),
    _UntangleRule(5, 6, crossed: (2, 3), seconds: 18),
    _UntangleRule(6, 7, crossed: (3, 4), seconds: 22),
    _UntangleRule(6, 8, crossed: (4, 6), seconds: 26),
    _UntangleRule(7, 9, crossed: (5, 8), seconds: 32),
    _UntangleRule(7, 10, crossed: (6, 10), seconds: 36),
    _UntangleRule(8, 11, crossed: (7, 11), seconds: 42),
    _UntangleRule(8, 12, crossed: (8, 13), seconds: 46),
    _UntangleRule(9, 13, crossed: (9, 14), seconds: 52),
    _UntangleRule(9, 15, crossed: (11, 17), seconds: 60),
    _UntangleRule(10, 16, crossed: (12, 19), seconds: 68),
    _UntangleRule(11, 18, crossed: (14, 22), seconds: 80),
  ];

  /// How long and wide the board is.
  static const int side = 1000;

  /// The two stars that each line joins.
  final List<(int, int)> lines;

  /// Where each star is at first.
  final List<Spot> start;

  /// Places without any crossing.
  final List<Spot> answer;

  @override
  Puzzle get puzzle => Puzzle.untangle;

  /// The places in [lines] of all lines that cross or touch another one, with
  /// the stars at [spots].
  static Set<int> crossed(List<Spot> spots, List<(int, int)> lines) => {
    for (var i = 0; i < lines.length; i++)
      for (var j = i + 1; j < lines.length; j++)
        if (_meet(spots, lines[i], lines[j])) ...[i, j],
  };

  /// Whether no lines cross with the stars at [spots].
  bool isSolved(List<Spot> spots) => crossed(spots, lines).isEmpty;

  @override
  String describe() =>
      'untangle|$step|${[for (final (a, b) in lines) '$a-$b'].join(' ')}|'
      '${[for (final (x, y) in start) '$x,$y'].join(' ')}|'
      '${[for (final (x, y) in answer) '$x,$y'].join(' ')}';

  /// Places on an uneven ring, which starts anywhere. So even a few stars
  /// look different each time.
  static List<Spot> _ring(int count, SeededRandom random) {
    final first = random.between(0, 99);
    Spot at(int star) {
      final part = star + (first + random.between(-20, 20)) / 100;
      final radius = 440 - random.between(0, 700 ~/ count);
      final angle = 2 * pi * part / count;
      return (
        (side / 2 + radius * sin(angle)).round(),
        (side / 2 - radius * cos(angle)).round(),
      );
    }

    return [for (var star = 0; star < count; star++) at(star)];
  }
}

/// Above zero when a, b and c turn right, below when they turn left, and zero
/// when they are on one line.
int _turn(Spot a, Spot b, Spot c) =>
    (b.$1 - a.$1) * (c.$2 - a.$2) - (b.$2 - a.$2) * (c.$1 - a.$1);

/// Whether [spot], which is on the same line as a and b, is between them.
bool _isBetween(Spot spot, Spot a, Spot b) =>
    spot.$1 >= min(a.$1, b.$1) &&
    spot.$1 <= max(a.$1, b.$1) &&
    spot.$2 >= min(a.$2, b.$2) &&
    spot.$2 <= max(a.$2, b.$2);

/// Whether two lines have a point in common, other than a star they share.
bool _meet(List<Spot> spots, (int, int) one, (int, int) other) {
  final shared = [
    for (final end in [one.$1, one.$2])
      if (end == other.$1 || end == other.$2) end,
  ].firstOrNull;
  if (shared != null) {
    final hub = spots[shared];
    final a = spots[one.$1 == shared ? one.$2 : one.$1];
    final b = spots[other.$1 == shared ? other.$2 : other.$1];
    return _turn(hub, a, b) == 0 &&
        (_isBetween(a, hub, b) || _isBetween(b, hub, a));
  }
  final (a, b) = (spots[one.$1], spots[one.$2]);
  final (c, d) = (spots[other.$1], spots[other.$2]);
  final (aSide, bSide) = (_turn(c, d, a).sign, _turn(c, d, b).sign);
  final (cSide, dSide) = (_turn(a, b, c).sign, _turn(a, b, d).sign);
  if (aSide * bSide < 0 && cSide * dSide < 0) return true;
  return aSide == 0 && _isBetween(a, c, d) ||
      bSide == 0 && _isBetween(b, c, d) ||
      cSide == 0 && _isBetween(c, a, b) ||
      dSide == 0 && _isBetween(d, a, b);
}

/// Whether the [line] passes all other [spots] at least [by] away.
bool _isClear(List<Spot> spots, (int, int) line, {required int by}) {
  final (a, b) = (spots[line.$1], spots[line.$2]);
  final (dx, dy) = (b.$1 - a.$1, b.$2 - a.$2);
  final squared = dx * dx + dy * dy;
  for (var i = 0; i < spots.length; i++) {
    if (i == line.$1 || i == line.$2) continue;
    final spot = spots[i];
    final along = (spot.$1 - a.$1) * dx + (spot.$2 - a.$2) * dy;
    if (along < 0 || along > squared) continue;
    final away = _turn(a, b, spot);
    if (away * away < by * by * squared) return false;
  }
  return true;
}

class _UntangleRule {
  const new(
    this.stars,
    this.lines, {
    required this._crossed,
    required this.seconds,
  });

  final int stars;
  final int lines;
  final int seconds;

  /// The fewest and the most lines that cross another one at first.
  final (int, int) _crossed;

  int get fewest => _crossed.$1;
  int get most => _crossed.$2;

  static const _mostLinesAtStar = 5;

  /// Stars that are not too near to each other.
  List<Spot> scatter(SeededRandom random) {
    final apart = 1300 ~/ (stars - 1) + 60;
    while (true) {
      final spots = <Spot>[];
      for (var i = 0; i < 200 && spots.length < stars; i++) {
        final spot = (random.between(60, 940), random.between(60, 940));
        final isFree = spots.every((one) {
          final (dx, dy) = (one.$1 - spot.$1, one.$2 - spot.$2);
          return dx * dx + dy * dy >= apart * apart;
        });
        if (isFree) spots.add(spot);
      }
      if (spots.length == stars) return spots;
    }
  }

  /// Lines between [spots] that don't cross, with two or more at every star.
  /// Null when these spots have no room for them.
  List<(int, int)>? join(List<Spot> spots, SeededRandom random) {
    final joined = <(int, int)>[];
    final counts = List.filled(stars, 0);
    final pairs = random.shuffled([
      for (var a = 0; a < stars; a++)
        for (var b = a + 1; b < stars; b++) (a, b),
    ]);
    // Stars with few lines come first, so that none is left with one.
    for (final least in [1, 2, _mostLinesAtStar]) {
      for (final pair in pairs) {
        if (joined.length == lines) break;
        final (a, b) = pair;
        if (joined.contains(pair)) continue;
        if (min(counts[a], counts[b]) >= least) continue;
        if (max(counts[a], counts[b]) >= _mostLinesAtStar) continue;
        if (joined.any((one) => _meet(spots, one, pair))) continue;
        if (!_isClear(spots, pair, by: 50)) continue;
        joined.add(pair);
        counts[a]++;
        counts[b]++;
      }
    }
    if (joined.length < lines || counts.any((count) => count < 2)) return null;
    return joined;
  }
}
