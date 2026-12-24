import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/puzzles/tint.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// A stack of coloured boxes shows and tumbles down. Build it again, from the
/// bottom up and from left to right.
class BoxesTask extends ClassicTask {
  /// Creates a question.
  const new({
    required super.step,
    required this.rows,
    required this.boxes,
    required this.colours,
    required this.lookMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (rows, colourCount, lookMs) = _rules[step - 1];
    final used = {...random.shuffled(Tint.values).take(colourCount)};
    final count = rows.reduce((a, b) => a + b);
    late List<Tint> boxes;
    do {
      // Every colour comes about as often as the others.
      boxes = random
          .shuffled([
            for (var i = 0; i < count; i += used.length)
              ...random.shuffled(used),
          ])
          .take(count)
          .toList();
    } while (_hasRun(boxes));
    return BoxesTask(
      step: step,
      rows: rows,
      boxes: boxes,
      colours: [
        for (final tint in Tint.values)
          if (used.contains(tint)) tint,
      ],
      lookMs: lookMs,
    );
  }

  /// Whether the same colour comes three times in a row, which is too easy.
  static bool _hasRun(List<Tint> boxes) {
    for (var i = 2; i < boxes.length; i++) {
      if (boxes[i] == boxes[i - 1] && boxes[i] == boxes[i - 2]) return true;
    }
    return false;
  }

  /// How many boxes stand in each row from the bottom up, how many colours
  /// there are, and how long the stack stands.
  static const List<(List<int>, int, int)> _rules = [
    ([2, 1], 3, 1300),
    ([2, 2], 3, 1600),
    ([2, 2], 4, 1500),
    ([3, 2], 4, 1900),
    ([3, 2], 5, 1900),
    ([3, 2, 1], 4, 2300),
    ([3, 2, 1], 5, 2200),
    ([3, 3, 1], 5, 2600),
    ([4, 3], 6, 2600),
    ([4, 3, 1], 5, 3000),
    ([4, 3, 1], 6, 2800),
    ([4, 3, 2], 6, 3200),
  ];

  /// How long the boxes take to tumble out of sight.
  static const int tumbleMs = 520;

  /// How many boxes stand in each row, from the bottom up.
  final List<int> rows;

  /// The colours of the boxes, from the bottom up and from left to right.
  final List<Tint> boxes;

  /// The colours to choose from, always in the same order.
  final List<Tint> colours;

  /// How long the stack stands.
  final int lookMs;

  @override
  Exercise get exercise => Exercise.boxes;

  @override
  int get showMs => lookMs + tumbleMs;

  @override
  String describe() =>
      'boxes|$step|${rows.join('-')}|'
      '${boxes.map((tint) => tint.name).join(' ')}|$lookMs';
}
