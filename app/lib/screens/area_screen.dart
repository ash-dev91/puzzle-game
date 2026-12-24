import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/growth_bar.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How far one area has come, and what to do next.
class AreaScreen extends ConsumerWidget {
  const new(this.area, {super.key});

  final Area area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final progress = ref.watch(progressProvider);
    final own = progress.areas[area]!;
    return SimplePage(
      title: area.title,
      spacing: 14,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: BrainView(
              light: {
                for (final one in Area.values)
                  one: one == area ? 0.15 + 0.85 * own.growth / 100 : 0,
              },
              lessMotion: lessMotionOf(context),
              label: '${area.title}, ${own.growth.floor()} percent lit',
            ),
          ),
        ),
        Text(
          '${own.level.title} level, ${own.growth.floor()}% lit',
          textAlign: TextAlign.center,
          style: text.titleMedium,
        ),
        GrowthBar(own),
        const SizedBox(height: 6),
        Text(
          'Practise at step ${own.step} of $lastStep',
          style: text.titleMedium,
        ),
        Text(
          'Each step is a little harder. Right answers move you up.',
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        for (final puzzle in Puzzle.of(area))
          BigButton(
            label: puzzle.title,
            detail: bestPractice(progress.bestPractice[puzzle]),
            colour: area.colour,
            onPressed: () => context.go(practiceRoute(puzzle)),
          ),
        const SizedBox(height: 6),
        _TrialPart(own),
      ],
    );
  }
}

/// The button for the next trial, or what is still missing for it.
class _TrialPart extends StatelessWidget {
  const new(this.own);

  final AreaProgress own;

  @override
  Widget build(BuildContext context) {
    final trial = Trial.from(own.level);
    if (trial != null && own.openTrial == trial) {
      return BigButton(
        label: 'Take the ${trial.target.title} trial',
        detail: trialRule(trial),
        onPressed: () => context.go('/practise/${own.area.key}/trial'),
      );
    }
    return Text(
      trialHint(own),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium!
          .copyWith(color: Palette.quietText),
    );
  }
}
