import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Some windows of a house light up and go dark. Which ones were lit?
class WindowsTask extends ClassicTask {
  /// Creates a question for a house of [side] by [side] windows.
  const new({
    required super.step,
    required this.side,
    required this.lit,
    required this.holdMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (side, count, holdMs) = _rules[step - 1];
    final places = random.shuffled([for (var i = 0; i < side * side; i++) i]);
    return WindowsTask(
      step: step,
      side: side,
      lit: places.sublist(0, count),
      holdMs: holdMs,
    );
  }

  /// The windows on each side of the house, how many are lit, and how long
  /// all of them stay lit.
  static const List<(int, int, int)> _rules = [
    (3, 3, 900),
    (3, 3, 650),
    (3, 4, 900),
    (3, 4, 650),
    (4, 5, 1000),
    (4, 5, 750),
    (4, 6, 1000),
    (4, 7, 1000),
    (5, 7, 1200),
    (5, 7, 900),
    (5, 8, 1100),
    (5, 9, 1200),
  ];

  /// How long the house is dark at first.
  static const int darkMs = 250;

  /// The time between two lamps.
  static const int lampMs = 110;

  /// How many windows are next to each other and above each other.
  final int side;

  /// The lit windows in the order they light up. Window 0 is at the top left,
  /// and window 1 is to its right.
  final List<int> lit;

  /// How long all of them stay lit.
  final int holdMs;

  /// When the lamp at [place] in [lit] goes on.
  static int lampAt(int place) => darkMs + lampMs * place;

  @override
  Exercise get exercise => Exercise.windows;

  @override
  int get showMs => lampAt(lit.length - 1) + holdMs;

  @override
  String describe() => 'windows|$step|$side|${([...lit]..sort()).join(' ')}';
}
