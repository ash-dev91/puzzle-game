import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Turn pieces of wire until the battery lights every lamp.
///
/// A piece is a number with a bit for each side that its wire reaches: 1 for
/// the top, 2 for the right, 4 for the bottom and 8 for the left.
class LampsQuestion extends Question {
  /// Creates a question. [start] and [answer] are in rows from the top.
  const new({
    required super.step,
    required super.limitMs,
    required this.columns,
    required this.battery,
    required this.start,
    required this.answer,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    final count = rule.columns * rule.rows;
    final battery = rule.rows ~/ 2 * rule.columns + rule.columns ~/ 2;
    while (true) {
      final answer = rule.connect(battery, random);
      if (answer == null) continue;
      final wrong = random
          .shuffled([for (var i = 0; i < count; i++) i])
          .take(rule.turned)
          .toSet();
      final start = [
        for (final (place, piece) in answer.indexed)
          if (wrong.contains(place))
            random.pick([
              for (var turns = 1; turns < 4; turns++)
                if (turned(piece, turns) != piece) turned(piece, turns),
            ])
          else
            piece,
      ];
      // The turned pieces can happen to light every lamp in another way.
      if (_allLit(start, rule.columns, battery)) continue;
      return LampsQuestion(
        step: step,
        limitMs: rule.seconds * 1000,
        columns: rule.columns,
        battery: battery,
        start: List.unmodifiable(start),
        answer: List.unmodifiable(answer),
      );
    }
  }

  static const List<_LampsRule> _rules = [
    _LampsRule(3, 3, turned: 3, seconds: 16),
    _LampsRule(3, 3, turned: 5, seconds: 20),
    _LampsRule(3, 4, turned: 6, seconds: 25),
    _LampsRule(3, 4, turned: 9, seconds: 31),
    _LampsRule(4, 4, turned: 10, seconds: 36),
    _LampsRule(4, 4, turned: 14, seconds: 42),
    _LampsRule(4, 5, turned: 15, seconds: 47),
    _LampsRule(4, 5, turned: 19, seconds: 52),
    _LampsRule(5, 5, turned: 20, seconds: 58),
    _LampsRule(5, 5, turned: 25, seconds: 66),
    _LampsRule(5, 6, turned: 27, seconds: 74),
    _LampsRule(5, 6, turned: 30, seconds: 80),
  ];

  /// Pieces in a row.
  final int columns;

  /// The place of the battery.
  final int battery;

  /// The pieces at first.
  final List<int> start;

  /// The pieces when every lamp is lit.
  final List<int> answer;

  /// Pieces in a column.
  int get rows => start.length ~/ columns;

  @override
  Puzzle get puzzle => Puzzle.lamps;

  /// Whether [piece] ends in a lamp, because its wire reaches only one side.
  static bool isEnd(int piece) => piece & (piece - 1) == 0;

  /// The [piece] after a number of quarter [turns] to the right.
  static int turned(int piece, int turns) {
    final by = turns % 4;
    return (piece << by | piece >> (4 - by)) & 15;
  }

  /// The places that get power from the battery, nearest first.
  static Set<int> lit(List<int> pieces, int columns, int battery) {
    final found = [battery];
    final seen = {battery};
    for (var i = 0; i < found.length; i++) {
      final place = found[i];
      for (var side = 0; side < 4; side++) {
        if (pieces[place] & 1 << side == 0) continue;
        final next = _beside(place, side, columns, pieces.length);
        if (next == null || pieces[next] & 1 << (side + 2) % 4 == 0) continue;
        if (seen.add(next)) found.add(next);
      }
    }
    return seen;
  }

  /// Whether every lamp among the [pieces] has power. A spare wire may stay
  /// dark.
  bool isSolved(List<int> pieces) => _allLit(pieces, columns, battery);

  static bool _allLit(List<int> pieces, int columns, int battery) {
    final powered = lit(pieces, columns, battery);
    return pieces.indexed.every((one) {
      final (place, piece) = one;
      return powered.contains(place) || !isEnd(piece);
    });
  }

  @override
  String describe() =>
      'lamps|$step|$columns×$rows|$battery|${start.join(' ')}|'
      '${answer.join(' ')}';
}

/// The place next to [place] on a [side], or null at the edge.
int? _beside(int place, int side, int columns, int count) => switch (side) {
  0 when place >= columns => place - columns,
  1 when place % columns < columns - 1 => place + 1,
  2 when place + columns < count => place + columns,
  3 when place % columns > 0 => place - 1,
  _ => null,
};

class _LampsRule {
  const new(
    this.columns,
    this.rows, {
    required this.turned,
    required this.seconds,
  });

  final int columns;
  final int rows;

  /// How many pieces start turned the wrong way.
  final int turned;
  final int seconds;

  /// Grows wires from the [battery] to every place, without loops. A piece
  /// never reaches all four sides, because turning it would do nothing. Null
  /// when a place can't be reached that way.
  List<int>? connect(int battery, SeededRandom random) {
    final count = columns * rows;
    final pieces = List.filled(count, 0);
    final reached = {battery};
    while (reached.length < count) {
      final ways = [
        for (final from in reached)
          if (_sides(pieces[from]) < 3)
            for (var side = 0; side < 4; side++)
              if (_beside(from, side, columns, count) case final to?
                  when !reached.contains(to))
                (from, side, to),
      ];
      if (ways.isEmpty) return null;
      final (from, side, to) = random.pick(ways);
      pieces[from] |= 1 << side;
      pieces[to] |= 1 << (side + 2) % 4;
      reached.add(to);
    }
    return pieces;
  }

  static int _sides(int piece) =>
      [1, 2, 4, 8].where((side) => piece & side != 0).length;
}
