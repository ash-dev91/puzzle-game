import 'package:brain_crown/drawing/classic/exercise_icon.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// An exercise with its picture and its name.
class ExerciseCard extends StatelessWidget {
  const new(
    this.exercise, {
    required this.detail,
    this.trailing,
    this.onTap,
    super.key,
  });

  final Exercise exercise;

  /// A quieter second line.
  final String detail;

  /// What stands at the right, or below very large text.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colour = exercise.area.colour;
    final isLarge = MediaQuery.textScalerOf(context).scale(16) > 16 * 1.4;
    final card = Material(
      color: Palette.card,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colour,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ExerciseIcon(exercise, colour: Palette.ink, size: 32),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.title, style: text.titleMedium),
                    Text(
                      detail,
                      style: text.bodyMedium!.copyWith(color: colour),
                    ),
                    if (isLarge) ?trailing,
                  ],
                ),
              ),
              if (!isLarge) ?trailing,
            ],
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: onTap == null
          ? card
          : Semantics(button: true, child: Pressable(depth: 0.03, child: card)),
    );
  }
}
