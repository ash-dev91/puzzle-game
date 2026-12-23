import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';

/// Plays the 20 questions of a daily test or a challenge.
abstract class TestGame extends Game {
  late TestRun _run;
  int _attempt = 0;

  /// What the questions of this test grow from.
  TestSeed get seed => _run.seed;

  bool get _startsArea => DailyTest.placeInArea(_run.nextIndex) == 0;

  /// The test to play, new or half finished.
  @protected
  TestRun firstRun();

  /// Whether a question was used up while the game was closed.
  @protected
  bool get missedOne => false;

  /// Notes that the next question is on screen.
  @protected
  TestRun open(TestRun run);

  /// Closes the question on screen without an answer. The first time in a
  /// test it is swapped for a new one, and after that it counts as wrong.
  @protected
  TestRun close(TestRun run);

  @protected
  TestRun record(TestRun run, Outcome outcome);

  @override
  GameState build() {
    _run = firstRun();
    if (missedOne) return _next(GameStage.waiting, Interruption.missed);
    if (_startsArea) return _next(GameStage.intro);
    return _next(
      GameStage.waiting,
      _run.replacedIndex == _run.nextIndex
          ? Interruption.replaced
          : Interruption.resumed,
    );
  }

  GameState _next(
    GameStage stage, [
    Interruption interruption = Interruption.resumed,
  ]) => GameState(
    stage: stage,
    question: _run.nextQuestion,
    number: DailyTest.placeInArea(_run.nextIndex) + 1,
    count: DailyTest.questionsPerArea,
    attempt: _attempt,
    interruption: interruption,
  );

  @override
  void begin() {
    if (state.stage == GameStage.waiting && _startsArea) {
      state = _next(GameStage.intro);
      return;
    }
    _attempt++;
    _run = open(_run);
    state = _next(GameStage.playing);
  }

  @override
  void answer(Outcome outcome) => _run = record(_run, outcome);

  @override
  void next() {
    if (_run.isComplete) {
      state = state.finished();
    } else if (_startsArea) {
      state = _next(GameStage.intro);
    } else {
      begin();
    }
  }

  @override
  void interrupt() {
    if (_run.openIndex == null) return;
    final mayReplace = _run.replacedIndex == null;
    _run = close(_run);
    state = _run.isComplete
        ? state.finished()
        : _next(
            GameStage.waiting,
            mayReplace ? Interruption.replaced : Interruption.missed,
          );
  }
}
