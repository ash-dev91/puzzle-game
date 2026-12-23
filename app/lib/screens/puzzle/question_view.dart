import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/screens/puzzle/calculation_board.dart';
import 'package:brain_crown/screens/puzzle/logic_board.dart';
import 'package:brain_crown/screens/puzzle/memory_board.dart';
import 'package:brain_crown/screens/puzzle/number_board.dart';
import 'package:brain_crown/screens/puzzle/path_board.dart';
import 'package:brain_crown/screens/puzzle/picture_board.dart';
import 'package:brain_crown/screens/puzzle/puzzle_header.dart';
import 'package:brain_crown/screens/puzzle/spotlight_board.dart';
import 'package:brain_crown/screens/puzzle/visual_board.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One question from start to finish. Give every question its own key.
class QuestionView extends ConsumerStatefulWidget {
  const new({
    required this.state,
    required this.onAnswer,
    required this.onDone,
    required this.onInterrupted,
    required this.onQuit,
    super.key,
  });

  final GameState state;
  final ValueChanged<Outcome> onAnswer;
  final VoidCallback onDone;

  /// The player left the app before answering.
  final VoidCallback onInterrupted;

  /// The player pressed the X.
  final VoidCallback onQuit;

  @override
  ConsumerState<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends ConsumerState<QuestionView>
    with SingleTickerProviderStateMixin {
  late final QuestionClock _clock;
  late final AppLifecycleListener _lifecycle;
  bool _ranOut = false;

  Question get _question => widget.state.question;

  @override
  void initState() {
    super.initState();
    _clock = QuestionClock(
      vsync: this,
      question: _question,
      onTimeOut: () {
        _ranOut = true;
        _finish(right: false);
      },
      onDone: widget.onDone,
    );
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (_clock.phase != QuestionPhase.feedback) widget.onInterrupted();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _finish({required bool right}) {
    if (_clock.phase != QuestionPhase.answer) return;
    _clock.finish(right: right);
    final feedback = ref.read(feedbackProvider);
    right ? feedback.right() : feedback.wrong();
    widget.onAnswer(
      Outcome(
        puzzle: _question.puzzle,
        step: _question.step,
        right: right,
        usedMs: _clock.usedMs,
        limitMs: _question.limitMs,
      ),
    );
  }

  /// The dots of a trial, with this answer as soon as it is given.
  List<bool?>? get _marks {
    final marks = widget.state.marks;
    if (marks == null) return null;
    final isOver = _clock.phase == QuestionPhase.feedback;
    return [
      ...marks,
      if (isOver) _clock.wasRight,
      for (var i = marks.length + (isOver ? 1 : 0); i < widget.state.count; i++)
        null,
    ];
  }

  String get _title => switch (_clock.phase) {
    QuestionPhase.show => askFor(_question, answering: false),
    QuestionPhase.answer => askFor(_question, answering: true),
    QuestionPhase.feedback when _clock.wasRight => 'Right!',
    QuestionPhase.feedback when _ranOut =>
      'Time’s up. ${correction(_question)}',
    QuestionPhase.feedback => correction(_question),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _clock,
    // The header and keys are already large, so very large text sizes only
    // grow them a little.
    builder: (context, _) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Scaffold(
        body: Column(
          children: [
            PuzzleHeader(
              area: _question.area,
              place: '${widget.state.number}/${widget.state.count}',
              marks: _marks,
              title: _title,
              timeLeft: _clock.timeLeft,
              onQuit: widget.onQuit,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: _board(context),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _board(BuildContext context) {
    void answer(bool right) => _finish(right: right);
    return switch (_question) {
      final LogicQuestion question => LogicBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final CalculationQuestion question => CalculationBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final MemoryQuestion question => MemoryBoard(
        question: question,
        phase: _clock.phase,
        shownMs: _clock.shownMs,
        onAnswer: answer,
      ),
      final VisualQuestion question => VisualBoard(
        question: question,
        phase: _clock.phase,
        shownMs: _clock.shownMs,
        lessMotion: lessMotionOf(context, ref),
        onAnswer: answer,
      ),
      final PictureQuestion question => PictureBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final PathQuestion question => PathBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final NumberQuestion question => NumberBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final SpotlightQuestion question => SpotlightBoard(
        question: question,
        phase: _clock.phase,
        answeringMs: _clock.answeringMs,
        lessMotion: lessMotionOf(context, ref),
        onAnswer: answer,
      ),
      _ => throw StateError('No board for $_question'),
    };
  }
}
