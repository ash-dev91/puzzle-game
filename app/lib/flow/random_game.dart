import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where new questions come from. Tests replace it.
final randomProvider = Provider<Random>((ref) => Random.secure());

/// Plays questions that are different every time.
abstract class RandomGame extends Game {
  /// This many questions in a row show something different. There are only six
  /// pictures to scramble.
  static const _freshSubjects = 5;

  final Set<String> _seen = {};
  final List<Enum> _subjects = [];
  int _attempt = 0;
  bool _swapUsed = false;
  bool _isOpen = false;

  /// How many questions there are.
  @protected
  int get count;

  /// How many questions are answered.
  @protected
  int get answered;

  /// The puzzle and the difficulty step of the next question.
  @protected
  (Puzzle, int) get nextKind;

  /// Whether each answer so far was right, if the player should see that.
  @protected
  List<bool>? get marks => null;

  /// Whether leaving the app may swap only one question.
  @protected
  bool get swapsOnce => true;

  /// Notes an answer, and works out the result after the last one.
  @protected
  void record(Outcome outcome);

  bool get _isOver => answered == count;

  @override
  @mustCallSuper
  GameState build() => _state(GameStage.intro, _newQuestion());

  /// Starts again straight away. Reset the answers first.
  @protected
  void restart() {
    _seen.clear();
    _subjects.clear();
    _swapUsed = false;
    _show();
  }

  /// A question that hasn't come up in this game, about something that the
  /// last ones didn't show.
  Question _newQuestion() {
    final random = ref.read(randomProvider);
    final (puzzle, step) = nextKind;
    while (true) {
      final key =
          'random|${random.nextInt(1 << 32)}|${random.nextInt(1 << 32)}';
      final question = makeQuestion(puzzle, step, key);
      final subject = question.subject;
      final recent = _subjects.reversed.take(_freshSubjects - 1);
      if (recent.contains(subject)) continue;
      if (!_seen.add(question.describe())) continue;
      if (subject != null) _subjects.add(subject);
      return question;
    }
  }

  GameState _state(
    GameStage stage,
    Question question, [
    Interruption interruption = Interruption.replaced,
  ]) => GameState(
    stage: stage,
    question: question,
    number: min(answered + 1, count),
    count: count,
    attempt: _attempt,
    interruption: interruption,
    marks: marks,
  );

  @override
  @mustCallSuper
  void begin() {
    _isOpen = true;
    _attempt++;
    state = _state(GameStage.playing, state.question);
  }

  void _show() {
    _isOpen = true;
    _attempt++;
    state = _state(GameStage.playing, _newQuestion());
  }

  @override
  void answer(Outcome outcome) {
    _isOpen = false;
    record(outcome);
  }

  @override
  void next() {
    if (_isOver) {
      state = state.finished();
    } else if (nextKind.$1 != state.question.puzzle) {
      state = _state(GameStage.intro, _newQuestion());
    } else {
      _show();
    }
  }

  @override
  void interrupt() {
    if (!_isOpen) return;
    _isOpen = false;
    if (swapsOnce && _swapUsed) {
      record(missedOutcome(state.question));
      state = _isOver
          ? state.finished()
          : _state(GameStage.waiting, _newQuestion(), Interruption.missed);
    } else {
      _swapUsed = true;
      state = _state(GameStage.waiting, _newQuestion());
    }
  }
}
