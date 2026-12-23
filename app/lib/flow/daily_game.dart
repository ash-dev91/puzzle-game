import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<DailyGame, GameState> dailyGameProvider =
    NotifierProvider.autoDispose<DailyGame, GameState>(DailyGame.new);

/// Plays the daily test, from the start or from where the player stopped.
class DailyGame extends Game {
  late DailyRun _run;
  int _attempt = 0;

  /// The date this test belongs to.
  Day get day => _run.day;

  ProgressKeeper get _progress => ref.read(progressProvider.notifier);

  bool get _startsArea => DailyTest.placeInArea(_run.nextIndex) == 0;

  @override
  GameState build() {
    final today = _progress.today;
    _run = ref.read(progressProvider).runOn(today) ?? DailyRun(day: today);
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
    _attempt++;
    _run = _progress.openDailyQuestion(_run);
    state = _next(GameStage.playing);
  }

  @override
  void answer(Outcome outcome) => _run = _progress.answerDaily(_run, outcome);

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
    _run = _progress.closeDailyQuestion(_run);
    state = _run.isComplete
        ? state.finished()
        : _next(
            GameStage.waiting,
            mayReplace ? Interruption.replaced : Interruption.missed,
          );
  }
}
