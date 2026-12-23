import 'package:brain_crown/drawing/classic/balls_view.dart';
import 'package:brain_crown/drawing/classic/stars_view.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/screens/classic/number_row.dart';
import 'package:brain_crown/widgets/tap_spot.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Five lanes to tap, over the balls.
class BallsBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final BallsTask task;
  final RoundClock clock;

  /// Also gets the place on the screen where the highest ball stops.
  final void Function(bool right, Offset winner) onAnswer;

  @override
  State<BallsBoard> createState() => _BallsBoardState();
}

class _BallsBoardState extends State<BallsBoard> {
  int? _chosen;

  void _choose(int place) {
    setState(() => _chosen = place);
    final board = context.findRenderObject()! as RenderBox;
    widget.onAnswer(
      place == widget.task.answer,
      board.localToGlobal(BallsView.winnerOf(widget.task, board.size)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && _chosen == null;
    return Stack(
      fit: StackFit.expand,
      children: [
        BallsView(
          task: task,
          taskMs: widget.clock.taskMs,
          feedbackMs: widget.clock.feedbackMs,
          isOver: _chosen != null,
          chosen: _chosen,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var place = 0; place < task.balls.length; place++)
              Expanded(
                child: TapSpot(
                  label: 'Ball ${place + 1}',
                  onTap: isOpen ? () => _choose(place) : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The sky, with the numbers to choose from below it.
class StarsBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final StarsTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<StarsBoard> createState() => _StarsBoardState();
}

class _StarsBoardState extends State<StarsBoard> {
  int? _chosen;

  void _choose(int count) {
    setState(() => _chosen = count);
    widget.onAnswer(count == widget.task.answer);
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && _chosen == null;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: StarsView(
            task: task,
            taskMs: widget.clock.taskMs,
            feedbackMs: widget.clock.feedbackMs,
            isOver: _chosen != null,
          ),
        ),
        NumberRow(
          area: Area.visual,
          numbers: task.choices,
          answer: task.answer,
          chosen: _chosen,
          onChosen: isOpen ? _choose : null,
        ),
      ],
    );
  }
}
