import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/random_game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

final NotifierProviderFamily<PracticeGame, GameState, Area>
practiceGameProvider = NotifierProvider.autoDispose
    .family<PracticeGame, GameState, Area>(PracticeGame.new);

/// What a finished practice changed.
@immutable
class PracticeSummary {
  const new({
    required this.run,
    required this.before,
    required this.after,
    required this.bestBefore,
  });

  final PracticeRun run;
  final AreaProgress before;
  final AreaProgress after;

  /// The best points before this practice.
  final double bestBefore;

  bool get isNewBest => run.score > bestBefore;
}

/// Plays eight questions in one area.
class PracticeGame extends RandomGame {
  new(this.area);

  final Area area;

  late PracticeRun _run;

  /// What changed, once the practice is finished.
  PracticeSummary? summary;

  ProgressKeeper get _progress => ref.read(progressProvider.notifier);

  @override
  int get count => PracticeRun.length;

  @override
  int get answered => _run.answered;

  @override
  (Area, int) get nextKind => (area, _run.step);

  @override
  GameState build() {
    _reset();
    return super.build();
  }

  void _reset() {
    _run = PracticeRun.start(ref.read(progressProvider).areas[area]!.step);
    summary = null;
  }

  /// Starts another practice straight away.
  void playAgain() {
    _reset();
    restart();
  }

  @override
  void record(Outcome outcome) {
    _progress.answerPractice(outcome);
    _run = _run.after(outcome);
    if (_run.isFinished) _finish();
  }

  void _finish() {
    final before = ref.read(progressProvider);
    _progress.finishPractice(area, _run);
    summary = PracticeSummary(
      run: _run,
      before: before.areas[area]!,
      after: ref.read(progressProvider).areas[area]!,
      bestBefore: before.bestPractice[area] ?? 0,
    );
  }
}
