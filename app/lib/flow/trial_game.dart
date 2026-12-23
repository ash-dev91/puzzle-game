import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/random_game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

final NotifierProviderFamily<TrialGame, GameState, Area> trialGameProvider =
    NotifierProvider.autoDispose.family<TrialGame, GameState, Area>(
      TrialGame.new,
    );

/// Plays the five questions that decide on a new level in one area.
class TrialGame extends RandomGame {
  new(this.area);

  final Area area;

  /// How many questions come from the area's older puzzle, before the rest
  /// from the newer one.
  static const _olderCount = 3;

  late final Trial trial;

  /// The player's overall level before the trial.
  late final Level overallBefore;
  final List<bool> _rights = [];

  int get rightCount => _rights.where((right) => right).length;

  bool get isPassed => rightCount >= Trial.rightNeeded;

  ProgressKeeper get _progress => ref.read(progressProvider.notifier);

  @override
  int get count => Trial.length;

  @override
  int get answered => _rights.length;

  @override
  (Puzzle, int) get nextKind {
    final [older, newer] = Puzzle.testedIn(area);
    return (_rights.length < _olderCount ? older : newer, trial.step);
  }

  @override
  List<bool> get marks => [..._rights];

  @override
  GameState build() {
    final progress = ref.read(progressProvider);
    trial = progress.areas[area]!.openTrial!;
    overallBefore = progress.level;
    return super.build();
  }

  @override
  void begin() {
    if (_rights.isEmpty) _progress.startTrial(area);
    super.begin();
  }

  @override
  void record(Outcome outcome) {
    _progress.keepAnswer(outcome, AnswerMode.trial);
    _rights.add(outcome.right);
    if (_rights.length == count && isPassed) _progress.passTrial(area, trial);
  }
}
