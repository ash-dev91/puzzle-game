import 'dart:async';

import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/screens/classic/brain_page.dart';
import 'package:brain_crown/screens/classic/classic_example.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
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

/// A day in the Classic mode, from its four exercises to the brain.
class ClassicScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ClassicScreen> createState() => _ClassicScreenState();
}

class _ClassicScreenState extends ConsumerState<ClassicScreen> {
  bool _isAsking = false;

  /// Whether stopping now loses something.
  bool _isUnderWay(ClassicState state) => switch (state.stage) {
    ClassicStage.start || ClassicStage.brain => false,
    ClassicStage.intro => state.finished.isNotEmpty,
    ClassicStage.round || ClassicStage.score => true,
  };

  Future<void> _askToQuit() async {
    if (_isAsking) return;
    if (!_isUnderWay(ref.read(classicGameProvider))) return context.go('/');
    setState(() => _isAsking = true);
    final wantsToStop = await askToStop(
      context,
      'You will start again from the first exercise.',
    );
    if (!mounted) return;
    if (wantsToStop) return context.go('/');
    setState(() => _isAsking = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(classicGameProvider);
    final game = ref.watch(classicGameProvider.notifier);
    void quit() => unawaited(_askToQuit());
    return PopScope(
      canPop: !_isUnderWay(state),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) quit();
      },
      child: PartSwitcher(
        child: KeyedSubtree(
          key: ValueKey((state.stage, state.finished.length)),
          child: switch (state.stage) {
            ClassicStage.start => ClassicStart(
              onStart: game.start,
              onQuit: quit,
            ),
            ClassicStage.intro => ExerciseIntro(
              exercise: state.exercise,
              place: state.place,
              onGo: game.go,
              onQuit: quit,
            ),
            ClassicStage.round => RoundView(
              exercise: state.exercise,
              isPaused: _isAsking,
              onFinished: game.finish,
              onAway: quit,
              onQuit: quit,
            ),
            ClassicStage.score => ScorePage(
              rounds: state.finished,
              onNext: game.next,
            ),
            ClassicStage.brain => BrainPage(
              brain: ClassicBrain(state.finished),
              onPlayAgain: game.start,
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

/// The four exercises of the day.
class ClassicStart extends StatelessWidget {
  const new({required this.onStart, required this.onQuit, super.key});

  final VoidCallback onStart;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PageBody(
      footer: BigButton(label: 'Start', onPressed: onStart),
      children: [
        _CloseButton(onQuit),
        const SizedBox(height: 6),
        Text('Classic', style: text.headlineLarge),
        const SizedBox(height: 8),
        Text(
          'Four rounds of 45 seconds, one for each part of your brain. '
          'Answer as many as you can.',
          style: text.bodyLarge!.copyWith(color: Palette.quietText),
        ),
        const PageGap(),
        for (final (place, exercise) in Exercise.values.indexed) ...[
          if (place > 0) const SizedBox(height: 10),
          _ExerciseCard(exercise),
        ],
        const PageGap(),
        Text(
          'This is a first try-out. It doesn’t count for your streak or your '
          'brain yet.',
          textAlign: TextAlign.center,
          style: text.bodySmall!.copyWith(color: Palette.quietText),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const new(this.exercise);

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final area = exercise.area;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: area.colour,
                borderRadius: BorderRadius.circular(16),
              ),
              child: AreaIcon(area, colour: Palette.ink, size: 28),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.title, style: text.titleMedium),
                  Text(
                    area.title,
                    style: text.bodyMedium!.copyWith(color: area.colour),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The rule of an exercise, with an example that plays itself.
class ExerciseIntro extends StatelessWidget {
  const new({
    required this.exercise,
    required this.place,
    required this.onGo,
    required this.onQuit,
    super.key,
  });

  final Exercise exercise;

  /// Counted from 0.
  final int place;
  final VoidCallback onGo;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final area = exercise.area;
    return PageBody(
      footer: BigButton(label: 'Go', colour: area.colour, onPressed: onGo),
      children: [
        _CloseButton(onQuit),
        const PageGap(),
        SizedBox(
          height: exampleHeight(context, most: 300),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: ClassicExample(exercise),
            ),
          ),
        ),
        const PageGap(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            AreaIcon(area, colour: area.colour),
            Flexible(
              child: Text(
                area.title,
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
        const SizedBox(height: 12),
        Text(
          exercise.rule,
          textAlign: TextAlign.center,
          style: text.titleLarge!.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        Text(
          'Round ${place + 1} of ${Exercise.values.length}, 45 seconds',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        const PageGap(flex: 2),
      ],
    );
  }
}
