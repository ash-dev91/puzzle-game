import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/random_game.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<WelcomeGame, GameState> welcomeGameProvider =
    NotifierProvider.autoDispose<WelcomeGame, GameState>(WelcomeGame.new);

/// One easy question from each area, for a new player. Nothing is saved.
class WelcomeGame extends RandomGame {
  int _answered = 0;

  @override
  int get count => Area.values.length;

  @override
  int get answered => _answered;

  @override
  (Puzzle, int) get nextKind =>
      (Puzzle.of(Area.values[_answered]).first, firstStep);

  @override
  bool get swapsOnce => false;

  @override
  void record(Outcome outcome) => _answered++;
}
