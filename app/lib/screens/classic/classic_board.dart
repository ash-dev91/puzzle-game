import 'package:brain_crown/drawing/classic/clocks_view.dart';
import 'package:brain_crown/drawing/classic/stars_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/screens/classic/calculation_boards.dart';
import 'package:brain_crown/screens/classic/logic_boards.dart';
import 'package:brain_crown/screens/classic/memory_boards.dart';
import 'package:brain_crown/screens/classic/visual_boards.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a question and takes the answer.
class ClassicBoard extends StatelessWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final ClassicTask task;
  final RoundClock clock;

  /// Some boards also know the place on the screen that the player looks at.
  final void Function(bool right, [Offset? at]) onAnswer;

  /// Whether the board of [exercise] stays from question to question, because
  /// it has a number pad that stands still.
  static bool staysFor(Exercise exercise) =>
      exercise == Exercise.sums || exercise == Exercise.clocks;

  /// How long the answer to [task] stays on screen, in milliseconds.
  static int feedbackMs(ClassicTask task, {required bool right}) =>
      switch (task) {
        BallsTask() => right ? 850 : 1600,
        final StarsTask task => StarsView.countMs(task) + (right ? 250 : 900),
        WindowsTask() => right ? 850 : 1700,
        final ShapesTask task => right ? 700 : 1300 + 70 * task.sequence.length,
        SumTask() => right ? 420 : 1300,
        ClocksTask() => ClocksView.sweepMs + (right ? 250 : 1100),
        // The spider needs time for its way.
        final WebTask task => WebView.runMs(task) + (right ? 300 : 900),
        SliderTask() => right ? 950 : 1500,
        _ => throw ArgumentError.value(task, 'task'),
      };

  @override
  Widget build(BuildContext context) => switch (task) {
    final BallsTask task => BallsBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final StarsTask task => StarsBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final WindowsTask task => WindowsBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final ShapesTask task => ShapesBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final SumTask task => SumsBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final ClocksTask task => ClocksBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final WebTask task => WebBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final SliderTask task => SliderBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    _ => throw ArgumentError.value(task, 'task'),
  };
}
