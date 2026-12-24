import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// The pictures that get scrambled.
enum Scene {
  /// A hot-air balloon over hills.
  balloon,

  /// A boat at night.
  boat,

  /// A rocket among planets.
  rocket,

  /// A fish under water.
  fish,

  /// A house and a tree.
  house,

  /// A cactus at sunset.
  desert,
}

/// Rebuild a scrambled picture by swapping its pieces.
class PictureQuestion extends Question {
  /// Creates a question. [start] holds the piece at each place, row by row.
  /// Piece 0 belongs at place 0, and so on.
  const new({
    required super.step,
    required super.limitMs,
    required this.scene,
    required this.columns,
    required this.start,
    required this.neighboursOnly,
    required this.leastSwaps,
    required this.swaps,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final rule = _rules[step - 1];
    final scene = random.pick(Scene.values);
    return PictureQuestion(
      step: step,
      limitMs: rule.seconds * 1000,
      scene: scene,
      columns: rule.columns,
      start: List.unmodifiable(rule.scramble(random)),
      neighboursOnly: rule.neighboursOnly,
      leastSwaps: rule.swaps,
      swaps: rule.swaps + rule.spare,
    );
  }

  /// A wrong swap costs two: the swap itself, and another to undo it. One
  /// spare swap would never help, because every swap turns an odd number of
  /// swaps to go into an even one.
  static const List<_PictureRule> _rules = [
    _PictureRule(2, 2, swaps: 2, spare: 2, seconds: 12),
    _PictureRule(2, 3, swaps: 2, spare: 2, seconds: 12),
    _PictureRule(2, 3, swaps: 3, spare: 2, seconds: 15),
    _PictureRule(3, 3, swaps: 3, spare: 2, seconds: 18),
    _PictureRule(3, 3, swaps: 4, spare: 2, seconds: 20),
    _PictureRule(3, 3, swaps: 5, spare: 2, seconds: 24),
    _PictureRule(2, 3, swaps: 3, spare: 2, seconds: 22, neighboursOnly: true),
    _PictureRule(3, 3, swaps: 3, spare: 2, seconds: 24, neighboursOnly: true),
    _PictureRule(3, 3, swaps: 4, spare: 2, seconds: 30, neighboursOnly: true),
    _PictureRule(3, 3, swaps: 4, spare: 0, seconds: 32, neighboursOnly: true),
    _PictureRule(3, 3, swaps: 5, spare: 0, seconds: 40, neighboursOnly: true),
    _PictureRule(3, 3, swaps: 6, spare: 0, seconds: 48, neighboursOnly: true),
  ];

  /// The picture to rebuild.
  final Scene scene;

  /// Pieces in a row.
  final int columns;

  /// The piece at each place, row by row.
  final List<int> start;

  /// Whether only pieces that share a side can swap.
  final bool neighboursOnly;

  /// The fewest swaps that rebuild the picture.
  final int leastSwaps;

  /// How many swaps the player may use.
  final int swaps;

  /// Pieces in a column.
  int get rows => start.length ~/ columns;

  @override
  Puzzle get puzzle => Puzzle.picture;

  @override
  Scene get subject => scene;

  /// Whether the pieces at places [a] and [b] can swap.
  bool canSwap(int a, int b) =>
      a != b && (!neighboursOnly || _areNeighbours(a, b, columns));

  /// Whether every piece is in its place.
  static bool isSolved(List<int> pieces) =>
      pieces.indexed.every((one) => one.$1 == one.$2);

  /// The [pieces] after the ones at places [a] and [b] swap.
  static List<int> swapped(List<int> pieces, int a, int b) => [...pieces]
    ..[a] = pieces[b]
    ..[b] = pieces[a];

  @override
  String describe() =>
      'picture|$step|${scene.name}|$columns×$rows|${start.join(' ')}|'
      '${neighboursOnly ? 'neighbours' : 'any'}|$leastSwaps of $swaps';
}

bool _areNeighbours(int a, int b, int columns) =>
    a ~/ columns == b ~/ columns && (a - b).abs() == 1 ||
    (a - b).abs() == columns;

class _PictureRule {
  const new(
    this.columns,
    this.rows, {
    required this.swaps,
    required this.spare,
    required this.seconds,
    this.neighboursOnly = false,
  });

  final int columns;
  final int rows;
  final int swaps;
  final int spare;
  final int seconds;
  final bool neighboursOnly;

  int get _count => columns * rows;

  /// The swaps this rule allows.
  List<(int, int)> get _pairs => [
    for (var a = 0; a < _count; a++)
      for (var b = a + 1; b < _count; b++)
        if (!neighboursOnly || _areNeighbours(a, b, columns)) (a, b),
  ];

  /// Pieces that need exactly [swaps] swaps.
  List<int> scramble(SeededRandom random) {
    while (true) {
      var pieces = [for (var i = 0; i < _count; i++) i];
      for (var i = 0; i < swaps; i++) {
        final (a, b) = random.pick(_pairs);
        pieces = PictureQuestion.swapped(pieces, a, b);
      }
      if (_leastSwaps(pieces) == swaps) return pieces;
    }
  }

  int _leastSwaps(List<int> pieces) =>
      neighboursOnly ? _leastNeighbourSwaps(pieces) : _count - _loops(pieces);

  /// With free swaps, every loop of pieces that sit in each other's places
  /// takes one swap less than its length.
  static int _loops(List<int> pieces) {
    final seen = <int>{};
    var loops = 0;
    for (var place = 0; place < pieces.length; place++) {
      if (seen.contains(place)) continue;
      loops++;
      for (var at = place; seen.add(at); at = pieces[at]) {}
    }
    return loops;
  }

  /// Searches from the scrambled and the finished picture until they meet.
  int _leastNeighbourSwaps(List<int> pieces) {
    String name(List<int> pieces) => pieces.join(' ');
    var near = {name(pieces): pieces};
    final finished = [...pieces]..sort();
    var far = {name(finished): finished};
    final (seenNear, seenFar) = ({...near.keys}, {...far.keys});
    for (var swaps = 0; ; swaps++) {
      if (near.keys.any(far.containsKey)) return swaps;
      final seen = swaps.isEven ? seenNear : seenFar;
      final next = {
        for (final one in (swaps.isEven ? near : far).values)
          for (final (a, b) in _pairs)
            if (PictureQuestion.swapped(one, a, b) case final moved
                when seen.add(name(moved)))
              name(moved): moved,
      };
      swaps.isEven ? near = next : far = next;
    }
  }
}
