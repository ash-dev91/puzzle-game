import 'dart:math';

import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/bar.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PracticeScreen extends ConsumerWidget {
  const new(this.puzzle, {super.key});

  final Puzzle puzzle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(practiceGameProvider(puzzle));
    final game = ref.watch(practiceGameProvider(puzzle).notifier);
    final summary = game.summary;
    return GameScreen(
      state: state,
      game: game,
      introDetail: '${state.count} questions that follow your level',
      quitWarning: 'The points from this practice won’t be saved.',
      usesUpQuestion: false,
      exit: '/practise/${puzzle.area.key}',
      finished: summary == null
          ? const SizedBox.shrink()
          : PracticeResult(
              puzzle: puzzle,
              summary: summary,
              onPlayAgain: game.playAgain,
            ),
    );
  }
}

/// Points, the next medal and what grew.
class PracticeResult extends StatelessWidget {
  const new({
    required this.puzzle,
    required this.summary,
    required this.onPlayAgain,
    super.key,
  });

  final Puzzle puzzle;
  final PracticeSummary summary;
  final VoidCallback onPlayAgain;

  static const _countUp = Duration(milliseconds: 1000);

  /// What the practice did for the brain, or null when there is nothing to
  /// say.
  String? get _light {
    final PracticeSummary(:before, :after, :couldGrow) = summary;
    final title = puzzle.area.title;
    if (after.growth.floor() > before.growth.floor()) {
      return '$title is now ${after.growth.floor()}% lit';
    }
    if (after.growth > before.growth) return '$title got a little brighter';
    return couldGrow || before.growth >= before.level.ceiling
        ? null
        : 'Only the first practice in $title each day adds light';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final quiet = text.bodyLarge!.copyWith(color: Palette.quietText);
    final area = puzzle.area;
    final run = summary.run;
    // Cut off, never rounded up, like everywhere else: 149.6 is no medal yet.
    final points = run.score.floor();
    final best = max(run.score, summary.bestBefore);
    final medal = Medal.of(best);
    final hasWonMedal = medal != null && medal != Medal.of(summary.bestBefore);
    final next = Medal.nextAfter(best);
    final stepChange = summary.after.step - summary.before.step;
    return PageBody(
      children: [
        const SizedBox(height: 8),
        Text(
          puzzle.title,
          textAlign: TextAlign.center,
          style: text.titleLarge!.copyWith(color: area.chalk),
        ),
        const PageGap(),
        Glide(
          from: 0,
          value: points.toDouble(),
          duration: _countUp,
          builder: (context, shown) => Text(
            '${shown.round()}',
            textAlign: TextAlign.center,
            style: text.headlineLarge!.copyWith(fontSize: 88, height: 1),
            semanticsLabel: '$points',
          ),
        ),
        Text(
          summary.isNewBest ? 'points, your best yet' : 'points',
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          '${run.rightCount} of ${PracticeRun.length} right',
          textAlign: TextAlign.center,
          style: quiet,
        ),
        if (hasWonMedal) ...[
          const SizedBox(height: 18),
          Entrance(
            delay: _countUp,
            from: Offset.zero,
            scaleFrom: 0.6,
            curve: const Springy(),
            child: _MedalWon(medal),
          ),
        ],
        const PageGap(),
        if (next != null) ...[
          Glide(
            from: 0,
            value: best / next.points,
            duration: _countUp,
            builder: (context, shown) => Bar(
              value: shown,
              colour: area.colour,
              label:
                  'Best ${best.floor()} of ${next.points} points for '
                  '${next.name}',
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          switch ((medal, next)) {
            (_, final next?) =>
              '${next.points - best.floor()} more points for ${next.name}',
            (final medal?, _) => 'You have the ${medal.name} medal',
            _ => '',
          },
          textAlign: TextAlign.center,
          style: quiet,
        ),
        const SizedBox(height: 28),
        Text(
          switch (stepChange) {
            > 0 => 'Next time starts harder, at step ${summary.after.step}',
            < 0 => 'Next time starts easier, at step ${summary.after.step}',
            _ => 'You stay at step ${summary.after.step} of $lastStep',
          },
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        if (_light case final light?) ...[
          const SizedBox(height: 6),
          Text(light, textAlign: TextAlign.center, style: text.bodyLarge),
        ],
        const PageGap(),
        if (summary.after.openTrial case final trial?)
          BigButton(
            label: '${trial.target.title} trial is open',
            detail: trialRule(trial),
            onPressed: () => context.go('/practise/${area.key}'),
          )
        else
          BigButton(
            label: 'Play again',
            colour: area.colour,
            onPressed: onPlayAgain,
          ),
        const SizedBox(height: 10),
        BigButton.quiet(
          label: 'Back to home',
          onPressed: () => context.go('/'),
        ),
      ],
    );
  }
}

class _MedalWon extends StatelessWidget {
  const new(this.medal);

  final Medal medal;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 8,
    children: [
      Icon(Icons.workspace_premium_rounded, size: 30, color: medal.colour),
      Flexible(
        child: Text(
          'You won the ${medal.name} medal!',
          style: Theme.of(context).textTheme.titleMedium!
              .copyWith(color: medal.colour),
        ),
      ),
    ],
  );
}
