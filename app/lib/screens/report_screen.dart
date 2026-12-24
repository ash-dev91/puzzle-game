import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/week_chart.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How each area did in the week that starts on a Monday, and one tip.
class ReportScreen extends ConsumerWidget {
  const new(this.monday, {super.key});

  final Day monday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final results = ref.watch(progressProvider.select((one) => one.results));
    final report = WeeklyReport.of(results, monday)!;
    final weakest = report.weakest;
    return SimplePage(
      title: 'Weekly brain report',
      spacing: 12,
      children: [
        Text(
          [
            '${weekInWords(monday)}. Your average scores in the daily tests',
            if (report.changes != null)
              ', and the change since the week before',
            '.',
          ].join(),
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        for (final area in Area.values)
          _AreaWeek(
            area: area,
            scores: report.scores[area]!,
            average: report.averages[area]!,
            change: report.changes?[area],
          ),
        const SizedBox(height: 4),
        Text(
          '${weakest.title} was your lowest area that week. A practice there '
          'helps the most.',
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        BigButton(
          label: 'Practise ${weakest.title}',
          colour: weakest.colour,
          onPressed: () => context.go('/practise/${weakest.key}'),
        ),
      ],
    );
  }
}

class _AreaWeek extends StatelessWidget {
  const new({
    required this.area,
    required this.scores,
    required this.average,
    required this.change,
  });

  final Area area;
  final List<double?> scores;
  final double average;
  final double? change;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final change = this.change?.round();
    return InfoCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        spacing: 10,
        children: [
          MergeSemantics(
            child: Row(
              spacing: 8,
              children: [
                AreaIcon(area, colour: area.colour),
                Expanded(child: OneLine(area.title, style: text.labelLarge)),
                Text('${average.round()}%', style: text.titleMedium),
                if (change != null) _Change(change),
              ],
            ),
          ),
          WeekChart(area: area, scores: scores),
        ],
      ),
    );
  }
}

/// The change since the week before, such as an arrow and `+5`.
class _Change extends StatelessWidget {
  const new(this.points);

  final int points;

  @override
  Widget build(BuildContext context) => Semantics(
    label: switch (points) {
      > 0 => 'up $points points',
      < 0 => 'down ${-points} points',
      _ => 'no change',
    },
    excludeSemantics: true,
    child: Text(
      switch (points) {
        > 0 => '+$points',
        < 0 => '−${-points}',
        _ => '±0',
      },
      style: Theme.of(context).textTheme.bodyMedium!
          .copyWith(color: Palette.quietText),
    ),
  );
}
