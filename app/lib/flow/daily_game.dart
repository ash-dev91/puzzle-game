import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/test_game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<DailyGame, GameState> dailyGameProvider =
    NotifierProvider.autoDispose<DailyGame, GameState>(DailyGame.new);

/// Plays today's test, from the start or from where the player stopped. Every
/// step is saved at once.
class DailyGame extends TestGame {
  /// The date this test belongs to.
  Day get day => seed.day!;

  ProgressKeeper get _progress => ref.read(progressProvider.notifier);

  @override
  TestRun firstRun() {
    final today = _progress.today;
    return ref.read(progressProvider).runOn(today) ?? TestRun.daily(today);
  }

  @override
  bool get missedOne => _progress.takeMissed(seed);

  @override
  TestRun open(TestRun run) => _progress.openDailyQuestion(run);

  @override
  TestRun close(TestRun run) => _progress.closeDailyQuestion(run);

  @override
  TestRun record(TestRun run, Outcome outcome) =>
      _progress.answerDaily(run, outcome);
}
