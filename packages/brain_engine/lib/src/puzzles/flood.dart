import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/puzzles/tint.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Turn the whole board into one colour.
///
/// The colour spreads from the top left corner. Each move gives that patch a
/// new colour, and it then takes in every neighbour of the same colour.
class FloodQuestion extends Question {
  /// Creates a question. [start] holds the tiles in rows from the top.
  const new({
    required super.step,
    required super.limitMs,
    required this.side,
    required this.tints,
    required this.start,
    required this.answer,
    required this.moves,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    while (true) {
      final tints = random.shuffled(Tint.values).take(rule.tints).toList()
        ..sort((a, b) => a.index - b.index);
      final start = [
        for (var i = 0; i < rule.side * rule.side; i++) random.pick(tints),
      ];
      final answer = _shortest(start, rule.side, rule.least);
      if (answer == null) continue;
      return FloodQuestion(
        step: step,
        limitMs: rule.seconds * 1000,
        side: rule.side,
        tints: List.unmodifiable(tints),
        start: List.unmodifiable(start),
        answer: List.unmodifiable(answer),
        moves: rule.least + rule.spare,
      );
    }
  }

  static const List<_FloodRule> _rules = [
    _FloodRule(3, tints: 3, least: 3, spare: 2, seconds: 14),
    _FloodRule(4, tints: 3, least: 4, spare: 2, seconds: 18),
    _FloodRule(4, tints: 3, least: 4, spare: 1, seconds: 18),
    _FloodRule(4, tints: 4, least: 5, spare: 2, seconds: 22),
    _FloodRule(5, tints: 4, least: 6, spare: 2, seconds: 28),
    _FloodRule(5, tints: 4, least: 6, spare: 1, seconds: 30),
    _FloodRule(5, tints: 4, least: 7, spare: 1, seconds: 34),
    _FloodRule(6, tints: 4, least: 7, spare: 1, seconds: 38),
    _FloodRule(6, tints: 4, least: 8, spare: 1, seconds: 44),
    _FloodRule(6, tints: 5, least: 8, spare: 1, seconds: 48),
    _FloodRule(6, tints: 5, least: 9, spare: 1, seconds: 54),
    _FloodRule(6, tints: 5, least: 9, spare: 0, seconds: 60),
  ];

  /// Tiles in a row, and in a column.
  final int side;

  /// The colours on the board.
  final List<Tint> tints;

  /// The colour of each tile, row by row.
  final List<Tint> start;

  /// The fewest moves that fill the board, in order.
  final List<Tint> answer;

  /// How many moves the player may use.
  final int moves;

  @override
  Puzzle get puzzle => Puzzle.flood;

  /// Whether all [tiles] have one colour.
  static bool isSolved(List<Tint> tiles) =>
      tiles.every((tile) => tile == tiles.first);

  /// The places of the patch that spreads from the corner.
  static Set<int> patch(List<Tint> tiles, int side) =>
      _patchAt(0, tiles, side).toSet();

  /// The [tiles] after the patch in the corner takes the colour [tint].
  static List<Tint> filled(List<Tint> tiles, int side, Tint tint) {
    final result = [...tiles];
    for (final place in _patchAt(0, tiles, side)) {
      result[place] = tint;
    }
    return result;
  }

  @override
  String describe() =>
      'flood|$step|$side|${start.map((one) => one.name).join(' ')}|'
      '${answer.map((one) => one.name).join(' ')}|$moves';
}

Iterable<int> _beside(int place, int side) => [
  if (place % side > 0) place - 1,
  if (place % side < side - 1) place + 1,
  if (place >= side) place - side,
  if (place < side * (side - 1)) place + side,
];

/// The places joined to [from] by its colour.
List<int> _patchAt(int from, List<Tint> tiles, int side) {
  final seen = {from};
  final found = [from];
  for (var i = 0; i < found.length; i++) {
    for (final next in _beside(found[i], side)) {
      if (tiles[next] == tiles[from] && seen.add(next)) found.add(next);
    }
  }
  return found;
}

/// The fewest moves that fill the board, or null when that isn't exactly
/// [wanted].
///
/// It joins the tiles into patches first. A set of patches is one number, with
/// a bit for each patch, and the search goes one move at a time.
List<Tint>? _shortest(List<Tint> tiles, int side, int wanted) {
  final patchOf = List.filled(tiles.length, -1);
  final tints = <Tint>[];
  for (var place = 0; place < tiles.length; place++) {
    if (patchOf[place] >= 0) continue;
    for (final one in _patchAt(place, tiles, side)) {
      patchOf[one] = tints.length;
    }
    tints.add(tiles[place]);
  }
  final besides = List.filled(tints.length, 0);
  for (var place = 0; place < tiles.length; place++) {
    for (final next in _beside(place, side)) {
      besides[patchOf[place]] |= 1 << patchOf[next];
    }
  }
  final all = (1 << tints.length) - 1;
  // The filled patches, the ones that they touch, and the moves so far.
  var edge = [(1, besides.first, const <Tint>[])];
  final seen = {1};
  for (var move = 1; move <= wanted; move++) {
    final next = <(int, int, List<Tint>)>[];
    for (final (filled, touched, moves) in edge) {
      for (final tint in {...tiles}) {
        var (nowFilled, nowTouched) = (filled, touched);
        for (var patch = 0; patch < tints.length; patch++) {
          final isNew = touched & ~filled & 1 << patch != 0;
          if (!isNew || tints[patch] != tint) continue;
          nowFilled |= 1 << patch;
          nowTouched |= besides[patch];
        }
        if (nowFilled == all) return move == wanted ? [...moves, tint] : null;
        if (seen.add(nowFilled)) {
          next.add((nowFilled, nowTouched, [...moves, tint]));
        }
      }
    }
    edge = next;
  }
  return null;
}

class _FloodRule {
  const new(
    this.side, {
    required this.tints,
    required this.least,
    required this.spare,
    required this.seconds,
  });

  final int side;
  final int tints;

  /// The fewest moves that fill the board.
  final int least;
  final int spare;
  final int seconds;
}
