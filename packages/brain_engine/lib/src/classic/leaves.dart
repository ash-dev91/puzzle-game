import 'dart:math';

import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:meta/meta.dart';

/// The kinds of leaves. Each has its own shape and colour.
enum LeafKind {
  /// Red, with pointed fingers.
  maple,

  /// Brown, with round bays.
  oak,

  /// Green, and a plain oval.
  beech,

  /// Yellow, like a fan.
  ginkgo,
}

/// Leaves of different kinds fall. Which kind fell most?
class LeavesTask extends ClassicTask {
  /// Creates a question.
  const new({required super.step, required this.kinds, required this.leaves});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (count, least, most, gap, everyMs, fallMs) = _rules[step - 1];
    final [winner, ...others] = random
        .shuffled(LeafKind.values)
        .take(count)
        .toList();
    final wins = random.between(least, most);
    final counts = {
      winner: wins,
      // One of the others always comes as close as it may.
      for (final (place, kind) in others.indexed)
        kind: place == 0
            ? wins - gap
            : random.between(max(1, wins - gap - 2), wins - gap),
    };
    final falling = random.shuffled([
      for (final MapEntry(key: kind, value: count) in counts.entries)
        for (var i = 0; i < count; i++) kind,
    ]);
    // Every lane is used once before one comes again.
    final lanes = <int>[];
    while (lanes.length < falling.length) {
      lanes.addAll(random.shuffled([for (var i = 0; i < _lanes; i++) i]));
    }
    return LeavesTask(
      step: step,
      kinds: [
        for (final kind in LeafKind.values)
          if (counts.containsKey(kind)) kind,
      ],
      leaves: [
        for (final (place, kind) in falling.indexed)
          FallingLeaf(
            kind: kind,
            x:
                (1000 * lanes[place] + 500 + random.between(-250, 250)) ~/
                _lanes,
            startMs: place * everyMs,
            fallMs: fallMs * random.between(90, 110) ~/ 100,
            swing: random.between(40, 80) * (random.coin() ? 1 : -1),
          ),
      ],
    );
  }

  static const int _lanes = 6;

  /// How many kinds there are, the fewest and the most leaves of the winner,
  /// how many more it has than the next kind, the time between two leaves, and
  /// how long each one falls.
  static const List<(int, int, int, int, int, int)> _rules = [
    (2, 4, 6, 3, 270, 2000),
    (2, 5, 7, 2, 250, 1900),
    (3, 4, 6, 3, 230, 1900),
    (3, 5, 7, 2, 220, 1800),
    (3, 6, 8, 2, 190, 1700),
    (3, 5, 8, 1, 200, 1700),
    (4, 5, 7, 2, 170, 1600),
    (4, 6, 8, 2, 160, 1600),
    (4, 5, 7, 1, 170, 1500),
    (4, 6, 8, 1, 150, 1500),
    (4, 7, 9, 1, 140, 1400),
    (4, 8, 10, 1, 130, 1400),
  ];

  /// The kinds to choose from, always in the same order.
  final List<LeafKind> kinds;

  /// The leaves in the order they fall.
  final List<FallingLeaf> leaves;

  /// How many leaves of [kind] fall.
  int countOf(LeafKind kind) =>
      leaves.where((leaf) => leaf.kind == kind).length;

  /// The kind that falls most.
  LeafKind get answer =>
      kinds.reduce((a, b) => countOf(a) > countOf(b) ? a : b);

  @override
  Exercise get exercise => Exercise.leaves;

  @override
  int get showMs =>
      leaves.map((leaf) => leaf.startMs + leaf.fallMs).reduce(max);

  @override
  String describe() => 'leaves|$step|${leaves.join(' ')}|${answer.name}';
}

/// One leaf on its way down.
@immutable
class FallingLeaf {
  /// Creates a leaf.
  const new({
    required this.kind,
    required this.x,
    required this.startMs,
    required this.fallMs,
    required this.swing,
  });

  /// What it looks like.
  final LeafKind kind;

  /// From the left, in thousandths of the picture.
  final int x;

  /// When it appears at the top.
  final int startMs;

  /// How long it takes to the ground.
  final int fallMs;

  /// How far it swings to both sides, in thousandths of the picture. Below
  /// zero it swings to the left first.
  final int swing;

  @override
  String toString() => '${kind.name}/$x/$startMs/$fallMs/$swing';
}
