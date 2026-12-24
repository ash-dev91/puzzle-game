import 'package:brain_crown/drawing/classic/exercise_icon.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// A card that opens an exercise.
class ExerciseCard extends StatelessWidget {
  const new(
    this.exercise, {
    required this.detail,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final Exercise exercise;
  final String detail;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: Pressable(
        depth: 0.03,
        child: GestureDetector(
          onTap: onTap,
          child: PaperCard(
            hasCorners: false,
            padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
            child: ExerciseLine(exercise, detail: detail, trailing: trailing),
          ),
        ),
      ),
    ),
  );
}

/// An exercise with its picture and its name.
class ExerciseLine extends StatelessWidget {
  const new(this.exercise, {required this.detail, this.trailing, super.key});

  final Exercise exercise;

  /// A quieter second line.
  final String detail;

  /// What stands at the right, or below very large text.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isLarge = MediaQuery.textScalerOf(context).scale(16) > 16 * 1.4;
    return MergeSemantics(
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: exercise.area.colour,
              shape: BoxShape.circle,
              border: Border.all(color: Palette.ink, width: 2),
            ),
            child: ExerciseIcon(exercise, colour: Palette.ink, size: 30),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.title,
                  style: text.titleLarge!.copyWith(height: 1.1),
                ),
                Text(detail, style: text.bodySmall),
                if (isLarge) ?trailing,
              ],
            ),
          ),
          if (!isLarge) ?trailing,
        ],
      ),
    );
  }
}
