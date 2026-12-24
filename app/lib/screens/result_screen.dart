import 'dart:async';
import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sharing.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/drawing/share_card.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/bar.dart';
import 'package:brain_crown/widgets/busy.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/confetti.dart';
import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The brain of one test: four scores and the crown.
class ResultScreen extends ConsumerStatefulWidget {
  const new({required this.seed, this.friend, this.reveal = false, super.key});

  /// The finished daily test or challenge.
  final TestSeed seed;

  /// The code of a friend to compare with, or null.
  final ChallengeCode? friend;

  /// Whether the areas light up one by one before the crown drops.
  final bool reveal;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with TickerProviderStateMixin {
  // The show, in milliseconds: the areas one by one, a short wait, the crown,
  // and then the words.
  static const _areasAt = 300;
  static const _perAreaMs = 440;
  static const _waitMs = 240;
  static const _crownMs = 1000;

  late final TestResult _result = ref
      .read(progressProvider)
      .resultOf(widget.seed)!;

  /// The weakest area lights up first, so the strongest comes last.
  late final List<Area> _order = [...Area.values]
    ..sort((a, b) => _result.scores[a]!.compareTo(_result.scores[b]!));

  static final int _crownAt =
      _areasAt + Area.values.length * _perAreaMs + _waitMs;

  /// When the crown touches the brain. Without a crown the words come then.
  late final double _landedAt = _result.crown == null
      ? _crownAt.toDouble()
      : _crownAt + BrainView.crownLandsAt * _crownMs;
  late final double _totalMs = _landedAt + 1000;

  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs.round()),
  )..addListener(_soundAlong);
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: Confetti.length,
  );

  int _soundsPlayed = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.reveal && !lessMotionOf(context)) {
      _reveal.forward();
    } else {
      _soundsPlayed = Area.values.length + 1;
      _reveal.value = 1;
      if (widget.reveal && _result.crown != null) {
        ref.read(feedbackProvider).crown();
      }
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    _confetti.dispose();
    super.dispose();
  }

  double get _ms => _reveal.value * _totalMs;

  int _startOf(int place) => _areasAt + place * _perAreaMs;

  /// How far area number [place] has lit up, from 0 to 1.
  double _lightAt(int place) => Curves.easeOutCubic.transform(
    partOf(_ms, _startOf(place).toDouble(), _startOf(place) + 1.4 * _perAreaMs),
  );

  /// How brightly area number [place] flashes, just after it lights up.
  double _flashAt(int place) {
    final t = partOf(
      _ms,
      _startOf(place).toDouble(),
      _startOf(place) + _perAreaMs * 1.3,
    );
    return min(1, t * 9) * (1 - t) * (1 - t);
  }

  /// How far the crown has dropped and settled, from 0 to 1.
  double get _crownDrop =>
      partOf(_ms, _crownAt.toDouble(), _crownAt.toDouble() + _crownMs);

  /// How far something that comes [after] the landing is there.
  double _afterLanding(double after, double length) =>
      partOf(_ms, _landedAt + after, _landedAt + after + length);

  /// Plays a rising note as each area lights up, and the crown as it lands.
  void _soundAlong() {
    final feedback = ref.read(feedbackProvider);
    while (_soundsPlayed < Area.values.length &&
        _ms >= _startOf(_soundsPlayed)) {
      feedback.lightUp(_soundsPlayed++);
    }
    if (_soundsPlayed == Area.values.length && _ms >= _landedAt) {
      _soundsPlayed++;
      if (_result.crown == null) return;
      feedback.crown();
      _confetti.forward();
    }
  }

  @override
  Widget build(BuildContext context) => WallTheme(
    child: GestureDetector(
      onTap: () => _reveal.value = 1,
      child: AnimatedBuilder(
        animation: _reveal,
        builder: (context, _) => _page(context),
      ),
    ),
  );

  Widget _page(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final crown = _result.crown;
    final level = ref.watch(progressProvider.select((one) => one.level));
    final shown = {
      for (final (place, area) in _order.indexed) area: _lightAt(place),
    };
    final wordsIn = _afterLanding(0, 560);
    final trialArea = widget.reveal && widget.seed.day != null
        ? ref.watch(
            progressProvider.select(
              (progress) => progress.areas.values
                  .where((area) => area.openTrial != null)
                  .firstOrNull,
            ),
          )
        : null;
    Widget arriving(Widget child) => Arriving(
      amount: Curves.easeOutCubic.transform(_afterLanding(480, 520)),
      from: const Offset(0, 40),
      child: child,
    );
    void goHome() => context.go('/');
    return PageBody(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      arrives: !widget.reveal,
      footer: arriving(
        widget.friend != null || trialArea != null
            ? BigButton.quiet(
                label: say('Back to home', 'العودة إلى الرئيسية'),
                onPressed: goHome,
              )
            : BigButton(
                label: say('Back to home', 'العودة إلى الرئيسية'),
                onPressed: goHome,
              ),
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Arriving(
                amount: const Springy(9).transform(wordsIn),
                opacity: partOf(wordsIn, 0, 0.35),
                from: const Offset(0, 14),
                scaleFrom: 0.6,
                child: _words(context, crown, level),
              ),
            ),
            const Mirrored(
              child: CustomPaint(
                size: Size(24, 24),
                painter: SpeechTail(isSideways: true),
              ),
            ),
            SizedBox(
              width: 118,
              child: Coach(
                mood: _ms >= _landedAt && crown != null
                    ? Mood.happy
                    : Mood.calm,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _brain(context, shown),
        const PageGap(),
        PaperCard(
          hasCorners: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              for (final area in _order.reversed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _ScoreRow(
                    area: area,
                    percent: _result.rounded[area]!,
                    shown: shown[area]!,
                    isLeader:
                        area == crown && _crownDrop >= BrainView.crownLandsAt,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.seed.day == null
              ? say(
                  'Quick right answers count more.',
                  'الإجابات الصحيحة السريعة تُحسب أكثر.',
                )
              : say(
                  'Quick right answers count more. Every test adds a little '
                      'light to your brain at home.',
                  'الإجابات الصحيحة السريعة تُحسب أكثر. كل اختبار يضيف '
                      'قليلًا من النور إلى عقلك في الصفحة الرئيسية.',
                ),
          textAlign: TextAlign.center,
          style: text.bodySmall!.copyWith(color: Palette.quietInk),
        ),
        const PageGap(),
        arriving(
          _Actions(
            seed: widget.seed,
            result: _result,
            friend: widget.friend,
            trialArea: trialArea,
          ),
        ),
      ],
    );
  }

  /// What the professor says.
  Widget _words(BuildContext context, Area? crown, Level level) {
    final text = Theme.of(context).textTheme;
    final name = ref.watch(progressProvider.select((one) => one.name));
    return PaperCard(
      cornerSize: 14,
      // The line with the name must not push the buttons off the page.
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: name == null ? 18 : 10,
      ),
      child: Column(
        spacing: name == null ? 4 : 0,
        children: [
          if (name != null)
            OneLine(
              calling(
                name,
                crown == null
                    ? say('Good try!', 'محاولة جيدة!')
                    : say('Well done!', 'أحسنت!'),
              ),
              alignment: Alignment.center,
              style: text.titleMedium,
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              crown == null
                  ? say('No crown today', 'لا تاج اليوم')
                  : say(
                      'You’re a ${crown.title} brain',
                      'أنت بطل ${crown.title}',
                    ),
              style: text.titleLarge,
            ),
          ),
          Text(
            widget.seed.day == null
                ? say(
                    '${_result.overall.round()}% overall in this challenge',
                    '${overallScore(_result.overall)} في هذا التحدي',
                  )
                : overallAndLevel(_result.overall, level),
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _brain(BuildContext context, Map<Area, double> shown) {
    final crown = _result.crown;
    final percents = _result.rounded;
    final light = lightOf(_result.scores, crown);
    final flashes = {
      for (final (place, area) in _order.indexed) area: _flashAt(place),
    };
    final flash = flashes.values.reduce(max);
    // It shrinks a little while the crown falls, as if holding its breath.
    final held = crown == null
        ? 0.0
        : partOf(_ms, _crownAt.toDouble() - _waitMs, _landedAt);
    final opens = widget.reveal ? partOf(_ms, 0, _areasAt.toDouble()) : 1.0;
    final scale =
        0.94 +
        0.06 * Curves.easeOutCubic.transform(opens) +
        0.035 * flash -
        0.035 * (held < 1 ? Curves.easeInOut.transform(held) : 0);
    final brain = Transform.scale(
      scale: scale,
      child: BrainView(
        light: {
          for (final area in Area.values) area: shown[area]! * light[area]!,
        },
        percents: {
          for (final area in Area.values)
            if (shown[area]! > 0)
              area: (percents[area]! * shown[area]!).round(),
        },
        leader: _crownDrop > 0 ? crown : null,
        crownDrop: _crownDrop,
        flashes: flashes,
        lessMotion: lessMotionOf(context),
        label: [
          for (final area in Area.values)
            say(
              '${area.title} ${percents[area]} percent',
              '${area.title} ${percents[area]} بالمئة',
            ),
          if (crown != null)
            say('the crown is on ${crown.title}', 'التاج على ${crown.title}'),
        ].join(comma),
      ),
    );
    return crown == null
        ? brain
        : Confetti(time: _confetti, leader: crown, brain: brain);
  }
}

/// What to do after looking at the result.
class _Actions extends ConsumerWidget {
  const new({
    required this.seed,
    required this.result,
    required this.friend,
    required this.trialArea,
  });

  final TestSeed seed;
  final TestResult result;
  final ChallengeCode? friend;

  /// An area whose trial this test opened.
  final AreaProgress? trialArea;

  Future<void> _sharePicture(WidgetRef ref) async {
    final today = ref.read(progressProvider.notifier).today;
    final sharer = ref.read(sharerProvider);
    final level = ref.read(progressProvider).level;
    final png = await ref
        .read(busyProvider.notifier)
        .during(
          say('Drawing your picture…', 'نرسم صورتك…'),
          () => drawShareCard(
            result: result,
            level: level,
            date: (seed.day ?? today).inFull,
          ),
        );
    await sharer.sharePicture(
      png,
      text: say('My brain in $gameName', 'عقلي في $gameName'),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friend = this.friend;
    final trialArea = this.trialArea;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (friend != null)
          BigButton(
            label: say('Compare with your friend', 'قارن مع صديقك'),
            onPressed: () => context.go('/duel/$friend'),
          )
        else if (trialArea != null)
          BigButton(
            label: say(
              '${trialArea.area.title} trial is open',
              'اختبار الترقية في ${trialArea.area.title} مفتوح',
            ),
            detail: say(
              'Pass it to become a ${trialArea.openTrial!.target.title}',
              'انجح فيه لتبلغ مستوى ${trialArea.openTrial!.target.title}',
            ),
            colour: trialArea.area.colour,
            onPressed: () => context.go('/practise/${trialArea.area.key}'),
          ),
        // With a friend, the next page has a button that sends the code.
        if (friend == null)
          IntrinsicHeight(
            child: Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: BigButton.quiet(
                    label: say('Share', 'شارك'),
                    onPressed: () => unawaited(_sharePicture(ref)),
                  ),
                ),
                Expanded(
                  child: BigButton.quiet(
                    label: say('Challenge', 'تحدَّ'),
                    onPressed: () => unawaited(
                      ref
                          .read(sharerProvider)
                          .shareText(
                            challengeText(ChallengeCode.of(seed, result)),
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const new({
    required this.area,
    required this.percent,
    required this.shown,
    required this.isLeader,
  });

  final Area area;
  final int percent;

  /// How much of the bar is drawn yet, from 0 to 1.
  final double shown;

  /// Whether the crown is on this area now.
  final bool isLeader;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pop(
      trigger: isLeader ? area : null,
      size: 0.04,
      child: Row(
        spacing: 10,
        children: [
          RoundBadge.area(area, size: 30),
          Expanded(
            flex: 5,
            child: OneLine(
              area.title,
              style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 6,
            child: ExcludeSemantics(
              child: Bar(
                value: percent / 100 * shown,
                colour: area.colour,
                label: '',
              ),
            ),
          ),
          SizedBox(
            width: 46,
            child: Opacity(
              opacity: min(1, shown * 3),
              child: OneLine(
                '${(percent * shown).round()}%',
                alignment: AlignmentDirectional.centerEnd,
                style: text.labelLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
