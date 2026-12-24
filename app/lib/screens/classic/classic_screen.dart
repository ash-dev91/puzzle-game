import 'dart:async';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/brain_page.dart';
import 'package:brain_crown/screens/classic/classic_example.dart';
import 'package:brain_crown/screens/classic/exercise_card.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/level_picker.dart';
import 'package:brain_crown/screens/classic/round_view.dart';
import 'package:brain_crown/screens/classic/score_page.dart';
import 'package:brain_crown/screens/classic/swap_sheet.dart';
import 'package:brain_crown/screens/classic/unlocked_page.dart';
import 'package:brain_crown/screens/lesson_page.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/professor_says.dart';
import 'package:brain_crown/widgets/quit_sheet.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_crown/widgets/transitions.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A day in the Classic mode, from its four exercises to the brain, or one
/// exercise by itself.
class ClassicScreen extends ConsumerStatefulWidget {
  const new({this.single, super.key});

  /// The exercise to play by itself, or null for a day.
  final Exercise? single;

  @override
  ConsumerState<ClassicScreen> createState() => _ClassicScreenState();
}

class _ClassicScreenState extends ConsumerState<ClassicScreen> {
  static const _allExercises = '/classic/exercises';

  late final NotifierProvider<ClassicGame, ClassicState> _game =
      classicGameProvider(widget.single);
  bool _isAsking = false;

  void _leave() => context.go(widget.single == null ? '/' : _allExercises);

  /// Only a round that is running can be lost.
  Future<void> _askToQuit() async {
    if (_isAsking) return;
    if (ref.read(_game).stage != ClassicStage.round) return _leave();
    setState(() => _isAsking = true);
    final wantsToStop = await askToStop(
      context,
      widget.single == null && ref.read(_game).finished.isNotEmpty
          ? say(
              'You will lose this round. The rounds before it are saved.',
              'ستخسر هذه الجولة. الجولات السابقة محفوظة.',
            )
          : say('You will lose this round.', 'ستخسر هذه الجولة.'),
    );
    if (!mounted) return;
    if (wantsToStop) return _leave();
    setState(() => _isAsking = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_game);
    final game = ref.watch(_game.notifier);
    final isSingle = widget.single != null;
    void quit() => unawaited(_askToQuit());
    void showExercises() => context.go(_allExercises);
    return PopScope(
      canPop: state.stage != ClassicStage.round,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) quit();
      },
      child: PartSwitcher(
        child: KeyedSubtree(
          key: ValueKey((state.stage, state.finished.length)),
          child: switch (state.stage) {
            ClassicStage.start => ClassicStart(
              state: state,
              onStart: game.start,
              swapsFor: game.swapsFor,
              onSwap: game.swapIn,
              onExercises: showExercises,
              onQuit: quit,
            ),
            ClassicStage.intro => ExerciseIntro(
              exercise: state.exercise,
              place: isSingle ? null : state.place,
              onGo: game.go,
              onQuit: quit,
            ),
            ClassicStage.round => RoundView(
              exercise: state.exercise,
              level: ref.read(progressProvider).classic.levelOf(state.exercise),
              isPaused: _isAsking,
              onFinished: game.finish,
              onAway: quit,
              onQuit: quit,
            ),
            ClassicStage.score => ScorePage(
              state: state,
              isSingle: isSingle,
              onNext: game.next,
              onQuit: quit,
            ),
            ClassicStage.brain => BrainPage(
              brain: ClassicBrain(state.finished),
              onExercises: showExercises,
              onUnlocked: state.news.unlocked.isEmpty
                  ? null
                  : game.showUnlocked,
              onQuit: quit,
            ),
            ClassicStage.unlocked => UnlockedPage(
              exercises: state.news.unlocked,
              onExercises: showExercises,
              onQuit: quit,
            ),
          },
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const new(this.onPressed);

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Transform.translate(
      offset: Offset(isRightToLeft(context) ? 12 : -12, 0),
      child: IconButton(
        onPressed: onPressed,
        tooltip: say('Back', 'رجوع'),
        iconSize: 30,
        icon: const Icon(Icons.close_rounded),
      ),
    ),
  );
}

/// The four exercises of the day, with the points of those that are done.
class ClassicStart extends ConsumerWidget {
  const new({
    required this.state,
    required this.onStart,
    required this.swapsFor,
    required this.onSwap,
    required this.onExercises,
    required this.onQuit,
    super.key,
  });

  final ClassicState state;
  final VoidCallback onStart;

  /// What an exercise can be swapped for today.
  final List<Exercise> Function(Exercise exercise) swapsFor;

  /// Plays another exercise of the same area today.
  final ValueChanged<Exercise> onSwap;
  final VoidCallback onExercises;
  final VoidCallback onQuit;

  Future<void> _swap(BuildContext context, Exercise exercise) async {
    final choice = await askToSwap(
      context,
      exercise: exercise,
      choices: swapsFor(exercise),
    );
    if (choice != null) onSwap(choice);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final classic = ref.watch(progressProvider.select((one) => one.classic));
    final finished = state.finished;
    return PageBody(
      footer: BigButton(
        label: finished.isEmpty ? say('Start', 'ابدأ') : say('Go on', 'تابع'),
        onPressed: onStart,
      ),
      children: [
        _CloseButton(onQuit),
        ProfessorSays(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                say('Classic', 'الكلاسيكي'),
                style: text.headlineMedium!.copyWith(color: Palette.ink),
              ),
              if (ref.watch(progressProvider.select((one) => one.name))
                  case final name?)
                OneLine(
                  calling(name, say('Ready?', 'مستعد؟')),
                  style: text.titleMedium!.copyWith(color: Palette.ink),
                ),
              Text(
                say(
                  'Four rounds of 45 seconds, one for each part of your brain. '
                      'A wrong answer costs 2 seconds. '
                      'Finish all four to keep your streak.',
                  'أربع جولات، كل منها 45 ثانية، واحدة لكل جزء من عقلك. '
                      'الإجابة الخاطئة تكلّفك ثانيتين. '
                      'أكمل الأربع لتحافظ على أيامك المتتالية.',
                ),
                style: text.bodySmall!.copyWith(color: Palette.ink),
              ),
            ],
          ),
        ),
        const PageGap(),
        // One sheet, because single cards look like buttons.
        PaperCard(
          child: Column(
            spacing: 16,
            children: [
              for (final (place, exercise) in state.exercises.indexed)
                AnimatedSwitcher(
                  duration: lessMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  child: ExerciseLine(
                    key: ValueKey(exercise),
                    exercise,
                    detail: [
                      exercise.area.title,
                      classic.levelOf(exercise).title,
                    ].join(comma),
                    trailing: place < finished.length
                        ? _Done(finished[place].score)
                        : swapsFor(exercise).isEmpty
                        ? null
                        : IconButton.filled(
                            onPressed: () =>
                                unawaited(_swap(context, exercise)),
                            tooltip: say(
                              'Swap ${exercise.title}',
                              'استبدل ${exercise.title}',
                            ),
                            icon: const Icon(Icons.swap_horiz_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: Palette.wall,
                              foregroundColor: Palette.background,
                              iconSize: 26,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
        const PageGap(),
        BigButton.quiet(
          label: say('All exercises', 'كل التمارين'),
          onPressed: onExercises,
        ),
      ],
    );
  }
}

/// The points of a round that is over.
class _Done extends StatelessWidget {
  const new(this.score);

  final int score;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Text(
        '$score',
        semanticsLabel: say(
          'Done, $score points',
          'انتهت، ${Arabic.points(score)}',
        ),
        style: plainStyle(18, Palette.ink),
      ),
      const Icon(
        Icons.check_circle_rounded,
        color: Palette.background,
        size: 26,
      ),
    ],
  );
}

/// The rule of an exercise, with an example that plays itself.
class ExerciseIntro extends ConsumerWidget {
  const new({
    required this.exercise,
    required this.place,
    required this.onGo,
    required this.onQuit,
    super.key,
  });

  final Exercise exercise;

  /// Which round of the day it is, counted from 0. Null for an exercise by
  /// itself.
  final int? place;
  final VoidCallback onGo;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(
      progressProvider.select((one) => one.classic.levelOf(exercise)),
    );
    return LessonPage(
      area: exercise.area,
      title: exercise.title,
      rule: exercise.ruleAt(level),
      note: switch (place) {
        final place? => say(
          'Round ${place + 1} of ${ClassicProgress.roundsPerDay}',
          'الجولة ${place + 1} من ${ClassicProgress.roundsPerDay}',
        ),
        null => say('45 seconds', '45 ثانية'),
      },
      example: ClassicExample(exercise),
      mostExampleHeight: 200,
      choice: LevelPicker(exercise),
      coachWidth: 140,
      onGo: onGo,
      onQuit: onQuit,
    );
  }
}
