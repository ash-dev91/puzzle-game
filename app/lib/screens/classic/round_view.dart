import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/drawing/burst.dart';
import 'package:brain_crown/flow/random_game.dart';
import 'package:brain_crown/flow/round_clock.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/classic_board.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/round_header.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One round of an exercise, from the first question until the time is up.
class RoundView extends ConsumerStatefulWidget {
  const new({
    required this.exercise,
    required this.level,
    required this.isPaused,
    required this.onFinished,
    required this.onAway,
    required this.onQuit,
    super.key,
  });

  final Exercise exercise;
  final Level level;

  /// Whether the player is asked something in front of the round.
  final bool isPaused;
  final ValueChanged<RoundResult> onFinished;

  /// The player left the app.
  final VoidCallback onAway;

  /// The player pressed the X.
  final VoidCallback onQuit;

  @override
  ConsumerState<RoundView> createState() => _RoundViewState();
}

class _RoundViewState extends ConsumerState<RoundView>
    with TickerProviderStateMixin {
  static const _burstLength = Duration(milliseconds: 720);

  /// How many of the last questions can't come back.
  static const _remembered = 6;

  late final RoundClock _clock;
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: _burstLength,
  );
  late final AppLifecycleListener _lifecycle;
  final List<String> _recent = [];
  late ClassicRound _round = ref
      .read(progressProvider)
      .classic
      .startRound(widget.exercise, widget.level);
  late ClassicTask _task;
  int _number = 0;
  int _lastSecond = ClassicRound.lengthMs ~/ 1000;

  /// Where the last finger touched the screen.
  Offset? _finger;

  /// Where the sparks fly.
  Offset _sparksAt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _clock = RoundClock(
      vsync: this,
      onNext: () => setState(_ask),
      onOver: () => widget.onFinished(_round.result),
    );
    _ask();
    _clock.leftMs.addListener(_countDown);
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (_clock.phase != RoundPhase.over) widget.onAway();
      },
    );
  }

  @override
  void didUpdateWidget(RoundView old) {
    super.didUpdateWidget(old);
    if (old.isPaused == widget.isPaused) return;
    _clock.isPaused = widget.isPaused;
    final isOpen =
        _clock.phase == RoundPhase.show || _clock.phase == RoundPhase.answer;
    // Nobody can go on in the middle of something to remember.
    if (!widget.isPaused && isOpen && _task.showMs > 0) _ask();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clock.dispose();
    _burst.dispose();
    super.dispose();
  }

  /// Opens the next question.
  void _ask() {
    final random = ref.read(randomProvider);
    do {
      _task = ClassicTask.generate(
        widget.exercise,
        _round.step,
        SeededRandom(random.nextInt(1 << 32)),
      );
    } while (_recent.contains(_task.describe()));
    _recent.add(_task.describe());
    if (_recent.length > _remembered) _recent.removeAt(0);
    _number++;
    _clock.open(showMs: _task.showMs);
  }

  /// Counts an answer. The sparks fly at [at] on the screen, or else at the
  /// finger.
  void _answer(bool right, [Offset? at]) {
    if (_clock.phase != RoundPhase.answer) return;
    final page = context.findRenderObject()! as RenderBox;
    final here = at == null ? null : page.globalToLocal(at);
    setState(() {
      _round = _round.after(right: right);
      _sparksAt = here ?? _finger ?? MediaQuery.sizeOf(context).center(.zero);
    });
    _clock.finish(
      lengthMs: ClassicBoard.feedbackMs(_task, right: right),
      lostMs: right ? 0 : ClassicRound.wrongCostMs,
    );
    final feedback = ref.read(feedbackProvider);
    right ? feedback.right() : feedback.wrong();
    if (right && !lessMotionOf(context)) _burst.forward(from: 0);
  }

  /// Ticks in the last five seconds.
  void _countDown() {
    final second = (_clock.leftMs.value / 1000).ceil();
    if (second == _lastSecond) return;
    _lastSecond = second;
    if (second > 5) return;
    ref.read(feedbackProvider).play(second == 0 ? Sound.note6 : Sound.tap);
  }

  bool get _isOver => _clock.phase == RoundPhase.over;

  @override
  Widget build(BuildContext context) => WallTheme(
    child: ListenableBuilder(
      listenable: _clock,
      // The header and keys are already large, so very large text sizes only
      // grow them a little.
      builder: (context, _) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Scaffold(
          body: Ground(
            child: Listener(
              onPointerDown: (finger) {
                _finger = finger.localPosition;
                _clock.hurry();
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    children: [
                      Entrance(
                        from: const Offset(0, -150),
                        child: RoundHeader(
                          round: _round,
                          leftMs: _clock.leftMs,
                          request: _isOver
                              ? say('Time’s up!', 'انتهى الوقت!')
                              : widget.exercise.ask(
                                  answering: _clock.phase != RoundPhase.show,
                                ),
                          onQuit: widget.onQuit,
                        ),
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
                                padding: const EdgeInsets.all(16),
                                child: AnimatedOpacity(
                                  opacity: _isOver ? 0.35 : 1,
                                  duration: const Duration(milliseconds: 240),
                                  // Nobody can think on behind the sheet.
                                  child: Visibility.maintain(
                                    visible: !widget.isPaused,
                                    child: LeftToRight(child: _board()),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  _sparks(),
                  if (_isOver) const _TimeUp(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _board() {
    final board = ClassicBoard(task: _task, clock: _clock, onAnswer: _answer);
    if (ClassicBoard.staysFor(widget.exercise)) return board;
    return _Passing(key: ValueKey(_number), clock: _clock, child: board);
  }

  /// Sparks for a right answer. They get larger with every one in a row.
  Widget _sparks() {
    final colour = widget.exercise.area.colour;
    final streak = max(0, _round.rightInARow - RoundHeader.streak + 1);
    return IgnorePointer(
      child: CustomPaint(
        painter: BurstPainter(
          time: _burst,
          length: _burstLength,
          origin: _sparksAt,
          strength: 1 + 0.12 * min(5, streak),
          colours: [
            colour,
            Colors.white,
            Color.lerp(colour, Colors.white, 0.5)!,
          ],
        ),
      ),
    );
  }
}

/// A question that lands with a small bounce and flies off after its answer.
class _Passing extends StatelessWidget {
  const new({required this.clock, required this.child, super.key});

  final RoundClock clock;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isStill = lessMotionOf(context);
    return ValueListenableBuilder(
      valueListenable: clock.leaving,
      child: Entrance(
        duration: const Duration(milliseconds: 300),
        from: const Offset(56, 0),
        scaleFrom: 0.96,
        curve: const Springy(6),
        child: child,
      ),
      builder: (context, leaving, board) => Arriving(
        amount: 1 - Curves.easeIn.transform(leaving),
        from: isStill ? Offset.zero : const Offset(-64, 0),
        child: board!,
      ),
    );
  }
}

/// Drops in over the board when the round ends.
class _TimeUp extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: Entrance(
        duration: const Duration(milliseconds: 620),
        from: const Offset(0, -60),
        scaleFrom: 0.5,
        curve: const Springy(9),
        child: Container(
          margin: const EdgeInsets.only(top: 120),
          padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 22),
          decoration: BoxDecoration(
            color: Palette.background,
            border: Border.all(color: const Color(0xFFDAD9E6), width: 4),
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(color: Color(0x99000000), blurRadius: 40),
            ],
          ),
          child: Text(
            say('Time’s up!', 'انتهى الوقت!'),
            style: Theme.of(context).textTheme.headlineLarge!
                .copyWith(color: Palette.text, fontSize: 42),
          ),
        ),
      ),
    ),
  );
}
