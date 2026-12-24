import 'package:brain_crown/widgets/direction.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:material_ui/material_ui.dart';

/// How far a screen slides while it comes or goes.
const double _slide = 44;

/// The old screen moves aside and fades before the new one comes in, so the
/// two never show through each other.
class GamePageTransitions extends PageTransitionsBuilder {
  const new();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _Passing(
    passing: secondaryAnimation,
    isBelow: true,
    child: _Passing(passing: animation, isBelow: false, child: child),
  );
}

/// Follows one end of a change between two screens.
class _Passing extends StatelessWidget {
  const new({
    required this.passing,
    required this.isBelow,
    required this.child,
  });

  /// From 0, with only the lower screen, to 1, with only the upper one.
  final Animation<double> passing;

  /// Whether [child] is the lower screen.
  final bool isBelow;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: passing,
    child: child,
    builder: (context, child) {
      // How much of this screen is here, whichever way the change goes.
      final here = isBelow ? 1 - passing.value : passing.value;
      final isLeaving = isBelow == (passing.status != AnimationStatus.reverse);
      final shift = isLeaving
          ? 1 - Curves.easeInCubic.transform(1 - here)
          : Curves.easeOutCubic.transform(partOf(here, 0.18, 1));
      return Opacity(
        opacity: isLeaving ? partOf(here, 0.67, 1) : partOf(here, 0.33, 0.8),
        child: Transform.translate(
          offset: lessMotionOf(context)
              ? Offset.zero
              : Offset(
                  (isBelow == isRightToLeft(context) ? _slide : -_slide) *
                      (1 - shift),
                  0,
                ),
          child: child,
        ),
      );
    },
  );
}

/// Changes between the parts of one game. The part that leaves moves aside
/// and can't be touched, and the new one brings in its own pieces.
class PartSwitcher extends StatelessWidget {
  const new({required this.child, super.key});

  /// Give each part its own key.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 300),
    layoutBuilder: (current, leaving) =>
        Stack(fit: StackFit.expand, children: [...leaving, ?current]),
    transitionBuilder: (child, animation) => AnimatedBuilder(
      key: child.key,
      animation: animation,
      child: child,
      builder: (context, child) {
        final isLeaving = animation.status == AnimationStatus.reverse;
        final gone = isLeaving ? 1 - animation.value : 0.0;
        return IgnorePointer(
          ignoring: isLeaving,
          child: ExcludeSemantics(
            excluding: isLeaving,
            child: TickerMode(
              enabled: !isLeaving,
              child: Opacity(
                opacity: isLeaving
                    ? 1 - partOf(gone, 0, 0.35)
                    : partOf(animation.value, 0.33, 0.75),
                child: Transform.translate(
                  offset: lessMotionOf(context)
                      ? Offset.zero
                      : Offset(
                          (isRightToLeft(context) ? _slide : -_slide) *
                              Curves.easeInCubic.transform(gone),
                          0,
                        ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    ),
    child: child,
  );
}
