import 'dart:async';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The days with a finished test or a finished Classic day, a month at a time.
class CalendarScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late final Day _today = ref.read(progressProvider.notifier).today;

  /// The first day of the month on screen.
  late Day _month = Day(_today.year, _today.month, 1);

  void _turn(int months) =>
      setState(() => _month = Day(_month.year, _month.month + months, 1));

  /// Shows what the player did on [day]. They choose when there are two
  /// results.
  Future<void> _open(Day day) async {
    final progress = ref.read(progressProvider);
    final test = progress.results[day];
    final rounds = progress.classic.isFinished(day)
        ? progress.classic.roundsOn(day)
        : null;
    final testPath = '/result/$day';
    final classicPath = '/calendar/classic/$day';
    final path = test == null || rounds == null
        ? (test == null ? classicPath : testPath)
        : await showModalBottomSheet<String>(
            context: context,
            backgroundColor: Palette.background,
            isScrollControlled: true,
            barrierLabel: say('Close', 'إغلاق'),
            builder: (context) => _DaySheet(
              title: day.inFull,
              choices: [
                (
                  label: say('Daily test', 'الاختبار اليومي'),
                  detail: overallScore(test.overall),
                  path: testPath,
                ),
                (
                  label: say('Classic', 'الكلاسيكي'),
                  detail: pointsInWords(ClassicBrain(rounds).total),
                  path: classicPath,
                ),
              ],
            ),
          );
    if (path != null && mounted) context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final played = progress.playedDays;
    final first = played.fold(_today, (a, b) => b < a ? b : a);
    return SimplePage(
      title: say('Your streak', 'أيامك المتتالية'),
      spacing: 18,
      children: [
        Row(
          spacing: 10,
          children: [
            _Count(progress.streak.shownOn(_today), say('Now', 'الآن')),
            _Count(progress.streak.best, say('Best', 'الأفضل')),
            _Count(played.length, say('Played', 'أيام اللعب')),
          ],
        ),
        InfoCard(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 14),
          child: Column(
            children: [
              _MonthTitle(
                month: _month,
                onBack: _month > first ? () => _turn(-1) : null,
                onForward: _month + 31 > _today && _month.month == _today.month
                    ? null
                    : () => _turn(1),
              ),
              _MonthGrid(
                month: _month,
                today: _today,
                played: played,
                rests: Streak.restDays(played),
                onOpen: (day) => unawaited(_open(day)),
              ),
            ],
          ),
        ),
        const _Legend(),
        Text(
          say(
            'One missed day in a week is a rest day. It keeps your streak.',
            'اليوم الواحد الفائت في الأسبوع يوم راحة. لا يقطع أيامك المتتالية.',
          ),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: Palette.quietText),
        ),
        _ReportLink(today: _today, results: progress.results),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const new(this.count, this.name);

  final int count;
  final String name;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: MergeSemantics(
        child: InfoCard(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$count', style: text.headlineSmall),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  style: text.bodySmall!.copyWith(color: Palette.quietText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthTitle extends StatelessWidget {
  const new({
    required this.month,
    required this.onBack,
    required this.onForward,
  });

  final Day month;
  final VoidCallback? onBack;
  final VoidCallback? onForward;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: onBack,
        tooltip: say('Month before', 'الشهر السابق'),
        icon: const Icon(Icons.chevron_left_rounded),
      ),
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${monthNames[month.month - 1]} ${month.year}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      IconButton(
        onPressed: onForward,
        tooltip: say('Next month', 'الشهر التالي'),
        icon: const Icon(Icons.chevron_right_rounded),
      ),
    ],
  );
}

class _MonthGrid extends StatelessWidget {
  const new({
    required this.month,
    required this.today,
    required this.played,
    required this.rests,
    required this.onOpen,
  });

  final Day month;
  final Day today;
  final Set<Day> played;
  final Set<Day> rests;

  /// Opens a day that was played.
  final ValueChanged<Day> onOpen;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: Palette.quietText);
    final next = Day(month.year, month.month + 1, 1);
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final letter in weekdayLetters)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(letter, style: style),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (
          var monday = WeeklyReport.weekOf(month);
          monday < next;
          monday += 7
        )
          Row(
            children: [
              for (var day = monday; day < monday + 7; day += 1)
                Expanded(
                  child: day.month != month.month
                      ? const SizedBox()
                      : _DayCell(
                          day: day,
                          isToday: day == today,
                          isPlayed: played.contains(day),
                          isRest: rests.contains(day),
                          onOpen: onOpen,
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const new({
    required this.day,
    required this.isToday,
    required this.isPlayed,
    required this.isRest,
    required this.onOpen,
  });

  final Day day;
  final bool isToday;
  final bool isPlayed;
  final bool isRest;
  final ValueChanged<Day> onOpen;

  @override
  Widget build(BuildContext context) {
    final cell = Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: DecoratedBox(
        decoration: _decoration,
        child: SizedBox.square(
          dimension: 38,
          child: Center(
            child: MediaQuery.withNoTextScaling(
              child: Text(
                '${day.dayOfMonth}',
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: isPlayed ? Palette.ink : Palette.text,
                  fontWeight: isPlayed ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      label: [
        day.inWords,
        if (isToday) say('today', 'اليوم'),
        if (isPlayed) say('played', 'لعبت'),
        if (isRest) say('rest day', 'يوم راحة'),
      ].join(comma),
      button: isPlayed,
      excludeSemantics: true,
      child: Center(
        child: isPlayed
            ? InkResponse(onTap: () => onOpen(day), child: cell)
            : cell,
      ),
    );
  }

  BoxDecoration get _decoration => BoxDecoration(
    shape: BoxShape.circle,
    color: isPlayed
        ? Palette.text
        : isRest
        ? Palette.unlit
        : null,
    border: isToday && !isPlayed
        ? Border.all(color: Palette.text, width: 2.5)
        : null,
  );
}

/// Asks which of two results of a day to show.
class _DaySheet extends StatelessWidget {
  const new({required this.title, required this.choices});

  final String title;
  final List<({String label, String detail, String path})> choices;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          for (final (:label, :detail, :path) in choices)
            BigButton.quiet(
              label: label,
              detail: detail,
              onPressed: () => Navigator.pop(context, path),
            ),
        ],
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 22,
    runSpacing: 6,
    children: [
      _LegendItem(Palette.text, say('Played', 'لعبت')),
      _LegendItem(Palette.unlit, say('Rest day', 'يوم راحة')),
    ],
  );
}

class _LegendItem extends StatelessWidget {
  const new(this.colour, this.name);

  final Color colour;
  final String name;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(shape: BoxShape.circle, color: colour),
      ),
      Text(
        name,
        style: Theme.of(context).textTheme.bodySmall!
            .copyWith(color: Palette.quietText),
      ),
    ],
  );
}

/// Opens the newest weekly report, or says when there will be one.
class _ReportLink extends StatelessWidget {
  const new({required this.today, required this.results});

  final Day today;
  final Map<Day, TestResult> results;

  @override
  Widget build(BuildContext context) {
    final monday = WeeklyReport.lastWeek(today);
    if (WeeklyReport.of(results, monday) == null) {
      return Text(
        say(
          'You get a brain report on Monday after a week with at least '
              '${WeeklyReport.testsNeeded} daily tests.',
          'يصلك تقرير عن عقلك يوم الاثنين بعد أسبوع لا تقل فيه الاختبارات '
              'اليومية عن ${WeeklyReport.testsNeeded}.',
        ),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium!
            .copyWith(color: Palette.quietText),
      );
    }
    return BigButton(
      label: say('Weekly brain report', 'تقرير العقل الأسبوعي'),
      detail: weekInWords(monday),
      onPressed: () => context.go('/calendar/report/$monday'),
    );
  }
}
