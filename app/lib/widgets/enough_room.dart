import 'dart:math';
import 'dart:ui' show DisplayFeature;

import 'package:material_ui/material_ui.dart';

/// Gives the game as much room as a small phone has, also in a lower or
/// narrower window, such as one half of the screen. There it draws everything
/// smaller, so that the pictures of the puzzles never lose their room to the
/// buttons.
class EnoughRoom extends StatelessWidget {
  const new({required this.child, super.key});

  /// The room between the phone's own bars that every page fits into.
  static const least = Size(320, 590);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.of(context);
    final free = window.viewPadding.deflateSize(window.size);
    // A window has no size yet when the game starts.
    final scale = free.isEmpty
        ? 1.0
        : [
            1.0,
            free.width / least.width,
            free.height / least.height,
          ].reduce(min);
    final size = window.size / scale;
    // The parts stay the same in a large window, so that a page keeps its state
    // when the window changes.
    return FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery(
          data: window.copyWith(
            size: size,
            devicePixelRatio: window.devicePixelRatio * scale,
            padding: window.padding / scale,
            viewPadding: window.viewPadding / scale,
            viewInsets: window.viewInsets / scale,
            systemGestureInsets: window.systemGestureInsets / scale,
            displayFeatures: [
              for (final feature in window.displayFeatures)
                DisplayFeature(
                  bounds:
                      feature.bounds.topLeft / scale &
                      feature.bounds.size / scale,
                  type: feature.type,
                  state: feature.state,
                ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
