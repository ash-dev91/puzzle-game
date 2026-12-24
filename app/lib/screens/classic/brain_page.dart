import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sounds.dart';
import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/burst.dart';
import 'package:brain_crown/drawing/classic/four_part_brain.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/rating_card.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/professor_says.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The end of a Classic day. The brain breaks into its four parts, they fill
/// from the weakest to the strongest, and the strongest lifts out.
class BrainPage extends ConsumerStatefulWidget {
  const new({
    required this.brain,
    required this.onQuit,
    this.day,
    this.onExercises,
    this.onUnlocked,
    super.key,
  });

  final ClassicBrain brain;

  /// The date of an older day, or null for today.
  final Day? day;

  /// Opens the page with all exercises. An older day has no button for it.
  final VoidCallback? onExercises;

  /// Shows the exercises that the day unlocked, or null without any.
  final VoidCallback? onUnlocked;
  final VoidCallback onQuit;

  @override
  ConsumerState<BrainPage> createState() => _BrainPageState();
}

class _BrainPageState extends ConsumerState<BrainPage>
    with TickerProviderStateMixin {
  static const _confettiLength = Duration(milliseconds: 2200);

  /// For how many days the points are explained.
  static const _newDays = 3;

  static String get _whatPointsMean => say(
    'Each part holds ${withComma(ClassicBrain.fullPart)}.\n'
        '${Level.junior.title} gives up to ${Level.junior.mostPoints}.',
    'يتّسع كل جزء لـ ${withComma(ClassicBrain.fullPart)} نقطة.\n'
        'يمنح مستوى ${Level.junior.title} حتى ${Level.junior.mostPoints}.',
  );

  late final BrainShow _show = BrainShow(widget.brain);
  final ValueNotifier<double> _ms = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_tick);
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: _confettiLength,
  );

  /// Added to the time when the player skips the show.
  double _skippedMs = 0;
  double _seconds = 0;

  /// How many parts have started to fill.
  int _filled = 0;
  bool _isLifted = false;
  bool _isOver = false;

  Area? get _strongest => widget.brain.strongest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ticker.isActive || _isOver) return;
    if (lessMotionOf(context)) {
      _ms.value = _show.endAt + 1000;
      _isOver = true;
      ref.read(feedbackProvider).crown();
    } else {
      _ticker.start();
    }
  }

  void _tick(Duration time) {
    _seconds = time.inMicroseconds / 1e6;
    _ms.value = _seconds * 1000 + _skippedMs;
    final feedback = ref.read(feedbackProvider);
    const parts = 4;
    while (_filled < parts && _ms.value >= _show.fillAt(_filled)) {
      // The strongest part has the sound of the crown when it lifts out.
      if (!_isOver) feedback.lightUp(_filled + 1);
      _filled++;
    }
    if (!_isLifted && _ms.value >= _show.liftAt) {
      _isLifted = true;
      if (_strongest != null) {
        feedback.crown();
        _confetti.forward();
      }
    }
    if (!_isOver && _ms.value >= _show.endAt) setState(() => _isOver = true);
  }

  /// Jumps to the moment when the strongest part lifts out.
  void _skip() {
    if (_ms.value >= _show.liftAt || !_ticker.isActive) return;
    _filled = Area.values.length;
    ref.read(feedbackProvider).play(Sound.note5);
    _skippedMs += _show.liftAt - _ms.value;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _confetti.dispose();
    _ms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final brain = widget.brain;
    final BrainPage(:day) = widget;
    final strongest = _strongest;
    final progress = ref.read(progressProvider);
    final isNew = progress.classic.finishedDays.length <= _newDays;
    final streak = progress.streak.shownOn(
      ref.read(progressProvider.notifier).today,
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _isOver ? null : _skip,
      child: PageBody(
        arrives: false,
        hasArrow: _isOver,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (widget.onUnlocked case final onUnlocked?)
              _afterShow(
                260,
                BigButton(
                  label: say('See what you unlocked', 'شاهد ما فتحته'),
                  onPressed: onUnlocked,
                ),
              )
            else if (widget.onExercises case final onExercises?)
              _afterShow(
                260,
                BigButton(
                  label: say('Play more', 'العب المزيد'),
                  onPressed: onExercises,
                ),
              ),
            _afterShow(
              340,
              BigButton.quiet(
                label: day == null
                    ? say('Back to home', 'العودة إلى الرئيسية')
                    : say('Back to the calendar', 'العودة إلى التقويم'),
                onPressed: widget.onQuit,
              ),
            ),
          ],
        ),
        children: [
          const SizedBox(height: 8),
          Text(
            widget.day?.inFull ?? say('Today’s result', 'نتيجة اليوم'),
            textAlign: TextAlign.center,
            style: text.titleLarge!.copyWith(color: Palette.quietText),
          ),
          const PageGap(least: 6),
          Entrance(
            duration: const Duration(milliseconds: 620),
            from: const Offset(0, 60),
            scaleFrom: 0.7,
            curve: const Springy(7),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                FourPartBrain(
                  moments: _ms,
                  moment: () => _show.at(_ms.value, _seconds),
                  label: [
                    for (final area in brain.fromWeakest.reversed)
                      '${area.title} ${brain.scores[area]}',
                    say('total ${brain.total}', 'المجموع ${brain.total}'),
                  ].join(comma),
                ),
                if (strongest != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: LayoutBuilder(
                        builder: (context, limits) => CustomPaint(
                          painter: BurstPainter(
                            time: _confetti,
                            length: _confettiLength,
                            kind: BurstKind.confetti,
                            origin: FourPartBrain.spotOf(
                              strongest,
                              limits.biggest,
                            ),
                            colours: [
                              strongest.colour,
                              Colors.white,
                              for (final area in Area.values)
                                if (area != strongest) area.colour,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _Names(),
          const PageGap(least: 6),
          _afterShow(
            0,
            ProfessorSays(
              mood: strongest == null ? Mood.calm : Mood.happy,
              child: Column(
                spacing: 4,
                children: [
                  if (ref.watch(progressProvider.select((one) => one.name))
                      case final name? when strongest != null)
                    OneLine(
                      calling(name, say('Well done!', 'أحسنت!')),
                      alignment: Alignment.center,
                      style: text.titleMedium!.copyWith(color: Palette.ink),
                    ),
                  Text(
                    strongest == null
                        ? say('No points this time', 'لا نقاط هذه المرة')
                        : say(
                            '${strongest.title} is your strongest part',
                            'أقوى أجزائك ${strongest.title}',
                          ),
                    textAlign: TextAlign.center,
                    style: text.titleLarge!.copyWith(
                      color: Palette.background,
                      height: 1.15,
                    ),
                  ),
                  OneLine(
                    say(
                      '${withComma(brain.total)} of 4,000 points',
                      '${withComma(brain.total)} من 4,000 نقطة',
                    ),
                    alignment: Alignment.center,
                    style: text.bodyMedium!.copyWith(
                      color: Palette.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    [
                      if (isNew) _whatPointsMean,
                      if (day == null && streak > 0) streakInWords(streak),
                    ].join('\n'),
                    textAlign: TextAlign.center,
                    style: text.bodySmall!.copyWith(color: Palette.quietInk),
                  ),
                ],
              ),
            ),
            pops: true,
          ),
          const SizedBox(height: 10),
          _afterShow(180, RatingCard(day: day, isShort: true)),
          const PageGap(least: 6),
        ],
      ),
    );
  }

  /// Keeps the place of [child] until the show is over, and brings it in
  /// after another [delay] in milliseconds.
  Widget _afterShow(int delay, Widget child, {bool pops = false}) => _isOver
      ? Entrance(
          delay: Duration(milliseconds: delay),
          duration: Duration(milliseconds: pops ? 560 : 380),
          scaleFrom: pops ? 0.6 : 1,
          curve: pops ? const Springy(9) : Curves.easeOutCubic,
          child: child,
        )
      : Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: child,
        );
}

/// Which colour belongs to which area.
class _Names extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        spacing: 16,
        children: [
          for (final area in Area.values)
            Row(
              spacing: 6,
              children: [
                AreaIcon(area, colour: area.colour, size: 20),
                Text(
                  area.title,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: area.colour),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}
