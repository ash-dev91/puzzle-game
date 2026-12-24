import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/week_chart.dart';
import 'package:brain_crown/language.dart';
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
      title: say('Weekly brain report', 'تقرير العقل الأسبوعي'),
      spacing: 12,
      children: [
        Text(
          [
            say(
              '${weekInWords(monday)}. Your average scores in the daily tests',
              '${weekInWords(monday)}. متوسط نتائجك في الاختبارات اليومية',
            ),
            if (report.changes != null)
              say(
                ', and the change since the week before',
                '، والتغيّر منذ الأسبوع السابق',
              ),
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
          say(
            '${weakest.title} was your lowest area that week. A practice there '
                'helps the most.',
            '${weakest.title} أضعف مجالاتك في ذلك الأسبوع. '
                'التدريب عليه يفيدك أكثر من غيره.',
          ),
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        BigButton(
          label: say('Practise ${weakest.title}', 'تدرّب على ${weakest.title}'),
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
      > 0 => say('up $points points', 'ارتفاع ${Arabic.points(points)}'),
      < 0 => say('down ${-points} points', 'انخفاض ${Arabic.points(-points)}'),
      _ => say('no change', 'بلا تغيير'),
    },
    excludeSemantics: true,
    child: Text(
      switch (points) {
        > 0 => leftToRight('+$points'),
        < 0 => leftToRight('−${-points}'),
        _ => leftToRight('±0'),
      },
      style: Theme.of(context).textTheme.bodyMedium!
          .copyWith(color: Palette.quietText),
    ),
  );
}
