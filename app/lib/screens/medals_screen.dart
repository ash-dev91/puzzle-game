import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Everything won, and how to win the rest.
class MedalsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final progress = ref.watch(progressProvider);
    return SimplePage(
      title: 'Medals and badges',
      spacing: 10,
      children: [
        Text('Practice medals', style: text.titleMedium),
        Text(
          'Each puzzle has its own medal, for your best practice.',
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        for (final area in Area.values)
          for (final puzzle in Puzzle.of(area))
            _MedalRow(puzzle: puzzle, best: progress.bestPractice[puzzle] ?? 0),
        const SizedBox(height: 8),
        Text('Classic medals', style: text.titleMedium),
        Text(
          'Each exercise has a medal for every level.',
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        for (final exercise in Exercise.values)
          _ExerciseRow(exercise, progress.classic),
        const SizedBox(height: 8),
        Text(
          'Badges, ${progress.badges.length} of ${Badge.values.length}',
          style: text.titleMedium,
        ),
        for (final badge in Badge.values)
          _BadgeRow(badge: badge, wonOn: progress.badges[badge]),
      ],
    );
  }
}

class _MedalRow extends StatelessWidget {
  const new({required this.puzzle, required this.best});

  final Puzzle puzzle;
  final double best;

  @override
  Widget build(BuildContext context) {
    final medal = Medal.of(best);
    final next = Medal.nextAfter(best);
    return _AwardRow(
      icon: Icons.workspace_premium_rounded,
      colour: medal?.colour,
      title: medal == null ? puzzle.title : '${puzzle.title}, ${medal.name}',
      detail: [
        if (best > 0) 'Best: ${best.floor()} points.',
        if (next != null)
          '${next.points - best.floor()} more points for ${next.name}.'
        else
          'That is the highest medal.',
      ].join(' '),
      onTap: () => context.go('/practise/${puzzle.area.key}'),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const new(this.exercise, this.classic);

  final Exercise exercise;
  final ClassicProgress classic;

  @override
  Widget build(BuildContext context) {
    if (!classic.isUnlocked(exercise)) {
      return _AwardRow(
        icon: Icons.lock_rounded,
        colour: null,
        title: exercise.title,
        detail: '${exercise.opening}.',
      );
    }
    // The medal at the hardest level that has one.
    final won = Level.values.reversed
        .where((level) => classic.medalOf(exercise, level) != null)
        .firstOrNull;
    final medal = won == null ? null : classic.medalOf(exercise, won);
    final level = classic.levelOf(exercise);
    final best = classic.bestOf(exercise, level);
    final next = level.medalAfter(best);
    return _AwardRow(
      icon: Icons.workspace_premium_rounded,
      colour: medal?.colour,
      title: medal == null
          ? exercise.title
          : '${exercise.title}, ${medal.name} in ${won!.title}',
      detail: [
        if (best > 0) 'Best in ${level.title}: $best points.',
        if (next == null)
          'That is the highest medal.'
        else if (best > 0)
          '${level.pointsFor(next) - best} more points for ${next.name}.'
        else ...[
          '${next.title} in ${level.title}',
          'takes ${level.pointsFor(next)} points.',
        ],
      ].join(' '),
      onTap: () => context.go('/classic/exercises/${exercise.key}'),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  const new({required this.badge, required this.wonOn});

  final Badge badge;
  final Day? wonOn;

  static const Map<Badge, IconData> _icons = {
    Badge.firstLight: Icons.lightbulb_rounded,
    Badge.fullWeek: Icons.view_week_rounded,
    Badge.fullMonth: Icons.calendar_month_rounded,
    Badge.quickThinker: Icons.bolt_rounded,
    Badge.allRounder: Icons.balance_rounded,
    Badge.comeback: Icons.trending_up_rounded,
    Badge.fourCrowns: Icons.grid_view_rounded,
    Badge.fullColour: Icons.palette_rounded,
  };

  @override
  Widget build(BuildContext context) => _AwardRow(
    icon: _icons[badge]!,
    colour: wonOn == null ? null : Palette.calculation,
    title: badge.title,
    detail: switch (wonOn) {
      final day? => '${badge.howToWin}. Won on ${day.inFull}.',
      null => '${badge.howToWin}.',
    },
  );
}

/// One award. It is grey until [colour] is given.
class _AwardRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.colour,
    required this.title,
    required this.detail,
    this.onTap,
  });

  final IconData icon;
  final Color? colour;
  final String title;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Material(
        color: Palette.card,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 14,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colour ?? Palette.unlit,
                  child: Icon(
                    icon,
                    size: 28,
                    color: colour == null ? Palette.quietText : Palette.ink,
                    semanticLabel: colour == null ? 'Not won yet' : 'Won',
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.labelLarge),
                      Text(
                        detail,
                        style: text.bodySmall!.copyWith(
                          color: Palette.quietText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
