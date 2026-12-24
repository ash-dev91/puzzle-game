import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/medal_view.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Junior, Master and Genius for one exercise, and what there is to win at
/// the chosen one.
class LevelPicker extends ConsumerStatefulWidget {
  const new(this.exercise, {super.key});

  final Exercise exercise;

  @override
  ConsumerState<LevelPicker> createState() => _LevelPickerState();
}

class _LevelPickerState extends ConsumerState<LevelPicker> {
  /// The locked level that the player tapped last.
  Level? _refused;

  void _choose(Level level, {required bool isOpen}) {
    ref.read(feedbackProvider).tap();
    setState(() => _refused = isOpen ? null : level);
    if (!isOpen) return;
    ref.read(progressProvider.notifier).chooseLevel(widget.exercise, level);
  }

  /// One line about medals, or about the level that is still locked.
  String _words(ClassicProgress classic, Level level) {
    if (_refused case final refused?) {
      final before = Level.values[refused.index - 1];
      final points = withComma(before.pointsFor(Medal.gold));
      return say(
        'Win gold in ${before.title} to open ${refused.title}. '
            'Gold takes $points points.',
        'افتح مستوى ${refused.title} بالميدالية الذهبية في مستوى '
            '${before.title}. تتطلب الذهبية $points نقطة.',
      );
    }
    // Says why the game doesn't go on at the highest level by itself.
    final highest = classic.highestOpen(widget.exercise);
    if (level != highest &&
        classic.chosen[widget.exercise] == null &&
        level == classic.fittingLevel(widget.exercise)) {
      return say(
        '${level.title} fits your last rounds best. '
            'You can still choose ${highest.title}.',
        'مستوى ${level.title} هو الأنسب لجولاتك الأخيرة. '
            'ما زال بإمكانك اختيار ${highest.title}.',
      );
    }
    final best = classic.bestOf(widget.exercise, level);
    final next = level.medalAfter(best);
    return [
      if (best > 0) say('Your best is $best. ', 'أفضل نتيجة لك $best. '),
      if (next == null)
        say('You have gold here', 'لديك الذهبية هنا')
      else
        medalTakes(next, level.pointsFor(next)),
    ].join();
  }

  @override
  Widget build(BuildContext context) {
    final classic = ref.watch(progressProvider.select((one) => one.classic));
    final chosen = classic.levelOf(widget.exercise);
    return Column(
      spacing: 10,
      children: [
        Row(
          spacing: 8,
          children: [
            for (final level in Level.values)
              Expanded(
                child: _LevelKey(
                  level: level,
                  colour: widget.exercise.area.colour,
                  medal: classic.medalOf(widget.exercise, level),
                  isChosen: level == chosen,
                  isOpen: classic.isOpen(widget.exercise, level),
                  isRefused: level == _refused,
                  onTap: _choose,
                ),
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            _words(classic, chosen),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: context.quietColour),
          ),
        ),
      ],
    );
  }
}

class _LevelKey extends StatelessWidget {
  const new({
    required this.level,
    required this.colour,
    required this.medal,
    required this.isChosen,
    required this.isOpen,
    required this.isRefused,
    required this.onTap,
  });

  final Level level;
  final Color colour;

  /// The best medal at this level.
  final Medal? medal;
  final bool isChosen;
  final bool isOpen;

  /// Whether it was just tapped while it is locked.
  final bool isRefused;
  final void Function(Level level, {required bool isOpen}) onTap;

  @override
  Widget build(BuildContext context) {
    final ink = isOpen ? Palette.ink : Palette.quietInk;
    void tap() => onTap(level, isOpen: isOpen);
    return Semantics(
      button: true,
      selected: isChosen,
      label: [
        level.title,
        if (!isOpen) say('locked', 'مقفل'),
        if (medal case final medal?)
          say('${medal.name} medal', 'الميدالية ال${medal.title}'),
      ].join(comma),
      excludeSemantics: true,
      onTap: tap,
      child: Shake(
        trigger: isRefused ? true : null,
        child: Pressable(
          child: Material(
            color: isChosen ? colour : Palette.paper,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: isChosen ? Palette.ink : const Color(0xFFB4B5C8),
                width: 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: tap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 5,
                  children: [
                    if (!isOpen)
                      Icon(Icons.lock_rounded, size: 18, color: ink)
                    else if (medal case final medal?)
                      MedalDot(medal, size: 20),
                    Flexible(
                      child: OneLine(
                        level.title,
                        alignment: Alignment.center,
                        style: Theme.of(context).textTheme.labelLarge!
                            .copyWith(color: ink),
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
