import 'package:brain_crown/data/progress.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/reminders.dart';
import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/school.dart';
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
    final trial = [
      for (final area in progress.areas.values)
        if (area.openTrial != null) area,
    ].firstOrNull;
    final rounds = progress.classic.roundsOn(today);
    final (classicLabel, classicDetail) = switch (rounds.length) {
      0 => (
        say('Play Classic', 'العب الكلاسيكي'),
        say('Four quick rounds', 'أربع جولات سريعة'),
      ),
      _ when progress.classic.isFinished(today) => (
        say('Classic brain', 'العقل الكلاسيكي'),
        say(
          '${withComma(ClassicBrain(rounds).total)} points today',
          '${Arabic.points(ClassicBrain(rounds).total)} اليوم',
        ),
      ),
      final done => (
        say('Go on with Classic', 'تابع الكلاسيكي'),
        say(
          '$done of ${ClassicProgress.roundsPerDay} rounds done',
          'أنهيت $done من ${ClassicProgress.roundsPerDay} جولات',
        ),
      ),
    };
    final growth = MediaQuery.textScalerOf(context).scale(10) / 10;
    final isShort =
        MediaQuery.heightOf(context) -
            MediaQuery.viewPaddingOf(context).vertical <
        800;
    return PageBody(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      footer: const _Tray(),
      // The professor stands right behind it.
      footerGap: 0,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OneLine(
                    gameName,
                    style: text.headlineLarge!.copyWith(fontSize: 44),
                  ),
                  const Mirrored(
                    child: CustomPaint(
                      size: Size(200, 8),
                      painter: _Underline(),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => context.go('/settings'),
              tooltip: say('Settings', 'الإعدادات'),
              iconSize: 30,
              color: Palette.text,
              icon: const Icon(Icons.settings_rounded),
            ),
          ],
        ),
        SizedBox(height: isShort ? 4 : 12),
        _BrainRow(progress: progress, streak: streak),
        PageGap(least: isShort ? 12 : 38),
        _TestButton(progress: progress, today: today),
        SizedBox(height: isShort ? 12 : 20),
        _LastSevenDays(progress: progress, today: today),
        PageGap(least: isShort ? 6 : 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 34),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: isShort ? 0 : 4,
                  children: [
                    _MenuLine(
                      label: classicLabel,
                      detail: classicDetail,
                      icon: Icons.timer_outlined,
                      colour: const Color(0xFFC09AE6),
                      route: '/classic',
                      height: isShort ? 48 : 54,
                    ),
                    _MenuLine(
                      label: say('Practise', 'تدرّب'),
                      detail: trial == null
                          ? say('Pick one area', 'اختر مجالًا واحدًا')
                          : say('Trial open', 'اختبار الترقية مفتوح'),
                      icon: Icons.extension_rounded,
                      colour: Palette.logic,
                      route: '/practise',
                      height: isShort ? 48 : 54,
                    ),
                    _MenuLine(
                      label: say('Challenge', 'تحدَّ'),
                      detail: say('Play a friend', 'العب مع صديق'),
                      icon: Icons.people_alt_rounded,
                      colour: Palette.memory,
                      route: '/challenge',
                      height: isShort ? 48 : 54,
                    ),
                    _MenuLine(
                      label: say('Calendar', 'التقويم'),
                      detail: say(
                        'Streak and report',
                        'أيامك المتتالية والتقرير',
                      ),
                      icon: Icons.calendar_month_rounded,
                      colour: Palette.calculation,
                      route: '/calendar',
                      height: isShort ? 48 : 54,
                    ),
                    _MenuLine(
                      label: say('Medals', 'الميداليات'),
                      detail: say('What you have won', 'ما فزت به'),
                      icon: Icons.workspace_premium_rounded,
                      colour: Palette.visual,
                      route: '/medals',
                      height: isShort ? 48 : 54,
                    ),
                  ],
                ),
              ),
            ),
            // Large words need more of his room.
            SizedBox(
              width: growth > 1.1 ? 118 : 160,
              child: Column(
                children: [
                  if (progress.name case final name?) _Greeting(name),
                  const Coach(),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// What the professor says above his head.
class _Greeting extends StatelessWidget {
  const new(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PaperCard(
        hasCorners: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: OneLine(
          calling(name, say('Hi!', 'مرحبًا!')),
          alignment: Alignment.center,
          style: Theme.of(context).textTheme.titleMedium!
              .copyWith(color: Palette.ink),
        ),
      ),
      const CustomPaint(size: Size(20, 14), painter: SpeechTail()),
    ],
  );
}

/// The brain, and what it has come to.
class _BrainRow extends StatelessWidget {
  const new({required this.progress, required this.streak});

  final Progress progress;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lit = progress.growth.floor();
    return Row(
      spacing: 14,
      children: [
        Expanded(
          flex: 13,
          child: LightGlide(
            light: {
              for (final area in progress.areas.values)
                area.area: 0.15 + 0.85 * area.growth / 100,
            },
            builder: (context, light) => BrainView(
              light: light,
              leader: progress.strongest,
              lessMotion: lessMotionOf(context),
              label: say(
                'Your brain, $lit percent lit',
                'عقلك، مضاء بنسبة $lit بالمئة',
              ),
            ),
          ),
        ),
        Expanded(
          flex: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              ExcludeSemantics(
                child: Glide(
                  value: lit.toDouble(),
                  duration: const Duration(milliseconds: 1300),
                  curve: const Interval(0.25, 1, curve: Curves.easeInOutCubic),
                  builder: (context, shown) => OneLine(
                    say(
                      '${shown.round()}% lit',
                      'مضاء ${percent(shown.round())}',
                    ),
                    style: text.headlineLarge,
                  ),
                ),
              ),
              OneLine(
                say(
                  '${progress.level.title} level',
                  'مستوى ${progress.level.title}',
                ),
                style: text.titleMedium,
              ),
              if (streak > 0)
                OneLine(
                  streakInWords(streak),
                  style: text.titleMedium!.copyWith(color: Area.visual.chalk),
                )
              // A streak that ended doesn't go without a word.
              else if (progress.streak.best > 1)
                OneLine(
                  say(
                    'Best streak: ${progress.streak.best} days',
                    'أفضل سلسلة: ${Arabic.streak(progress.streak.best)}',
                  ),
                  style: text.titleMedium!.copyWith(color: Palette.quietText),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A line of chalk under the name of the game.
class _Underline extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(2, size.height * 0.7)
      ..cubicTo(
        size.width * 0.3,
        0,
        size.width * 0.6,
        size.height,
        size.width,
        size.height * 0.3,
      ),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = Palette.text.withValues(alpha: 0.85),
  );

  @override
  bool shouldRepaint(_Underline old) => false;
}

/// One line of the menu on the board.
class _MenuLine extends ConsumerWidget {
  const new({
    required this.label,
    required this.detail,
    required this.icon,
    required this.colour,
    required this.route,
    required this.height,
  });

  final String label;
  final String detail;
  final IconData icon;
  final Color colour;
  final String route;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Pressable(
        child: InkWell(
          onTap: () {
            ref.read(feedbackProvider).tap();
            context.go(route);
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Row(
              spacing: 11,
              children: [
                RoundBadge.icon(icon, colour: colour),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OneLine(
                        label,
                        style: text.titleLarge!.copyWith(height: 1),
                      ),
                      OneLine(
                        detail,
                        style: text.bodySmall!.copyWith(
                          fontSize: 13,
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

/// The metal edge below the board, with a sponge and some chalk.
class _Tray extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: barsOnTray,
    // The phone's bar lies below the tray's own room.
    sized: false,
    child: const Mirrored(
      child: CustomPaint(
        size: Size(double.infinity, 26),
        painter: _TrayPainter(),
      ),
    ),
  );
}

class _TrayPainter extends CustomPainter {
  const new();

  /// How far the tray goes down before its front begins.
  static const double _depth = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final (left, right) = (-3000.0, size.width + 3000);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF6F7089);
    void block(Rect box, Color colour, double radius) {
      final shape = RRect.fromRectAndRadius(box, Radius.circular(radius));
      canvas
        ..drawRRect(shape, Paint()..color = colour)
        ..drawRRect(shape, line);
    }

    canvas
      ..drawRect(
        Rect.fromLTRB(left, 0, right, _depth),
        Paint()
          ..shader = Blend.linear(Offset.zero, const Offset(0, _depth), const [
            Color(0xFFC4C4D6),
            Color(0xFF9C9CB5),
          ]),
      )
      // The front runs on to the edges of the screen, also below the safe area.
      // It is light, so that the phone's own buttons are easy to see on it.
      ..drawRect(
        Rect.fromLTRB(left, _depth, right, size.height + 160),
        Paint()
          ..shader = Blend.linear(
            const Offset(0, _depth),
            Offset(0, size.height + 48),
            const [Palette.lightMetal, Color(0xFFD2D1E0)],
          ),
      )
      ..drawRect(
        Rect.fromLTRB(left, 0, right, 3),
        Paint()..color = const Color(0xFF17332B),
      );
    block(const Rect.fromLTWH(8, -12, 62, 11), const Color(0xFFF6F1E2), 3);
    block(const Rect.fromLTWH(8, -4, 62, 9), const Color(0xFF8A6A4C), 2);
    block(const Rect.fromLTWH(86, -3, 30, 8), Palette.paper, 4);
    block(const Rect.fromLTWH(122, -3, 20, 8), Palette.redChalk, 4);
  }

  @override
  bool shouldRepaint(_TrayPainter old) => false;
}

class _TestButton extends StatelessWidget {
  const new({required this.progress, required this.today});

  final Progress progress;
  final Day today;

  @override
  Widget build(BuildContext context) {
    if (progress.results[today] case final result?) {
      return BigButton(
        label: say('See today’s brain', 'شاهد عقلك اليوم'),
        detail: say(
          '${result.overall.round()}% overall. New test tomorrow',
          '${overallScore(result.overall)}. اختبار جديد غدًا',
        ),
        minHeight: 80,
        onPressed: () => context.go('/result/$today'),
      );
    }
    final answered = progress.runOn(today)?.outcomes.length ?? 0;
    return BigButton(
      label: answered == 0
          ? say('Start today’s test', 'ابدأ اختبار اليوم')
          : say('Continue today’s test', 'تابع اختبار اليوم'),
      detail: answered == 0
          ? say('4 puzzles, about 3 minutes', '4 ألغاز، نحو 3 دقائق')
          : say(
              '$answered of ${DailyTest.length} questions done',
              'أجبت عن $answered من ${DailyTest.length} سؤالًا',
            ),
      minHeight: 80,
      onPressed: () => context.go('/test'),
    );
  }
}

/// The last seven days, ticked off when the test was finished.
class _LastSevenDays extends StatelessWidget {
  const new({required this.progress, required this.today});

  final Progress progress;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!;
    final streak = progress.streak;
    final rest = streak.shownOn(today) > 0 ? streak.rest : null;
    return Row(
      children: [
        for (var day = today + -6; !(day > today); day += 1)
          Expanded(
            child: Semantics(
              label: [
                weekdayNames[day.weekday - 1],
                if (day == rest)
                  say('rest day', 'يوم راحة')
                else if (progress.isPlayedOn(day))
                  say('played', 'لعبت')
                else
                  say('not played', 'لم تلعب'),
              ].join(' '),
              excludeSemantics: true,
              child: Column(
                spacing: 5,
                children: [
                  _DayDot(
                    isPlayed: progress.isPlayedOn(day),
                    isToday: day == today,
                    isRest: day == rest,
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
  const new({
    required this.isPlayed,
    required this.isToday,
    required this.isRest,
  });

  final bool isPlayed;
  final bool isToday;
  final bool isRest;

  @override
  Widget build(BuildContext context) => Pop(
    trigger: isPlayed ? isPlayed : null,
    delay: const Duration(milliseconds: 700),
    size: 0.35,
    child: CustomPaint(
      size: const Size.square(30),
      painter: _DayPainter(
        isPlayed: isPlayed,
        isToday: isToday,
        isRest: isRest,
      ),
    ),
  );
}

/// A ring of chalk, with a red tick when the day was played. A rest day is
/// filled, as in the calendar.
class _DayPainter extends CustomPainter {
  const new({
    required this.isPlayed,
    required this.isToday,
    required this.isRest,
  });

  final bool isPlayed;
  final bool isToday;
  final bool isRest;

  @override
  void paint(Canvas canvas, Size size) {
    final chalk = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = isToday ? 3 : 1.8
      ..color = isToday ? Palette.text : const Color(0xFF8DB0A3);
    if (isRest) {
      canvas.drawCircle(
        const Offset(15, 15),
        11.5,
        Paint()..color = Palette.unlit,
      );
    }
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(15, 15), radius: 11.5),
      -1.2,
      isToday ? 5.7 : 6.28,
      false,
      chalk,
    );
    if (!isPlayed) return;
    canvas.drawPath(
      Path()
        ..moveTo(7, 16)
        ..lineTo(13, 22)
        ..lineTo(26, 4),
      chalk
        ..strokeWidth = 3.6
        ..color = Palette.redChalk,
    );
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.isPlayed != isPlayed ||
      old.isToday != isToday ||
      old.isRest != isRest;
}
