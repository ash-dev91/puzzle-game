import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/reminders.dart';
import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The date may have changed while the app was away.
    _lifecycle = AppLifecycleListener(
      onShow: () => setState(() => ref.invalidate(reminderTimesProvider)),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final progress = ref.watch(progressProvider);
    final today = ref.read(progressProvider.notifier).today;
    final streak = progress.streak.shownOn(today);
    final lit = progress.growth.floor();
    final quiet = text.bodyMedium!.copyWith(color: Palette.quietText);
    return PageBody(
      children: [
        Row(
          children: [
            Expanded(child: OneLine(gameName, style: text.headlineSmall)),
            for (final (icon, name, route) in const [
              (Icons.calendar_month_rounded, 'Streak calendar', '/calendar'),
              (Icons.workspace_premium_rounded, 'Medals and badges', '/medals'),
              (Icons.settings_rounded, 'Settings', '/settings'),
            ])
              IconButton(
                onPressed: () => context.go(route),
                tooltip: name,
                iconSize: 28,
                color: Palette.quietText,
                icon: Icon(icon),
              ),
          ],
        ),
        Text(
          [
            '${progress.level.title} level',
            if (streak > 0) '$streak-day streak',
          ].join(', '),
          style: quiet,
        ),
        const SizedBox(height: 10),
        LightGlide(
          light: {
            for (final area in progress.areas.values)
              area.area: 0.15 + 0.85 * area.growth / 100,
          },
          builder: (context, light) => BrainView(
            light: light,
            leader: progress.strongest,
            lessMotion: lessMotionOf(context),
            label: 'Your brain, $lit percent lit',
          ),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Glide(
            value: lit.toDouble(),
            duration: const Duration(milliseconds: 1300),
            curve: const Interval(0.25, 1, curve: Curves.easeInOutCubic),
            builder: (context, shown) => Text(
              'Your brain is ${shown.round()}% lit',
              textAlign: TextAlign.center,
              style: quiet,
            ),
          ),
        ),
        const PageGap(),
        _TestButton(progress: progress, today: today),
        const SizedBox(height: 18),
        _LastSevenDays(progress: progress, today: today),
        const SizedBox(height: 18),
        _ClassicButton(classic: progress.classic, today: today),
        const PageGap(),
        Text('Practise one area', style: text.titleMedium),
        const SizedBox(height: 12),
        _PracticeGrid(progress),
        const SizedBox(height: 10),
        BigButton.quiet(
          label: 'Challenge a friend',
          onPressed: () => context.go('/challenge'),
        ),
      ],
    );
  }
}

class _TestButton extends StatelessWidget {
  const new({required this.progress, required this.today});

  final Progress progress;
  final Day today;

  @override
  Widget build(BuildContext context) {
    if (progress.results[today] case final result?) {
      return BigButton(
        label: 'See today’s brain',
        detail: '${result.overall.round()}% overall. New test tomorrow',
        minHeight: 80,
        onPressed: () => context.go('/result/$today'),
      );
    }
    final answered = progress.runOn(today)?.outcomes.length ?? 0;
    return BigButton(
      label: answered == 0 ? 'Start today’s test' : 'Continue today’s test',
      detail: answered == 0
          ? '4 puzzles, about 3 minutes'
          : '$answered of ${DailyTest.length} questions done',
      minHeight: 80,
      onPressed: () => context.go('/test'),
    );
  }
}

class _ClassicButton extends StatelessWidget {
  const new({required this.classic, required this.today});

  final ClassicProgress classic;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final rounds = classic.roundsOn(today);
    final (label, detail) = switch (rounds.length) {
      0 => ('Play Classic', 'Four quick rounds, 4 minutes'),
      _ when classic.isFinished(today) => (
        'See your Classic brain',
        '${withComma(ClassicBrain(rounds).total)} points today. '
            'New rounds tomorrow',
      ),
      final done => (
        'Go on with Classic',
        '$done of ${ClassicProgress.roundsPerDay} rounds done',
      ),
    };
    return BigButton.quiet(
      label: label,
      detail: detail,
      onPressed: () => context.go('/classic'),
    );
  }
}

/// A dot for each of the last seven days, filled when the player finished the
/// test or the Classic rounds.
class _LastSevenDays extends StatelessWidget {
  const new({required this.progress, required this.today});

  final Progress progress;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!;
    return Row(
      children: [
        for (var day = today + -6; !(day > today); day += 1)
          Expanded(
            child: Semantics(
              label: [
                weekdayNames[day.weekday - 1],
                if (!progress.isPlayedOn(day)) 'not',
                'played',
              ].join(' '),
              excludeSemantics: true,
              child: Column(
                spacing: 5,
                children: [
                  _DayDot(
                    isPlayed: progress.isPlayedOn(day),
                    isToday: day == today,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      weekdayNames[day.weekday - 1],
                      style: style.copyWith(
                        color: day == today ? Palette.text : Palette.quietText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DayDot extends StatelessWidget {
  const new({required this.isPlayed, required this.isToday});

  final bool isPlayed;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Pop(
    trigger: isPlayed ? isPlayed : null,
    delay: const Duration(milliseconds: 700),
    size: 0.35,
    child: Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isPlayed
            ? Palette.text
            : isToday
            ? null
            : Palette.unlit,
        border: isToday ? Border.all(color: Colors.white, width: 3) : null,
      ),
      child: isPlayed
          ? const Icon(Icons.check_rounded, size: 20, color: Palette.ink)
          : null,
    ),
  );
}

class _PracticeGrid extends StatelessWidget {
  const new(this.progress);

  final Progress progress;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 10,
    children: [
      for (final pair in const [
        [Area.logic, Area.calculation],
        [Area.memory, Area.visual],
      ])
        IntrinsicHeight(
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final area in pair)
                Expanded(
                  child: _PracticeCard(
                    area,
                    hasTrial: progress.areas[area]!.openTrial != null,
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

class _PracticeCard extends ConsumerWidget {
  const new(this.area, {required this.hasTrial});

  final Area area;

  /// Whether a trial is open in this area.
  final bool hasTrial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = Theme.of(context).textTheme.labelLarge!
        .copyWith(color: Palette.ink);
    return Semantics(
      button: true,
      child: Pressable(
        child: Material(
          color: area.colour,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              ref.read(feedbackProvider).tap();
              context.go('/area/${area.key}');
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  spacing: 9,
                  children: [
                    AreaIcon(area, colour: Palette.ink),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(area.title, style: style),
                            if (hasTrial)
                              Text(
                                'Trial open',
                                style: style.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
