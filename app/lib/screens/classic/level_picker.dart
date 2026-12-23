import 'package:brain_crown/data/providers.dart';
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
      return 'Win gold in ${before.title} to open ${refused.title}';
    }
    final best = classic.bestOf(widget.exercise, level);
    final next = level.medalAfter(best);
    return [
      if (best > 0) 'Your best is $best. ',
      if (next == null)
        'You have gold here'
      else
        '${next.title} takes ${level.pointsFor(next)} points',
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
                .copyWith(color: Palette.quietText),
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
    final ink = isChosen
        ? colour
        : isOpen
        ? Palette.text
        : Palette.quietText;
    void tap() => onTap(level, isOpen: isOpen);
    return Semantics(
      button: true,
      selected: isChosen,
      label: [
        level.title,
        if (!isOpen) 'locked',
        if (medal case final medal?) '${medal.name} medal',
      ].join(', '),
      excludeSemantics: true,
      onTap: tap,
      child: Shake(
        active: isRefused,
        child: Pressable(
          child: Material(
            color: Palette.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: isChosen
                  ? BorderSide(color: colour, width: 3)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: tap,
              child: Padding(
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
                      Icon(
                        Icons.workspace_premium_rounded,
                        size: 20,
                        color: medal.colour,
                      ),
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
