import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/puzzles/tint.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Sort candies until every jar holds one colour.
///
/// Only the top candies of a jar can move, all of the same colour together.
/// They go into an empty jar or onto the same colour, as far as they fit.
class CandyQuestion extends Question {
  /// Creates a question. Each jar in [start] goes from bottom to top.
  const new({
    required super.step,
    required super.limitMs,
    required this.height,
    required this.start,
    required this.answer,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    final (fewest, most) = rule.moves;
    while (true) {
      final candies = random.shuffled([
        for (final tint in random.shuffled(Tint.values).take(rule.tints))
          for (var i = 0; i < rule.height; i++) tint,
      ]);
      final start = [
        for (var jar = 0; jar < rule.tints; jar++)
          List<Tint>.unmodifiable(
            candies.sublist(jar * rule.height, (jar + 1) * rule.height),
          ),
        for (var jar = 0; jar < rule.empty; jar++) const <Tint>[],
      ];
      // A jar that is already sorted would make the question easier.
      if (start.any((jar) => jar.isNotEmpty && _runs(jar) == 1)) continue;
      final answer = _shortest(start, rule.height, most);
      if (answer == null || answer.length < fewest) continue;
      return CandyQuestion(
        step: step,
        limitMs: rule.seconds * 1000,
        height: rule.height,
        start: List.unmodifiable(start),
        answer: List.unmodifiable(answer),
      );
    }
  }

  static const List<_CandyRule> _rules = [
    _CandyRule(2, height: 3, empty: 1, moves: (3, 4), seconds: 14),
    _CandyRule(2, height: 4, empty: 1, moves: (4, 7), seconds: 18),
    _CandyRule(3, height: 3, empty: 2, moves: (5, 7), seconds: 22),
    _CandyRule(3, height: 4, empty: 2, moves: (6, 8), seconds: 26),
    _CandyRule(3, height: 4, empty: 1, moves: (7, 10), seconds: 30),
    _CandyRule(4, height: 3, empty: 1, moves: (7, 10), seconds: 34),
    _CandyRule(4, height: 4, empty: 2, moves: (9, 11), seconds: 40),
    _CandyRule(4, height: 4, empty: 1, moves: (9, 13), seconds: 46),
    _CandyRule(5, height: 4, empty: 2, moves: (12, 13), seconds: 52),
    _CandyRule(5, height: 4, empty: 2, moves: (14, 16), seconds: 60),
    _CandyRule(6, height: 4, empty: 2, moves: (15, 16), seconds: 68),
    _CandyRule(6, height: 4, empty: 2, moves: (17, 19), seconds: 76),
  ];

  /// How many candies a jar holds.
  final int height;

  /// The candies in each jar, from bottom to top.
  final List<List<Tint>> start;

  /// The fewest moves that sort the candies, each from a jar to a jar.
  final List<(int, int)> answer;

  @override
  Puzzle get puzzle => Puzzle.candy;

  /// Whether every jar is empty, or full of one colour.
  bool isSolved(List<List<Tint>> jars) => jars.every(
    (jar) => jar.isEmpty || jar.length == height && _runs(jar) == 1,
  );

  /// How many candies go from one jar to another. Zero when none can.
  int moveCount(List<List<Tint>> jars, int from, int to) =>
      _moveCount(jars, from, to, height);

  /// The [jars] after the top candies of one go to another.
  List<List<Tint>> moved(List<List<Tint>> jars, int from, int to) =>
      _moved(jars, from, to, height);

  @override
  String describe() =>
      'candy|$step|$height|'
      '${start.map((jar) => jar.map((one) => one.name).join(' ')).join(',')}|'
      '${[for (final (from, to) in answer) '$from-$to'].join(' ')}';
}

/// How many blocks of one colour a [jar] has.
int _runs(List<Tint> jar) => [
  for (var i = 0; i < jar.length; i++)
    if (i == 0 || jar[i] != jar[i - 1]) i,
].length;

int _moveCount(List<List<Tint>> jars, int from, int to, int height) {
  final (source, target) = (jars[from], jars[to]);
  if (from == to || source.isEmpty || target.length == height) return 0;
  final top = source.last;
  if (target.isNotEmpty && target.last != top) return 0;
  var count = 0;
  while (count < source.length &&
      count < height - target.length &&
      source[source.length - 1 - count] == top) {
    count++;
  }
  return count;
}

List<List<Tint>> _moved(List<List<Tint>> jars, int from, int to, int height) {
  final count = _moveCount(jars, from, to, height);
  final left = jars[from].length - count;
  return [...jars]
    ..[from] = jars[from].sublist(0, left)
    ..[to] = [...jars[to], ...jars[from].sublist(left)];
}

/// The most positions a search looks at, so that a phone never waits long.
const _mostTries = 6000;

/// The fewest moves that sort the [jars], or null when that takes more than
/// [most] moves or a long search.
///
/// A move joins two blocks of one colour at best. So the blocks that are still
/// too many tell how many moves are left at least, and the search follows the
/// positions with the lowest total first.
List<(int, int)>? _shortest(List<List<Tint>> jars, int height, int most) {
  int left(List<List<Tint>> jars) =>
      jars.fold(0, (sum, jar) => sum + _runs(jar)) -
      {for (final jar in jars) ...jar}.length;
  // The order of the jars makes no difference.
  String name(List<List<Tint>> jars) => ([
    for (final jar in jars) jar.map((one) => one.index).join(),
  ]..sort()).join(',');

  final waiting = [
    for (var total = 0; total <= most; total++)
      <(List<List<Tint>>, List<(int, int)>)>[],
  ];
  final first = left(jars);
  if (first > most) return null;
  waiting[first].add((jars, const []));
  final done = <String>{};
  for (var total = first; total <= most; total++) {
    while (waiting[total].isNotEmpty) {
      final (now, moves) = waiting[total].removeLast();
      if (!done.add(name(now))) continue;
      if (done.length > _mostTries) return null;
      if (left(now) == 0) return moves;
      for (var from = 0; from < now.length; from++) {
        for (var to = 0; to < now.length; to++) {
          if (_moveCount(now, from, to, height) == 0) continue;
          final next = _moved(now, from, to, height);
          final nextTotal = moves.length + 1 + left(next);
          if (nextTotal > most || done.contains(name(next))) continue;
          waiting[nextTotal].add((next, [...moves, (from, to)]));
        }
      }
    }
  }
  return null;
}

class _CandyRule {
  const new(
    this.tints, {
    required this.height,
    required this.empty,
    required this.moves,
    required this.seconds,
  });

  final int tints;
  final int height;

  /// Empty jars.
  final int empty;

  /// The fewest and the most moves that the shortest answer may take.
  final (int, int) moves;
  final int seconds;
}
