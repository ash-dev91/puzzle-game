import 'dart:math';

import 'package:brain_crown/flow/practice_game.dart';
import 'package:brain_crown/language.dart';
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
      introDetail: say(
        '${state.count} questions that follow your level',
        '${Arabic.questions(state.count)} تناسب مستواك',
      ),
      quitWarning: say(
        'The points from this practice won’t be saved.',
        'لن تُحفظ نقاط هذا التدريب.',
      ),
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
      final lit = after.growth.floor();
      return say(
        '$title is now $lit% lit',
        '$title: مضاء الآن ${percent(lit)}',
      );
    }
    if (after.growth > before.growth) {
      return say('$title got a little brighter', 'ازداد نور $title قليلًا');
    }
    return couldGrow || before.growth >= before.level.ceiling
        ? null
        : say(
            'Only the first practice in $title each day adds light',
            'أول تدريب كل يوم في $title هو وحده الذي يضيف نورًا',
          );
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
          summary.isNewBest
              ? say(
                  'points, your best yet',
                  '${Arabic.pointWord(points)}، أفضل نتيجة لك',
                )
              : say('points', Arabic.pointWord(points)),
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          say(
            '${run.rightCount} of ${PracticeRun.length} right',
            '${run.rightCount} من ${PracticeRun.length} صحيحة',
          ),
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
              label: say(
                'Best ${best.floor()} of ${next.points} points for '
                    '${next.name}',
                'أفضل نتيجة ${best.floor()} من ${next.points} نقطة '
                    'للميدالية ال${next.title}',
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          switch ((medal, next)) {
            (_, final next?) => morePoints(next.points - best.floor(), next),
            (final medal?, _) => say(
              'You have the ${medal.name} medal',
              'لديك الميدالية ال${medal.title}',
            ),
            _ => '',
          },
          textAlign: TextAlign.center,
          style: quiet,
        ),
        const SizedBox(height: 28),
        Text(
          switch (stepChange) {
            > 0 => say(
              'Next time starts harder, at step ${summary.after.step}',
              'تبدأ المرة القادمة أصعب، عند الدرجة ${summary.after.step}',
            ),
            < 0 => say(
              'Next time starts easier, at step ${summary.after.step}',
              'تبدأ المرة القادمة أسهل، عند الدرجة ${summary.after.step}',
            ),
            _ => say(
              'You stay at step ${summary.after.step} of $lastStep',
              'تبقى عند الدرجة ${summary.after.step} من $lastStep',
            ),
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
            label: trialIsOpen(trial),
            detail: trialRule(trial),
            onPressed: () => context.go('/practise/${area.key}'),
          )
        else
          BigButton(
            label: say('Play again', 'العب مجددًا'),
            colour: area.colour,
            onPressed: onPlayAgain,
          ),
        const SizedBox(height: 10),
        BigButton.quiet(
          label: say('Back to home', 'العودة إلى الرئيسية'),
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
          say(
            'You won the ${medal.name} medal!',
            'فزت بالميدالية ال${medal.title}!',
          ),
          style: Theme.of(context).textTheme.titleMedium!
              .copyWith(color: medal.colour),
        ),
      ),
    ],
  );
}
