import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/growth_bar.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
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
    final best = progress.bestPractice[area];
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
              lessMotion: lessMotionOf(context, ref),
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
        const SizedBox(height: 2),
        InfoCard(
          child: Column(
            spacing: 10,
            children: [
              _Fact('Difficulty', 'Step ${own.step} of $lastStep'),
              _Fact(
                'Best practice',
                best == null ? 'None yet' : '${best.round()} points',
              ),
              _Fact('Medal', Medal.of(best ?? 0)?.title ?? 'None yet'),
            ],
          ),
        ),
        BigButton(
          label: 'Practise',
          detail: '${PracticeRun.length} questions that follow your level',
          colour: area.colour,
          onPressed: () => context.go('/area/${area.key}/practice'),
        ),
        _TrialPart(own),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const new(this.name, this.value);

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: OneLine(
              name,
              style: text.bodyMedium!.copyWith(color: Palette.quietText),
            ),
          ),
          Expanded(
            child: OneLine(
              value,
              style: text.labelLarge,
              alignment: Alignment.centerRight,
            ),
          ),
        ],
      ),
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
        onPressed: () => context.go('/area/${own.area.key}/trial'),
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
