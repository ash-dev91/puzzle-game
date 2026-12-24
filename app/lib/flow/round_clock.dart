import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

enum RoundPhase {
  /// Something is shown to remember.
  show,

  /// The player can answer.
  answer,

  /// The player sees whether the answer was right. The time stands still.
  feedback,

  /// The time is up.
  over,
}

/// Runs the 45 seconds of a Classic round, from question to question.
///
/// Time is counted from the frames drawn, so it stands still while the app is
/// away. Painters listen to the times directly, and widgets only rebuild when
/// the phase changes. Times are decimals, because a fast ball would visibly
/// jump by whole milliseconds.
class RoundClock extends ChangeNotifier {
  new({
    required TickerProvider vsync,
    required this.onNext,
    required this.onOver,
  }) {
    _ticker = vsync.createTicker(_tick);
  }

  /// How long the last picture stays when the time is up.
  static const _overMs = 1300;

  /// The last part of the feedback, in which the question moves away.
  static const _leaveMs = 140;

  /// How long the feedback stays at least when the player taps to go on.
  static const _leastFeedbackMs = 350;

  /// A frame never counts for more than this, however late it is.
  static const double _longestFrameMs = 250;

  /// The feedback is over, so the next question may open.
  final VoidCallback onNext;

  /// The round is over.
  final VoidCallback onOver;

  late final Ticker _ticker;
  RoundPhase _phase = RoundPhase.show;
  Duration _lastTick = Duration.zero;
  double _showMs = 0;
  double _feedbackLength = 0;
  double _sinceOver = 0;

  /// What a wrong answer still has to take from the time.
  double _toLose = 0;

  /// The time that is left in the round.
  final ValueNotifier<double> leftMs = ValueNotifier(
    ClassicRound.lengthMs.toDouble(),
  );

  /// The time since the question opened. It stands still in the feedback.
  final ValueNotifier<double> taskMs = ValueNotifier(0);

  /// The time since the answer.
  final ValueNotifier<double> feedbackMs = ValueNotifier(0);

  /// How far the question has moved away after the feedback, from 0 to 1.
  final ValueNotifier<double> leaving = ValueNotifier(0);

  RoundPhase get phase => _phase;

  /// Stops the clock, for example behind a question to the player.
  bool get isPaused => _ticker.muted;
  set isPaused(bool value) => _ticker.muted = value;

  /// Shows a new question that has something to show for [showMs].
  void open({required int showMs}) {
    _showMs = showMs.toDouble();
    taskMs.value = 0;
    feedbackMs.value = 0;
    leaving.value = 0;
    _enter(showMs == 0 ? RoundPhase.answer : RoundPhase.show);
    if (!_ticker.isActive) _ticker.start();
  }

  /// How fast the time that a wrong answer costs runs off.
  static const double _loseMs = 450;

  /// Stops the time and shows the feedback for [lengthMs]. An answer may take
  /// away [lostMs] of the time.
  void finish({required int lengthMs, int lostMs = 0}) {
    assert(_phase == RoundPhase.answer, 'The question is not open');
    _feedbackLength = lengthMs.toDouble();
    _toLose = lostMs.toDouble();
    _enter(RoundPhase.feedback);
  }

  /// Ends the feedback early, but not before it can be seen.
  void hurry() {
    if (_phase != RoundPhase.feedback || feedbackMs.value < _leastFeedbackMs) {
      return;
    }
    final end = feedbackMs.value + _leaveMs;
    if (end < _feedbackLength) _feedbackLength = end;
  }

  void _tick(Duration elapsed) {
    final passed = (elapsed - _lastTick).inMicroseconds / 1000;
    _lastTick = elapsed;
    final frame = passed > _longestFrameMs ? _longestFrameMs : passed;
    switch (_phase) {
      case RoundPhase.show || RoundPhase.answer:
        taskMs.value += frame;
        // An alien that lands at this moment ends its question.
        if (_phase == RoundPhase.feedback) return;
        leftMs.value = (leftMs.value - frame).clamp(0, double.infinity);
        if (leftMs.value == 0) return _enter(RoundPhase.over);
        if (_phase == RoundPhase.show && taskMs.value >= _showMs) {
          _enter(RoundPhase.answer);
        }
      case RoundPhase.feedback:
        feedbackMs.value += frame;
        _lose(ClassicRound.wrongCostMs * frame / _loseMs);
        leaving.value = (1 - (_feedbackLength - feedbackMs.value) / _leaveMs)
            .clamp(0, 1);
        if (feedbackMs.value < _feedbackLength) return;
        _lose(_toLose);
        leftMs.value == 0 ? _enter(RoundPhase.over) : onNext();
      case RoundPhase.over:
        _sinceOver += frame;
        if (_sinceOver < _overMs) return;
        _ticker.stop();
        onOver();
    }
  }

  /// Takes away up to [most] of the time that still has to go.
  void _lose(double most) {
    final lost = most < _toLose ? most : _toLose;
    if (lost == 0) return;
    _toLose -= lost;
    leftMs.value = (leftMs.value - lost).clamp(0, double.infinity);
  }

  void _enter(RoundPhase phase) {
    _phase = phase;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    leftMs.dispose();
    taskMs.dispose();
    feedbackMs.dispose();
    leaving.dispose();
    super.dispose();
  }
}
