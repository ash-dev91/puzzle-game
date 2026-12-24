import 'dart:math';

import 'package:brain_crown/language.dart';
import 'package:flutter/widgets.dart';

/// Puzzles and sums look the same in every language, so they always go from
/// left to right.
class LeftToRight extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Directionality(textDirection: TextDirection.ltr, child: child);
}

/// Words inside a puzzle, in the direction of their language.
class InWords extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Directionality(textDirection: spokenLanguage.direction, child: child);
}

/// A drawing that turns around when the page goes from right to left.
class Mirrored extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform(
    alignment: Alignment.center,
    transform: isRightToLeft(context)
        ? Matrix4.rotationY(pi)
        : Matrix4.identity(),
    child: child,
  );
}

bool isRightToLeft(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl;
