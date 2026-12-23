import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<ClassicGame, ClassicState> classicGameProvider =
    NotifierProvider.autoDispose<ClassicGame, ClassicState>(ClassicGame.new);

/// What the player sees now.
enum ClassicStage {
  /// The four exercises of the day.
  start,

  /// The rule of the next exercise.
  intro,

  /// The clock runs.
  round,

  /// The points of the round that just ended.
  score,

  /// The brain after the last round.
  brain,
}

/// One moment of a day in the Classic mode.
@immutable
class ClassicState {
  const new({this.stage = ClassicStage.start, this.finished = const []});

  final ClassicStage stage;

  /// The rounds that are over.
  final List<ClassicRound> finished;

  /// The exercise on screen, counted from 0.
  int get place => switch (stage) {
    ClassicStage.score || ClassicStage.brain => finished.length - 1,
    _ => finished.length,
  };

  Exercise get exercise => Exercise.values[place];

  /// Whether every exercise is played.
  bool get isLast => finished.length == Exercise.values.length;
}

/// Four rounds, one for each area, and then the brain.
///
/// This first version is there to try out how it feels, so nothing is saved.
class ClassicGame extends Notifier<ClassicState> {
  @override
  ClassicState build() => const ClassicState();

  /// Starts the first exercise, also after a finished day.
  void start() => state = const ClassicState(stage: ClassicStage.intro);

  /// Starts the clock.
  void go() =>
      state = ClassicState(stage: ClassicStage.round, finished: state.finished);

  /// The time of [round] is up.
  void finish(ClassicRound round) => state = ClassicState(
    stage: ClassicStage.score,
    finished: [...state.finished, round],
  );

  /// Goes on after the points.
  void next() => state = ClassicState(
    stage: state.isLast ? ClassicStage.brain : ClassicStage.intro,
    finished: state.finished,
  );
}
