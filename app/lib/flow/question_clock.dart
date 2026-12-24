import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

enum QuestionPhase {
  /// Shapes flash or birds fly.
  show,

  /// The clock runs and the player can answer.
  answer,

  /// The right answer is on screen.
  feedback,
}

/// Runs one question from show to feedback.
///
/// Time is counted from the frames drawn, so it stands still while the app is
/// away. Painters listen to [shownMs] and [timeLeft] directly, and widgets
/// only rebuild when the phase changes.
class QuestionClock extends ChangeNotifier {
  new({
    required TickerProvider vsync,
    required this.question,
    required this.onTimeOut,
    required this.onDone,
  }) {
    _phase = question.showMs == 0 ? QuestionPhase.answer : QuestionPhase.show;
    _ticker = vsync.createTicker(_tick)..start();
  }

  static const _rightMs = 900;

  /// The last part of the feedback, in which the question moves away.
  static const _leaveMs = 170;

  /// A frame never counts for more than this, however late it is.
  static const _longestFrame = Duration(milliseconds: 250);

  final Question question;
  final VoidCallback onTimeOut;
  final VoidCallback onDone;

  late final Ticker _ticker;
  late QuestionPhase _phase;
  Duration _lastTick = Duration.zero;
  Duration _inPhase = Duration.zero;
  int _usedMs = 0;
  bool _wasRight = false;

  /// Stops the clock, for example behind a question to the player.
  bool get isPaused => _ticker.muted;
  set isPaused(bool value) => _ticker.muted = value;

  /// Milliseconds since the show began.
  final ValueNotifier<int> shownMs = ValueNotifier(0);

  /// Milliseconds since the player could answer.
  final ValueNotifier<int> answeringMs = ValueNotifier(0);

  /// The part of the answering time that is left, from 1 to 0.
  final ValueNotifier<double> timeLeft = ValueNotifier(1);

  /// How far the question has moved away after the feedback, from 0 to 1.
  final ValueNotifier<double> leaving = ValueNotifier(0);

  QuestionPhase get phase => _phase;

  /// How long the right answer stays after a wrong one.
  static int wrongMs(Question question) => switch (question) {
    // Its moves play one by one.
    FloodQuestion(:final answer) => 1900 + answer.length * floodMoveMs,
    // There is more to look at.
    LogicQuestion() ||
    PathQuestion() ||
    PictureQuestion() ||
    CandyQuestion() ||
    UntangleQuestion() ||
    LampsQuestion() => 3600,
    _ => 2000,
  };

  /// How long each move of a Colour flood answer takes.
  static const floodMoveMs = 320;

  /// How long the answer took.
  int get usedMs => _usedMs;

  bool get wasRight => _wasRight;

  void _tick(Duration elapsed) {
    final frame = elapsed - _lastTick;
    _lastTick = elapsed;
    _inPhase += frame > _longestFrame ? _longestFrame : frame;
    final ms = _inPhase.inMilliseconds;
    switch (_phase) {
      case QuestionPhase.show:
        shownMs.value = ms;
        if (ms >= question.showMs) _enter(QuestionPhase.answer);
      case QuestionPhase.answer:
        answeringMs.value = ms;
        timeLeft.value = (1 - ms / question.limitMs).clamp(0, 1);
        if (ms >= question.limitMs) onTimeOut();
      case QuestionPhase.feedback:
        final end = _wasRight ? _rightMs : wrongMs(question);
        leaving.value = (1 - (end - ms) / _leaveMs).clamp(0, 1);
        if (ms >= end) {
          _ticker.stop();
          onDone();
        }
    }
  }

  void _enter(QuestionPhase phase) {
    _phase = phase;
    _inPhase = Duration.zero;
    notifyListeners();
  }

  /// Leaves the right answer as soon as the player taps. A tap that was meant
  /// for the question itself comes too early to count.
  void goOn() {
    if (_phase != QuestionPhase.feedback || _wasRight) return;
    final leave = Duration(milliseconds: wrongMs(question) - _leaveMs);
    final isEarly = _inPhase < const Duration(milliseconds: 700);
    if (!isEarly && _inPhase < leave) _inPhase = leave;
  }

  /// Stops the answering time and shows the feedback.
  void finish({required bool right}) {
    assert(_phase == QuestionPhase.answer, 'The question is not open');
    _usedMs = _inPhase.inMilliseconds.clamp(0, question.limitMs);
    _wasRight = right;
    _enter(QuestionPhase.feedback);
  }

  @override
  void dispose() {
    _ticker.dispose();
    shownMs.dispose();
    answeringMs.dispose();
    timeLeft.dispose();
    leaving.dispose();
    super.dispose();
  }
}
