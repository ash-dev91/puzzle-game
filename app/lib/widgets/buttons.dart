import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/coach.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A button that clicks and vibrates when tapped.
///
/// The main one is a sheet of paper on the board, and a green one on the wall.
class BigButton extends ConsumerWidget {
  /// The main thing to do on a screen.
  const new({
    required this.label,
    required this.onPressed,
    this.detail,
    this.colour,
    this.minHeight = 64,
    super.key,
  }) : isQuiet = false;

  /// A second choice next to the main one.
  const new quiet({
    required this.label,
    required this.onPressed,
    this.detail,
    super.key,
  }) : colour = null,
       minHeight = 56,
       isQuiet = true;

  final String label;

  /// A quieter second line.
  final String? detail;
  final VoidCallback onPressed;

  /// The colour of an area, or null for the usual look.
  final Color? colour;
  final double minHeight;
  final bool isQuiet;

  static const _radius = BorderRadius.all(Radius.circular(12));

  static BoxDecoration _raised(
    Color colour, {
    required Color edge,
    required Color shade,
    Gradient? gradient,
  }) => BoxDecoration(
    color: colour,
    gradient: gradient,
    border: Border.all(color: edge, width: 3),
    borderRadius: _radius,
    boxShadow: [BoxShadow(color: shade, offset: const Offset(0, 4))],
  );

  BoxDecoration _lookOn({required bool wall}) {
    final colour = this.colour;
    if (colour != null) {
      return _raised(
        colour,
        edge: Color.lerp(colour, Colors.white, 0.55)!,
        shade: Color.lerp(colour, Palette.ink, 0.45)!,
      );
    }
    if (wall) {
      return isQuiet
          ? _raised(
              Palette.paper,
              edge: const Color(0xFFA9AABD),
              shade: const Color(0xFF7F809A),
            )
          : _raised(
              Palette.background,
              edge: Palette.metal,
              shade: const Color(0xFF7F809A),
              gradient: const LinearBlend(
                colors: [Color(0xFF3A6E60), Palette.background],
              ),
            );
    }
    return isQuiet
        ? BoxDecoration(
            color: Palette.card.withValues(alpha: 0.55),
            border: Border.all(
              color: Palette.text.withValues(alpha: 0.6),
              width: 2,
            ),
            borderRadius: _radius,
          )
        : PaperCard.decoration;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final detail = this.detail;
    final wall = context.isOnWall;
    final isPaper = !wall && !isQuiet && colour == null;
    final ink = colour != null
        ? Palette.ink
        : isPaper || (wall && isQuiet)
        ? Palette.deepBoard
        : Palette.text;
    return Semantics(
      button: true,
      child: Pressable(
        depth: 0.035,
        child: DecoratedBox(
          decoration: _lookOn(wall: wall),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () {
                ref.read(feedbackProvider).tap();
                onPressed();
              },
              child: CustomPaint(
                painter: isPaper ? const PaperCorners(size: 16) : null,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: text.titleLarge!.copyWith(
                            color: ink,
                            fontSize: isQuiet ? 24 : 28,
                          ),
                        ),
                        if (detail != null)
                          Text(
                            detail,
                            textAlign: TextAlign.center,
                            style: text.bodyMedium!.copyWith(
                              fontSize: 15,
                              color: isPaper ? Palette.quietInk : ink,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What a key is made of.
enum KeyKind {
  /// A white card.
  paper,

  /// An oval key of a [Calculator].
  slate,
}

/// How an answer key looks once the answer is known.
enum KeyMark { none, right, wrong }

/// One key of a number pad, or one shape to tap.
class AnswerKey extends StatelessWidget {
  const new({
    required this.label,
    required this.area,
    required this.onTap,
    required this.child,
    this.mark = KeyMark.none,
    this.lit = false,
    this.glows = false,
    this.radius = 10,
    this.kind = KeyKind.paper,
    this.popDelay = Duration.zero,
    super.key,
  });

  /// What a screen reader says.
  final String label;
  final Area area;

  /// Null while the key does nothing.
  final VoidCallback? onTap;

  /// Builds the key's face in the given colour.
  final Widget Function(Color ink) child;
  final KeyMark mark;

  /// Whether the key is filled with the area's colour.
  final bool lit;

  /// Whether the filled key also shines on what is around it.
  final bool glows;
  final double radius;
  final KeyKind kind;

  /// How long a right key waits before it jumps.
  final Duration popDelay;

  @override
  Widget build(BuildContext context) {
    final filled = lit || mark == KeyMark.right;
    final isLow = kind == KeyKind.slate && CoachSpot.isTight(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: switch (mark) {
        KeyMark.none => label,
        KeyMark.right => say('$label, right', '$label، صحيح'),
        KeyMark.wrong => say('$label, wrong', '$label، خطأ'),
      },
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        enabled: onTap != null,
        depth: 0.08,
        child: Pop(
          trigger: mark == KeyMark.right ? mark : null,
          delay: popDelay,
          child: Glide(
            value: filled ? 1 : 0,
            // Filling is faster than emptying, like a lamp.
            duration: Duration(milliseconds: filled ? 70 : 160),
            builder: (context, fill) => _face(fill, isLow: isLow),
          ),
        ),
      ),
    );
  }

  /// The key while it is filled with its colour from 0 to 1. A low key has
  /// straight sides, which leave more room for its digit.
  Widget _face(double fill, {required bool isLow}) {
    final shine = glows || mark == KeyMark.right ? fill : 0.0;
    final isSlate = kind == KeyKind.slate;
    final full = mark == KeyMark.right || isSlate ? Palette.right : area.colour;
    final isWrong = mark == KeyMark.wrong;
    final base = isSlate ? const Color(0xFF5B6B86) : Palette.paper;
    final colour = Color.lerp(base, full, fill)!;
    final edge = Color.lerp(
      isSlate ? const Color(0xFF3A4760) : Palette.darkMetal,
      Color.lerp(full, Palette.ink, 0.45),
      fill,
    )!;
    final side = isWrong
        ? const BorderSide(color: Palette.wrongOnPaper, width: 4)
        : BorderSide(color: edge, width: 2);
    final shape = isLow
        ? StadiumBorder(side: side)
        : isSlate
        ? OvalBorder(side: side)
        : RoundedRectangleBorder(
            side: side,
            borderRadius: BorderRadius.circular(radius),
          );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        color: isSlate ? null : colour,
        gradient: isSlate
            ? RadialBlend(
                center: const Alignment(-0.2, -0.6),
                radius: 1.1,
                colors: [Color.lerp(colour, Colors.white, 0.32)!, colour],
              )
            : null,
        shadows: [
          if (shine > 0)
            BoxShadow(
              color: full.withValues(alpha: 0.5 * shine),
              blurRadius: 22,
            ),
          BoxShadow(color: edge, offset: const Offset(0, 3)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: child(
              isWrong
                  ? Palette.wrongOnPaper
                  : Color.lerp(
                      isSlate ? Colors.white : Palette.ink,
                      Palette.ink,
                      fill,
                    )!,
            ),
          ),
        ),
      ),
    );
  }
}
