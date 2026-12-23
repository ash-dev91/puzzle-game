import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/test_game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

final NotifierProviderFamily<ChallengeGame, GameState, TestSeed>
challengeGameProvider = NotifierProvider.autoDispose
    .family<ChallengeGame, GameState, TestSeed>(ChallengeGame.new);

/// Plays a challenge between friends. Only the finished result is kept, so
/// stopping halfway starts it again.
class ChallengeGame extends TestGame {
  new(this._seed);

  final TestSeed _seed;

  ProgressKeeper get _progress => ref.read(progressProvider.notifier);

  @override
  TestRun firstRun() => TestRun(seed: _seed);

  @override
  TestRun open(TestRun run) => run.opened();

  @override
  TestRun close(TestRun run) => run.replacedIndex == null
      ? run.replaced()
      : record(run, missedOutcome(run.nextQuestion));

  @override
  TestRun record(TestRun run, Outcome outcome) {
    _progress.keepAnswer(outcome, AnswerMode.challenge);
    final next = run.answered(outcome);
    if (next.isComplete) _progress.finishChallenge(next);
    return next;
  }
}
