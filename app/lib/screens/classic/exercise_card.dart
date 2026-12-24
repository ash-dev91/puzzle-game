import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/classic/exercise_icon.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// The place of an exercise that opens later, crossed out in chalk. It only
/// shakes when it is tapped.
class LockedExercise extends ConsumerStatefulWidget {
  const new(this.exercise, {super.key});

  final Exercise exercise;

  @override
  ConsumerState<LockedExercise> createState() => _LockedExerciseState();
}

class _LockedExerciseState extends ConsumerState<LockedExercise> {
  int _taps = 0;

  void _refuse() {
    ref.read(feedbackProvider).thud();
    setState(() => _taps++);
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      enabled: false,
      child: GestureDetector(
        onTap: _refuse,
        child: Shake(
          trigger: _taps,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Palette.unlit, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
              child: ExerciseLine(
                widget.exercise,
                detail: widget.exercise.opening,
                isLocked: true,
                trailing: Icon(
                  Icons.lock_rounded,
                  size: 24,
                  color: Palette.quietText,
                  semanticLabel: say('Locked', 'مقفل'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// An exercise with its picture and its name.
class ExerciseLine extends StatelessWidget {
  const new(
    this.exercise, {
    required this.detail,
    this.trailing,
    this.isLocked = false,
    super.key,
  });

  final Exercise exercise;

  /// A quieter second line.
  final String detail;

  /// What stands at the right, or below very large text.
  final Widget? trailing;

  /// Whether the picture is crossed out in chalk.
  final bool isLocked;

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
              color: isLocked ? null : exercise.area.colour,
              shape: BoxShape.circle,
              border: Border.all(
                color: isLocked ? Palette.unlit : Palette.ink,
                width: 2,
              ),
            ),
            foregroundDecoration: isLocked ? const _ChalkCross() : null,
            child: ExerciseIcon(
              exercise,
              colour: isLocked ? const Color(0xFF86A99C) : Palette.ink,
              size: 30,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.title,
                  style: text.titleLarge!.copyWith(height: 1.1),
                ),
                Text(
                  detail,
                  style: isLocked
                      ? text.bodySmall!.copyWith(color: Palette.quietText)
                      : text.bodySmall,
                ),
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

/// Two strokes of chalk from corner to corner.
class _ChalkCross extends Decoration {
  const new();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _CrossPainter();
}

class _CrossPainter extends BoxPainter {
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final room = offset & configuration.size!;
    final chalk = Paint()
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = Palette.quietText;
    final (:left, :top, :right, :bottom) = (
      left: room.left + 9,
      top: room.top + 10,
      right: room.right - 8,
      bottom: room.bottom - 9,
    );
    canvas
      ..drawLine(Offset(left, top), Offset(right, bottom - 2), chalk)
      ..drawLine(Offset(left + 2, bottom), Offset(right - 1, top), chalk);
  }
}
