import 'package:brain_crown/drawing/classic/balls_view.dart';
import 'package:brain_crown/drawing/classic/leaves_view.dart';
import 'package:brain_crown/drawing/classic/stars_view.dart';
import 'package:brain_crown/drawing/spotlight_view.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/number_row.dart';
import 'package:brain_crown/screens/puzzle/spotlight_board.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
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
                  label: say('Ball ${place + 1}', 'الكرة ${place + 1}'),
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

/// The falling leaves, with a key for each kind below them.
class LeavesBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final LeavesTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<LeavesBoard> createState() => _LeavesBoardState();
}

class _LeavesBoardState extends State<LeavesBoard> {
  LeafKind? _chosen;

  void _choose(LeafKind kind) {
    setState(() => _chosen = kind);
    widget.onAnswer(kind == widget.task.answer);
  }

  KeyMark _markOf(LeafKind kind) {
    if (_chosen == null) return KeyMark.none;
    if (kind == widget.task.answer) return KeyMark.right;
    return kind == _chosen ? KeyMark.wrong : KeyMark.none;
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && _chosen == null;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: LeavesView(
            task: task,
            taskMs: widget.clock.taskMs,
            feedbackMs: widget.clock.feedbackMs,
            isOver: _chosen != null,
          ),
        ),
        SizedBox(
          height: 84,
          child: Row(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final kind in task.kinds)
                Expanded(
                  child: AnswerKey(
                    label: kind.title,
                    area: Area.visual,
                    mark: _markOf(kind),
                    // It jumps when its pile is counted.
                    popDelay: Duration(milliseconds: LeavesView.countMs(task)),
                    onTap: isOpen ? () => _choose(kind) : null,
                    child: (_) => LeafIcon(kind, size: 58),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A dark picture with a small light, and nine names to choose from.
class SpotBoard extends StatefulWidget {
  const new({
    required this.task,
    required this.clock,
    required this.onAnswer,
    super.key,
  });

  final SpotTask task;
  final RoundClock clock;
  final ValueChanged<bool> onAnswer;

  @override
  State<SpotBoard> createState() => _SpotBoardState();
}

class _SpotBoardState extends State<SpotBoard> {
  HiddenObject? _chosen;

  void _choose(HiddenObject object) {
    setState(() => _chosen = object);
    widget.onAnswer(object == widget.task.question.object);
  }

  @override
  Widget build(BuildContext context) {
    final SpotTask(:question) = widget.task;
    final isOpen = widget.clock.phase == RoundPhase.answer && _chosen == null;
    return Column(
      spacing: 14,
      children: [
        Expanded(
          child: Center(
            child: PictureFrame(
              child: SpotlightView(
                question: question,
                shownMs: widget.clock.taskMs,
                lessMotion: lessMotionOf(context),
                isLit: _chosen != null,
              ),
            ),
          ),
        ),
        ObjectKeys(
          question: question,
          chosen: _chosen,
          isOver: _chosen != null,
          onChosen: isOpen ? _choose : null,
        ),
      ],
    );
  }
}
