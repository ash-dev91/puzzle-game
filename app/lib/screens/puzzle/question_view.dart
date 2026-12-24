import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/burst.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/question_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/puzzle/calculation_board.dart';
import 'package:brain_crown/screens/puzzle/candy_board.dart';
import 'package:brain_crown/screens/puzzle/flood_board.dart';
import 'package:brain_crown/screens/puzzle/lamps_board.dart';
import 'package:brain_crown/screens/puzzle/logic_board.dart';
import 'package:brain_crown/screens/puzzle/memory_board.dart';
import 'package:brain_crown/screens/puzzle/number_board.dart';
import 'package:brain_crown/screens/puzzle/path_board.dart';
import 'package:brain_crown/screens/puzzle/picture_board.dart';
import 'package:brain_crown/screens/puzzle/puzzle_header.dart';
import 'package:brain_crown/screens/puzzle/spotlight_board.dart';
import 'package:brain_crown/screens/puzzle/untangle_board.dart';
import 'package:brain_crown/screens/puzzle/visual_board.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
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
    this.isFirst = false,
    this.isPaused = false,
    super.key,
  });

  final GameState state;

  /// Whether the header was not on screen before this question.
  final bool isFirst;

  /// Whether the player is asked something in front of the question. The clock
  /// stops, and the board is hidden so that nobody can use this to think.
  final bool isPaused;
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
    with TickerProviderStateMixin {
  static const _burstLength = Duration(milliseconds: 720);

  late final QuestionClock _clock;
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: _burstLength,
  );
  late final AppLifecycleListener _lifecycle;
  bool _ranOut = false;

  /// What the player's path adds up to, once it reached the corner.
  int? _pathTotal;

  /// Where the last finger touched the screen.
  Offset? _finger;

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
  void didUpdateWidget(QuestionView old) {
    super.didUpdateWidget(old);
    _clock.isPaused = widget.isPaused;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clock.dispose();
    _burst.dispose();
    super.dispose();
  }

  void _finish({required bool right}) {
    if (_clock.phase != QuestionPhase.answer) return;
    _clock.finish(right: right);
    final feedback = ref.read(feedbackProvider);
    right ? feedback.right() : feedback.wrong();
    if (right && !lessMotionOf(context)) _burst.forward();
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
    QuestionPhase.feedback when _clock.wasRight => say('Right!', 'صحيح!'),
    QuestionPhase.feedback when _ranOut => say(
      'Time’s up. ${correction(_question)}',
      'انتهى الوقت. ${correction(_question)}',
    ),
    QuestionPhase.feedback => switch (_question) {
      FloodQuestion(:final answer) => say(
        'No moves left. It takes ${answer.length}',
        'نفدت الحركات. يكفي ${answer.length}',
      ),
      final question => correction(question, pathTotal: _pathTotal),
    },
  };

  bool get _isOver => _clock.phase == QuestionPhase.feedback;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _clock,
    // The header and keys are already large, so very large text sizes only
    // grow them a little.
    builder: (context, _) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: WallTheme(
        child: Scaffold(
          body: Ground(
            child: Listener(
              onPointerDown: (finger) {
                _finger = finger.localPosition;
                _clock.goOn();
              },
              onPointerMove: (finger) => _finger = finger.localPosition,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    children: [
                      if (widget.isFirst)
                        Entrance(from: const Offset(0, -150), child: _header())
                      else
                        _header(),
                      Expanded(child: _movingBoard(context)),
                      TimeFooter(
                        timeLeft: _clock.timeLeft,
                        leaving: _clock.leaving,
                      ),
                    ],
                  ),
                  if (_isOver && _clock.wasRight) _sparks(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _header() => PuzzleHeader(
    puzzle: _question.puzzle,
    place: say(
      'Question ${widget.state.number} of ${widget.state.count}',
      'السؤال ${widget.state.number} من ${widget.state.count}',
    ),
    marks: _marks,
    onQuit: widget.onQuit,
  );

  /// The board comes in from the right, shakes after a wrong answer, and
  /// leaves to the left.
  Widget _movingBoard(BuildContext context) => ValueListenableBuilder(
    valueListenable: _clock.leaving,
    builder: (context, leaving, board) {
      final gone = Curves.easeIn.transform(leaving);
      return Arriving(
        amount: 1 - gone,
        from: lessMotionOf(context) ? Offset.zero : const Offset(-40, 0),
        child: board!,
      );
    },
    child: Entrance(
      duration: const Duration(milliseconds: 300),
      from: Offset(widget.isFirst ? 0 : 40, widget.isFirst ? 30 : 0),
      child: Shake(
        trigger: _isOver && !_clock.wasRight ? true : null,
        child: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Visibility.maintain(
                  visible: !widget.isPaused,
                  child: LeftToRight(child: _board(context)),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _sparks() => IgnorePointer(
    child: LayoutBuilder(
      builder: (context, limits) => CustomPaint(
        painter: BurstPainter(
          time: _burst,
          length: _burstLength,
          origin: _finger ?? limits.biggest.center(Offset.zero),
          colours: [
            _question.area.colour,
            Colors.white,
            Color.lerp(_question.area.colour, Colors.white, 0.5)!,
          ],
        ),
      ),
    ),
  );

  Widget _board(BuildContext context) {
    void answer(bool right) => _finish(right: right);
    final ask = InWords(
      child: AskPill(_title, wasRight: _isOver ? _clock.wasRight : null),
    );
    return switch (_question) {
      final LogicQuestion question => LogicBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
        ask: ask,
      ),
      final CalculationQuestion question => CalculationBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
        ask: ask,
      ),
      final MemoryQuestion question => MemoryBoard(
        question: question,
        phase: _clock.phase,
        shownMs: _clock.shownMs,
        onAnswer: answer,
        ask: ask,
      ),
      final VisualQuestion question => VisualBoard(
        question: question,
        phase: _clock.phase,
        shownMs: _clock.shownMs,
        lessMotion: lessMotionOf(context),
        onAnswer: answer,
        ask: ask,
      ),
      final PictureQuestion question => PictureBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
        ask: ask,
      ),
      final PathQuestion question => PathBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: (total) {
          _pathTotal = total;
          answer(total == question.target);
        },
        ask: ask,
      ),
      final NumberQuestion question => NumberBoard(
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
        ask: ask,
      ),
      final SpotlightQuestion question => SpotlightBoard(
        question: question,
        phase: _clock.phase,
        answeringMs: _clock.answeringMs,
        lessMotion: lessMotionOf(context),
        onAnswer: answer,
        ask: ask,
      ),
      final FloodQuestion question => FloodBoard(
        ask: ask,
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final CandyQuestion question => CandyBoard(
        ask: ask,
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final UntangleQuestion question => UntangleBoard(
        ask: ask,
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      final LampsQuestion question => LampsBoard(
        ask: ask,
        question: question,
        phase: _clock.phase,
        onAnswer: answer,
      ),
      _ => throw StateError('No board for $_question'),
    };
  }
}
