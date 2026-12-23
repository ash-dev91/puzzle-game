import 'dart:async';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/screens/classic/brain_page.dart';
import 'package:brain_crown/screens/classic/classic_example.dart';
import 'package:brain_crown/screens/classic/exercise_card.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/level_picker.dart';
import 'package:brain_crown/screens/classic/round_view.dart';
import 'package:brain_crown/screens/classic/score_page.dart';
import 'package:brain_crown/screens/puzzle/puzzle_intro.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/quit_sheet.dart';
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
          ? 'You will lose this round. The rounds before it are saved.'
          : 'You will lose this round.',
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
    alignment: Alignment.centerLeft,
    child: Transform.translate(
      offset: const Offset(-12, 0),
      child: IconButton(
        onPressed: onPressed,
        tooltip: 'Back',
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
    required this.onExercises,
    required this.onQuit,
    super.key,
  });

  final ClassicState state;
  final VoidCallback onStart;
  final VoidCallback onExercises;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final classic = ref.watch(progressProvider.select((one) => one.classic));
    final finished = state.finished;
    return PageBody(
      footer: BigButton(
        label: finished.isEmpty ? 'Start' : 'Go on',
        onPressed: onStart,
      ),
      children: [
        _CloseButton(onQuit),
        const SizedBox(height: 6),
        Text('Classic', style: text.headlineLarge),
        const SizedBox(height: 8),
        Text(
          'Four rounds of 45 seconds, one for each part of your brain. '
          'Finish all four to keep your streak.',
          style: text.bodyLarge!.copyWith(color: Palette.quietText),
        ),
        const PageGap(),
        for (final (place, exercise) in state.exercises.indexed) ...[
          if (place > 0) const SizedBox(height: 10),
          ExerciseCard(
            exercise,
            detail:
                '${exercise.area.title}, '
                '${classic.levelOf(exercise).title}',
            trailing: place < finished.length
                ? _Done(finished[place].score)
                : null,
          ),
        ],
        const PageGap(),
        BigButton.quiet(label: 'All exercises', onPressed: onExercises),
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
        semanticsLabel: 'Done, $score points',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const Icon(Icons.check_circle_rounded, color: Palette.text, size: 26),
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
    final text = Theme.of(context).textTheme;
    final area = exercise.area;
    final level = ref.watch(
      progressProvider.select((one) => one.classic.levelOf(exercise)),
    );
    return PageBody(
      footer: BigButton(label: 'Go', colour: area.colour, onPressed: onGo),
      children: [
        _CloseButton(onQuit),
        const PageGap(),
        SizedBox(
          height: exampleHeight(context, most: ClassicExample.size.height),
          child: ClassicExample(exercise),
        ),
        const PageGap(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            AreaIcon(area, colour: area.colour),
            Flexible(
              child: Text(
                [
                  area.title,
                  if (place case final place?)
                    'round ${place + 1} of ${ClassicProgress.roundsPerDay}',
                ].join(', '),
                style: text.titleMedium!.copyWith(color: area.colour),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        OneLine(
          exercise.title,
          style: text.headlineLarge,
          alignment: Alignment.center,
        ),
        const SizedBox(height: 10),
        Text(
          exercise.ruleAt(level),
          textAlign: TextAlign.center,
          style: text.titleMedium!.copyWith(fontWeight: FontWeight.w500),
        ),
        const PageGap(),
        LevelPicker(exercise),
        const SizedBox(height: 8),
      ],
    );
  }
}
