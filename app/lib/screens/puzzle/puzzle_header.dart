import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The coloured top of every puzzle: what to do, and how long is left.
class PuzzleHeader extends StatelessWidget {
  const new({
    required this.area,
    required this.place,
    required this.title,
    required this.timeLeft,
    required this.onQuit,
    this.marks,
    super.key,
  });

  final Area area;

  /// Right and wrong answers to show as dots in place of the area's name, with
  /// null for a question still to come.
  final List<bool?>? marks;

  /// Such as `3/5`.
  final String place;
  final String title;

  /// From 1 to 0.
  final ValueListenable<double> timeLeft;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = text.labelLarge!.copyWith(color: Palette.ink);
    return Material(
      color: area.colour,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 24, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 56,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: onQuit,
                            tooltip: 'Stop',
                            iconSize: 30,
                            color: Palette.ink,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 8,
                          children: [
                            AreaIcon(area, colour: Palette.ink),
                            if (marks case final marks?)
                              AnswerDots(marks, colour: Palette.ink)
                            else
                              Text(area.title, style: name),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          place,
                          style: name,
                          textAlign: TextAlign.right,
                          semanticsLabel:
                              'Question ${place.replaceFirst('/', ' of ')}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: SizedBox(
                      height: 68,
                      child: LayoutBuilder(
                        builder: (context, limits) => FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: limits.maxWidth,
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: text.headlineMedium!.copyWith(
                                  color: Palette.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: CustomPaint(
                      size: const Size(double.infinity, 10),
                      painter: _TimeBarPainter(timeLeft, area.colour),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A dot for each question of a trial: a tick, a cross, or an empty ring.
class AnswerDots extends StatelessWidget {
  const new(this.marks, {required this.colour, this.size = 22, super.key});

  final List<bool?> marks;
  final Color colour;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '${marks.where((mark) => mark ?? false).length} right, '
        '${marks.where((mark) => mark == false).length} wrong',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: size / 5,
      children: [
        for (final mark in marks)
          Icon(
            switch (mark) {
              true => Icons.check_circle_rounded,
              false => Icons.cancel_outlined,
              null => Icons.circle_outlined,
            },
            size: size,
            color: mark == null ? colour.withValues(alpha: 0.4) : colour,
          ),
      ],
    ),
  );
}

/// Repaints with the clock without rebuilding the screen.
class _TimeBarPainter extends CustomPainter {
  const new(this.timeLeft, this.colour) : super(repaint: timeLeft);

  final ValueListenable<double> timeLeft;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final track = Color.lerp(colour, Palette.ink, 0.35)!;
    final radius = Radius.circular(size.height / 2);
    canvas
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, radius))
      ..drawColor(track, BlendMode.src)
      ..drawRRect(
        RRect.fromLTRBR(0, 0, size.width * timeLeft.value, size.height, radius),
        Paint()..color = Palette.ink,
      );
  }

  @override
  bool shouldRepaint(_TimeBarPainter old) =>
      old.timeLeft != timeLeft || old.colour != colour;
}
