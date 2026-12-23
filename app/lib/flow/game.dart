import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the player sees now.
enum GameStage {
  /// The rule of the puzzle, before its first question.
  intro,

  /// A question.
  playing,

  /// A card that waits for the player after they left the app.
  waiting,

  /// Nothing left to play.
  finished,
}

/// Why the game is waiting.
enum Interruption {
  /// The player came back to an unfinished test.
  resumed,

  /// The question was swapped for a new one.
  replaced,

  /// The one swap was already used, so the question counted as wrong.
  missed,
}

/// One moment of any kind of game.
@immutable
class GameState {
  const new({
    required this.stage,
    required this.question,
    required this.number,
    required this.count,
    this.attempt = 0,
    this.interruption = Interruption.replaced,
    this.marks,
  });

  final GameStage stage;

  /// The question on screen, or the next one.
  final Question question;

  /// The place of [question] among [count], counted from 1.
  final int number;
  final int count;

  /// Goes up with every question shown, so that each one starts fresh.
  final int attempt;

  final Interruption interruption;

  /// Whether each answer so far was right, in a game that shows it.
  final List<bool>? marks;

  Area get area => question.area;

  /// The same moment with nothing left to play.
  GameState finished() => GameState(
    stage: GameStage.finished,
    question: question,
    number: number,
    count: count,
    attempt: attempt,
    marks: marks,
  );
}

/// The moves that every kind of game understands.
abstract class Game extends Notifier<GameState> {
  /// The player pressed Go or Continue.
  void begin();

  /// The player answered, or ran out of time.
  void answer(Outcome outcome);

  /// The right or wrong sign has been shown long enough.
  void next();

  /// The player left a question without answering it. Does nothing between
  /// questions.
  void interrupt();
}
