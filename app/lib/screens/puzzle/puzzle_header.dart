import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The top of every puzzle: its name, and which question this is.
class PuzzleHeader extends StatelessWidget {
  const new({
    required this.puzzle,
    required this.place,
    required this.onQuit,
    this.marks,
    super.key,
  });

  final Puzzle puzzle;

  /// Right and wrong answers to show as dots after the [place], with null for a
  /// question still to come.
  final List<bool?>? marks;

  /// Such as `Question 3 of 5`.
  final String place;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ChalkBar(
        title: puzzle.title,
        left: QuitButton(onQuit),
        right: RoundBadge.area(puzzle.area),
      ),
      DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD2D2E0), Color(0xFFB0B0C6)],
          ),
          border: Border(
            bottom: BorderSide(color: Palette.darkMetal, width: 2),
          ),
        ),
        child: Center(
          heightFactor: 1,
          child: Container(
            constraints: const BoxConstraints(maxWidth: maxContentWidth - 32),
            height: 32,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Palette.paper,
              border: Border.all(color: Palette.darkMetal, width: 1.5),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 14,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      place,
                      style: plainStyle(
                        15,
                        Palette.ink,
                      ).copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                if (marks case final marks?)
                  AnswerDots(marks, colour: Palette.background, size: 20),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

/// The cross that stops a game.
class QuitButton extends StatelessWidget {
  const new(this.onQuit, {this.tooltip = 'Stop', super.key});

  final VoidCallback onQuit;
  final String tooltip;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onQuit,
    tooltip: tooltip,
    iconSize: 30,
    color: Palette.text,
    icon: const Icon(Icons.close_rounded),
  );
}

/// What to do now, or how it went, in a white pill.
class AskPill extends StatelessWidget {
  const new(this.words, {this.wasRight, super.key});

  final String words;

  /// Shown as a sign before the words, or null before the answer.
  final bool? wasRight;

  @override
  Widget build(BuildContext context) {
    final wasRight = this.wasRight;
    final colour = switch (wasRight) {
      null => Palette.darkMetal,
      true => const Color(0xFF2F8A4B),
      false => Palette.wrongOnPaper,
    };
    return Container(
      height: 58,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: BoxDecoration(
        color: Palette.paper,
        border: Border.all(color: colour, width: wasRight == null ? 2 : 3),
        borderRadius: BorderRadius.circular(29),
      ),
      child: LayoutBuilder(
        builder: (context, limits) => FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: limits.maxWidth),
            child: Entrance(
              key: ValueKey(words),
              duration: const Duration(milliseconds: 260),
              from: const Offset(0, 6),
              scaleFrom: 0.9,
              curve: const Springy(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  if (wasRight != null)
                    ExcludeSemantics(
                      child: Icon(
                        wasRight
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 30,
                        color: colour,
                      ),
                    ),
                  Flexible(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        words,
                        textAlign: TextAlign.center,
                        // Keeps the sign close to words on two lines.
                        textWidthBasis: TextWidthBasis.longestLine,
                        style: plainStyle(
                          18,
                          Palette.ink,
                        ).copyWith(fontWeight: FontWeight.w500),
                      ),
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

/// The time that is left, at the bottom of a puzzle.
class TimeFooter extends StatelessWidget {
  const new({required this.timeLeft, required this.leaving, super.key});

  /// From 1 to 0.
  final ValueListenable<double> timeLeft;

  /// From 0 to 1 while the time fills up for the next question.
  final ValueListenable<double> leaving;

  @override
  Widget build(BuildContext context) => MetalFooter(
    padding: const EdgeInsets.fromLTRB(16, 9, 16, 11),
    child: Row(
      spacing: 10,
      children: [
        const Icon(Icons.timer_outlined, size: 28, color: Palette.ink),
        Expanded(
          child: CustomPaint(
            size: const Size(double.infinity, 20),
            painter: _TimeBarPainter(timeLeft, leaving),
          ),
        ),
      ],
    ),
  );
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
  new(this.timeLeft, this.leaving)
    : super(repaint: Listenable.merge([timeLeft, leaving]));

  final ValueListenable<double> timeLeft;
  final ValueListenable<double> leaving;

  @override
  void paint(Canvas canvas, Size size) {
    final left = timeLeft.value;
    final refill = Curves.easeInOut.transform(leaving.value);
    final frame = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      const Radius.circular(4),
    );
    final room = (Offset.zero & size).deflate(4);
    canvas
      ..drawRRect(frame, Paint()..color = Palette.paper)
      ..drawRRect(
        frame,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFF6F7089),
      )
      ..drawRect(
        Rect.fromLTWH(
          room.left,
          room.top,
          room.width * (left + (1 - left) * refill),
          room.height,
        ),
        Paint()..color = Palette.background,
      );
  }

  @override
  bool shouldRepaint(_TimeBarPainter old) => old.timeLeft != timeLeft;
}
