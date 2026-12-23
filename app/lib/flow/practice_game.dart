import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

final NotifierProviderFamily<PracticeGame, GameState, Area>
practiceGameProvider = NotifierProvider.autoDispose
    .family<PracticeGame, GameState, Area>(PracticeGame.new);

/// Where practice questions come from. Tests replace it.
final randomProvider = Provider<Random>((ref) => Random.secure());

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
class PracticeGame extends Game {
  new(this.area);

  final Area area;

  late PracticeRun _run;
  final Set<String> _seen = {};
  int _attempt = 0;
  bool _replacementUsed = false;
  bool _isOpen = false;

  /// What changed, once the practice is finished.
  PracticeSummary? summary;

  ProgressKeeper get _progress => ref.read(progressProvider.notifier);

  @override
  GameState build() {
    _start();
    return _state(GameStage.intro, _newQuestion());
  }

  void _start() {
    _run = PracticeRun.start(ref.read(progressProvider).areas[area]!.step);
    _seen.clear();
    _replacementUsed = false;
    summary = null;
  }

  /// Starts another practice straight away.
  void playAgain() {
    _start();
    _show();
  }

  /// A random question that hasn't come up in this practice.
  Question _newQuestion() {
    final random = ref.read(randomProvider);
    while (true) {
      final key =
          'practice|${random.nextInt(1 << 32)}|${random.nextInt(1 << 32)}';
      final question = makeQuestion(area, _run.step, key);
      if (_seen.add(question.describe())) return question;
    }
  }

  GameState _state(
    GameStage stage,
    Question question, [
    Interruption interruption = Interruption.replaced,
  ]) => GameState(
    stage: stage,
    question: question,
    number: min(_run.answered + 1, PracticeRun.length),
    count: PracticeRun.length,
    attempt: _attempt,
    interruption: interruption,
  );

  @override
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

  @override
  void next() {
    if (_run.isFinished) {
      state = state.finished();
    } else {
      _show();
    }
  }

  @override
  void interrupt() {
    if (!_isOpen) return;
    _isOpen = false;
    if (_replacementUsed) {
      answer(missedOutcome(state.question));
      state = _run.isFinished
          ? state.finished()
          : _state(GameStage.waiting, _newQuestion(), Interruption.missed);
    } else {
      _replacementUsed = true;
      state = _state(GameStage.waiting, _newQuestion());
    }
  }
}
