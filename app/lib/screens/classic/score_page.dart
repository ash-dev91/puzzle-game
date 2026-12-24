import 'dart:math';

import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/four_part_brain.dart';
import 'package:brain_crown/drawing/classic/medal_view.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/flow/classic_game.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/professor_says.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The points of the round that just ended: a small brain fills up in the
/// colour of its area, and the medal drops.
class ScorePage extends ConsumerStatefulWidget {
  const new({
    required this.state,
    required this.isSingle,
    required this.onNext,
    required this.onQuit,
    super.key,
  });

  /// The rounds so far, with the newest at the end.
  final ClassicState state;

  /// Whether the exercise was played by itself.
  final bool isSingle;

  /// Goes to the next round.
  final VoidCallback onNext;
  final VoidCallback onQuit;

  @override
  ConsumerState<ScorePage> createState() => _ScorePageState();
}

class _ScorePageState extends ConsumerState<ScorePage>
    with SingleTickerProviderStateMixin {
  static const double _fillAt = 380;
  static const double _fillMs = 900;
  static const double _medalAt = 1050;
  static const double _medalMs = 620;

  final ValueNotifier<double> _ms = ValueNotifier(0);
  late final Ticker _ticker;
  bool _isFull = false;
  bool _hasLanded = false;

  RoundResult get _round => widget.state.finished.last;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ticker.isActive) return;
    if (lessMotionOf(context)) {
      _ms.value = _medalAt + _medalMs;
      _isFull = _hasLanded = true;
    } else {
      _ticker.start();
    }
  }

  void _tick(Duration time) {
    _ms.value = time.inMicroseconds / 1000;
    if (!_isFull && _ms.value >= _fillAt + _fillMs * 0.6) {
      setState(() => _isFull = true);
      if (_round.score > 0) ref.read(feedbackProvider).lightUp(4);
    }
    // The first time that the medal touches down.
    if (!_hasLanded && _ms.value >= _medalAt + _medalMs * _firstLanding) {
      _hasLanded = true;
      if (_round.medal != null) ref.read(feedbackProvider).crown();
    }
  }

  static const double _firstLanding = 1 / 2.75;

  /// The medal of this round, which drops and bounces.
  Widget _medal(Medal medal) => ValueListenableBuilder(
    valueListenable: _ms,
    child: MedalView(medal, size: 104),
    builder: (context, ms, medal) {
      final t = partOf(ms, _medalAt, _medalAt + _medalMs);
      return Opacity(
        opacity: partOf(t, 0, 0.15),
        child: Transform.translate(
          offset: Offset(0, -190 * (1 - Curves.bounceOut.transform(t))),
          child: medal,
        ),
      );
    },
  );

  @override
  void dispose() {
    _ticker.dispose();
    _ms.dispose();
    super.dispose();
  }

  BrainMoment _moment() {
    final score = _round.score;
    final t = partOf(_ms.value, _fillAt, _fillAt + _fillMs);
    final fill = score / ClassicBrain.fullPart * const Springy(9).transform(t);
    return BrainMoment(
      fill: {for (final area in Area.values) area: fill},
      total: (score * Curves.easeOutCubic.transform(t)).round(),
      crack: 0,
      seconds: _ms.value / 1000,
    );
  }

  String get _praise => switch (_round.medal) {
    Medal.gold => say('Superb!', 'مذهل!'),
    Medal.silver => say('Great round!', 'جولة رائعة!'),
    Medal.bronze => say('Well done!', 'أحسنت!'),
    null when _round.score * 4 >= _round.level.mostPoints => say(
      'Good start!',
      'بداية جيدة!',
    ),
    null => say('It gets easier with practice', 'يصبح أسهل مع التدريب'),
  };

  /// What the points mean, on a few short lines.
  String get _meaning {
    final RoundResult(:level, :score) = _round;
    final best = widget.state.news.bestBefore;
    // The player keeps the medal of the best round.
    final next = level.medalAfter(max(score, best));
    final total = ClassicBrain(widget.state.finished).total;
    return [
      if (score > best && best > 0)
        say(
          'Your new best! Before it was $best.',
          'أفضل نتيجة جديدة لك! كانت $best.',
        ),
      if (score < best) say('Your best is $best.', 'أفضل نتيجة لك $best.'),
      switch (next) {
        null when score < best => say(
          'You have gold here.',
          'لديك الذهبية هنا.',
        ),
        null => say(
          'That is gold, the highest medal.',
          'هذه الذهبية، أعلى ميدالية.',
        ),
        _ when score < best => '${medalTakes(next, level.pointsFor(next))}.',
        _ => '${morePoints(level.pointsFor(next) - score, next)}.',
      },
      if (widget.state.news.movedTo case final next?)
        if (next.index < level.index)
          say(
            'Next time starts easier, in ${next.title}.',
            'تبدأ المرة القادمة أسهل، في مستوى ${next.title}.',
          )
        else
          say(
            'Next time starts harder, in ${next.title}.',
            'تبدأ المرة القادمة أصعب، في مستوى ${next.title}.',
          ),
      if (!widget.isSingle && widget.state.finished.length > 1)
        say(
          'You have ${withComma(total)} so far today.',
          'لديك ${Arabic.points(total)} حتى الآن اليوم.',
        ),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final exercise = _round.exercise;
    final area = exercise.area;
    final state = widget.state;
    final next = state.next;
    final medal = _round.medal;
    return PageBody(
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (widget.isSingle) ...[
            BigButton(
              label: say('Play again', 'العب مجددًا'),
              colour: area.colour,
              onPressed: widget.onNext,
            ),

            BigButton.quiet(
              label: say('All exercises', 'كل التمارين'),
              onPressed: widget.onQuit,
            ),
          ] else
            BigButton(
              label: next == null
                  ? say('See your brain', 'شاهد عقلك')
                  : say('Next: ${next.title}', 'التالي: ${next.title}'),
              colour: next?.area.colour,
              onPressed: widget.onNext,
            ),
        ],
      ),
      children: [
        const SizedBox(height: 8),
        if (!widget.isSingle) _RoundDots(state),
        const PageGap(least: 12),
        Text(
          [exercise.title, _round.level.title].join(comma),
          textAlign: TextAlign.center,
          style: text.headlineSmall!.copyWith(color: area.chalk),
        ),
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            FourPartBrain(
              moments: _ms,
              moment: _moment,
              colour: area.colour,
              label: say(
                '${_round.score} of ${_round.level.mostPoints} points',
                '${_round.score} من ${_round.level.mostPoints} نقطة',
              ),
            ),
            if (medal != null) _medal(medal),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedOpacity(
          opacity: _isFull ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: Pop(
            trigger: _isFull ? true : null,
            size: 0.06,
            child: ProfessorSays(
              mood: medal != null && _isFull ? Mood.happy : Mood.calm,
              child: Column(
                spacing: 4,
                children: [
                  Text(
                    calling(ref.read(progressProvider).name, _praise),
                    textAlign: TextAlign.center,
                    style: text.headlineSmall!.copyWith(
                      color: Palette.background,
                    ),
                  ),
                  Text(
                    roundCount(_round),
                    textAlign: TextAlign.center,
                    style: text.bodyMedium!.copyWith(
                      color: Palette.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    _meaning,
                    textAlign: TextAlign.center,
                    style: text.bodySmall!.copyWith(color: Palette.quietInk),
                  ),
                ],
              ),
            ),
          ),
        ),
        const PageGap(least: 12),
        if (state.news.opened case final opened?) ...[
          _OpenedLevel(opened),
          const PageGap(least: 12),
        ],
      ],
    );
  }
}

/// Says that a harder level can be played now.
class _OpenedLevel extends StatelessWidget {
  const new(this.level);

  final Level level;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InfoCard(
      child: Row(
        spacing: 14,
        children: [
          Pop(
            trigger: level,
            child: Icon(
              Icons.lock_open_rounded,
              size: 34,
              color: Medal.gold.colour,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  say('${level.title} is open', 'فُتح مستوى ${level.title}'),
                  style: text.titleMedium,
                ),
                Text(
                  say(
                    'It gives up to ${withComma(level.mostPoints)} points.',
                    'يمنحك حتى ${withComma(level.mostPoints)} نقطة.',
                  ),
                  style: text.bodyMedium!.copyWith(color: Palette.quietText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The four rounds of the day, filled when they are over.
class _RoundDots extends StatelessWidget {
  const new(this.state);

  final ClassicState state;

  @override
  Widget build(BuildContext context) => Semantics(
    label: say(
      '${state.finished.length} of ${state.exercises.length} rounds done',
      'أنهيت ${state.finished.length} من ${state.exercises.length} جولات',
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        for (final (place, exercise) in state.exercises.indexed)
          Container(
            width: 44,
            height: 8,
            decoration: BoxDecoration(
              color: place < state.finished.length
                  ? exercise.area.colour
                  : Palette.unlit,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  );
}
