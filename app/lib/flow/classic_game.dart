import 'package:brain_crown/data/providers.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// The Classic game of today, or with an exercise that one by itself.
final NotifierProviderFamily<ClassicGame, ClassicState, Exercise?>
classicGameProvider = NotifierProvider.autoDispose
    .family<ClassicGame, ClassicState, Exercise?>(ClassicGame.new);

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

/// One moment of a game in the Classic mode.
@immutable
class ClassicState {
  const new({
    required this.exercises,
    this.stage = ClassicStage.start,
    this.finished = const [],
    this.news = const RoundNews(),
  });

  /// What is played, with one round each.
  final List<Exercise> exercises;
  final ClassicStage stage;

  /// The rounds that are over.
  final List<RoundResult> finished;

  /// What the last round changed.
  final RoundNews news;

  /// The exercise on screen, counted from 0.
  int get place => switch (stage) {
    ClassicStage.score || ClassicStage.brain => finished.length - 1,
    _ => finished.length,
  };

  Exercise get exercise => exercises[place];

  /// The exercise after the ones that are over, or null after the last.
  Exercise? get next => exercises.elementAtOrNull(finished.length);

  ClassicState _at(ClassicStage stage) => ClassicState(
    exercises: exercises,
    stage: stage,
    finished: finished,
    news: news,
  );
}

/// What a round changed for the exercise.
@immutable
class RoundNews {
  const new({this.bestBefore = 0, this.opened});

  /// The most points at that level before the round.
  final int bestBefore;

  /// The level that the round opened.
  final Level? opened;
}

/// Four rounds, one for each area, and then the brain. Every round is saved
/// when it ends, so that a day goes on where the player stopped.
///
/// An exercise by itself can be played again and again. It wins medals, but
/// it doesn't count for the day.
class ClassicGame extends Notifier<ClassicState> {
  new(this.single);

  /// The exercise that is played by itself, or null for a day.
  final Exercise? single;

  /// The date all rounds belong to, also after midnight.
  late Day _day;

  @override
  ClassicState build() => _open();

  ClassicState _open() {
    if (single case final single?) {
      return ClassicState(exercises: [single], stage: ClassicStage.intro);
    }
    _day = ref.read(progressProvider.notifier).today;
    final classic = ref.read(progressProvider).classic;
    return ClassicState(
      exercises: classic.exercisesOn(_day),
      finished: classic.roundsOn(_day),
      stage: classic.isFinished(_day) ? ClassicStage.brain : ClassicStage.start,
    );
  }

  /// Goes to the next exercise of the day. The date may have changed since
  /// the page opened.
  void start() {
    state = _open();
    if (state.stage == ClassicStage.start) state = state._at(.intro);
  }

  /// Starts the clock.
  void go() => state = state._at(ClassicStage.round);

  /// The time is up, and [round] is saved.
  void finish(RoundResult round) {
    final classic = ref.read(progressProvider).classic;
    final news = RoundNews(
      bestBefore: classic.bestOf(round.exercise, round.level),
      opened: classic.openedBy(round),
    );
    ref
        .read(progressProvider.notifier)
        .finishRound(round, day: single == null ? _day : null);
    state = ClassicState(
      exercises: state.exercises,
      stage: ClassicStage.score,
      finished: [...state.finished, round],
      news: news,
    );
  }

  /// Goes on after the points. An exercise by itself starts again.
  void next() => state = single != null
      ? _open()
      : state._at(state.next == null ? .brain : .intro);
}
