import 'package:brain_crown/drawing/classic/clocks_view.dart';
import 'package:brain_crown/drawing/classic/leaves_view.dart';
import 'package:brain_crown/drawing/classic/stars_view.dart';
import 'package:brain_crown/drawing/classic/train_view.dart';
import 'package:brain_crown/drawing/classic/web_view.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/screens/classic/calculation_boards.dart';
import 'package:brain_crown/screens/classic/logic_boards.dart';
import 'package:brain_crown/screens/classic/memory_boards.dart';
import 'package:brain_crown/screens/classic/typed_board.dart';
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
  static bool staysFor(Exercise exercise) => switch (exercise) {
    Exercise.sums ||
    Exercise.clocks ||
    Exercise.train ||
    Exercise.phone => true,
    _ => false,
  };

  /// How long the answer to [task] stays on screen, in milliseconds.
  static int feedbackMs(ClassicTask task, {required bool right}) =>
      switch (task) {
        BallsTask() => right ? 850 : 1600,
        final StarsTask task => StarsView.countMs(task) + (right ? 250 : 900),
        final LeavesTask task => LeavesView.countMs(task) + (right ? 300 : 900),
        SpotTask() => right ? 850 : 1700,
        WindowsTask() => right ? 850 : 1700,
        final ShapesTask task => right ? 700 : 1300 + 70 * task.sequence.length,
        PhoneTask() => right ? 650 : 1900,
        final BoxesTask task => right ? 850 : 1500 + 90 * task.boxes.length,
        SumTask() => right ? 420 : 1300,
        ClocksTask() => ClocksView.sweepMs + (right ? 250 : 1100),
        AliensTask() => right ? 650 : 1700,
        TrainTask() => right ? 900 : 2300,
        // The spider needs time for its way.
        final WebTask task => WebView.runMs(task) + (right ? 300 : 900),
        SliderTask() => right ? 950 : 1500,
        WeightsTask() => right ? 750 : 1900,
        OddTask() => right ? 950 : 2200,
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
    final LeavesTask task => LeavesBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final SpotTask task => SpotBoard(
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
    final PhoneTask task => PhoneBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final BoxesTask task => BoxesBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final SumTask task => SumsBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final ClocksTask task => TypedBoard(
      task: task,
      answer: '${task.answer}',
      clock: clock,
      onAnswer: onAnswer,
      picture: (typed, wasRight) => ClocksView(
        task: task,
        taskMs: clock.taskMs,
        feedbackMs: clock.feedbackMs,
        typed: typed,
        wasRight: wasRight,
      ),
    ),
    final AliensTask task => AliensBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final TrainTask task => TypedBoard(
      task: task,
      answer: '${task.answer}',
      clock: clock,
      onAnswer: onAnswer,
      picture: (typed, wasRight) => TrainView(
        task: task,
        taskMs: clock.taskMs,
        feedbackMs: clock.feedbackMs,
        typed: typed,
        wasRight: wasRight,
      ),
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
    final WeightsTask task => WeightsBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    final OddTask task => OddBoard(
      task: task,
      clock: clock,
      onAnswer: onAnswer,
    ),
    _ => throw ArgumentError.value(task, 'task'),
  };
}
