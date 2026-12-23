import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// One line on the receipt.
@immutable
class ReceiptLine {
  const new({
    required this.sum,
    required this.answer,
    this.typed = '',
    this.wasRight,
  });

  /// Such as `6 × 7 − 15`.
  final String sum;
  final int answer;
  final String typed;

  /// Null while the player can still answer.
  final bool? wasRight;
}

/// A till that prints one sum after another. The [lines] are the last ones,
/// with the newest at the end.
class ReceiptView extends StatelessWidget {
  const new({required this.lines, required this.taskMs, super.key});

  final List<ReceiptLine> lines;

  /// The time since the newest line began to come out.
  final ValueListenable<double> taskMs;

  static const double _till = 26;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limits) {
      final height = limits.maxHeight;
      final line = (height / 3).clamp(56.0, 96.0);
      final width = min(limits.maxWidth - 24, 380).toDouble();
      final shown = lines.reversed.take(5).toList();
      return MetalRim(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(MetalRim.radius),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              const Positioned.fill(
                child: ColoredBox(color: Color(0xFF2E2620)),
              ),
              AnimatedBuilder(
                animation: taskMs,
                builder: (context, _) {
                  final out = lessMotionOf(context)
                      ? 1.0
                      : const Springy(6)
                            .transform(partOf(taskMs.value, 0, 420));
                  return SizedBox(
                    width: width,
                    height: height,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _PaperPainter(line, -line * (1 - out)),
                          ),
                        ),
                        for (final (back, one) in shown.indexed)
                          Positioned(
                            left: 0,
                            right: 0,
                            height: line,
                            bottom: _till + line * (back - 1 + out) + 6,
                            child: _Line(one, isNewest: back == 0),
                          ),
                      ],
                    ),
                  );
                },
              ),
              // Old lines fade out at the top.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: height * 0.4,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF2E2620), Color(0x002E2620)],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                height: _till,
                child: CustomPaint(painter: _TillPainter()),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Line extends StatelessWidget {
  const new(this.line, {required this.isNewest});

  final ReceiptLine line;
  final bool isNewest;

  static const _right = Color(0xFF0E7A4C);
  static const _wrong = Color(0xFFC22F2F);

  @override
  Widget build(BuildContext context) {
    final style = plainStyle(36, Palette.ink).copyWith(height: 1.1);
    final wasRight = line.wasRight;
    final typed = line.typed;
    return Opacity(
      opacity: isNewest ? 1 : 0.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Shake(
          active: wasRight == false,
          child: Pop(
            trigger: (wasRight ?? false) ? line : null,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 12,
                children: [
                  Text('${line.sum} =', style: style),
                  if (wasRight == null)
                    _Typed(typed, style: style, digits: '${line.answer}'.length)
                  else ...[
                    if (!wasRight && typed.isNotEmpty)
                      Text(
                        typed,
                        style: style.copyWith(
                          color: _wrong,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: _wrong,
                          decorationThickness: 2,
                        ),
                      ),
                    Text(
                      '${line.answer}',
                      style: style.copyWith(
                        color: wasRight ? _right : Palette.ink,
                      ),
                    ),
                    Icon(
                      wasRight
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      size: 38,
                      color: wasRight ? _right : _wrong,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The box that the typed digits go into.
class _Typed extends StatelessWidget {
  const new(this.typed, {required this.style, required this.digits});

  final String typed;
  final TextStyle style;
  final int digits;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minWidth: 40 + 26.0 * digits),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Palette.calculation.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Palette.calculation, width: 3),
    ),
    child: Text(typed, style: style),
  );
}

/// The paper with a dotted line between two sums.
class _PaperPainter extends CustomPainter {
  const new(this.line, this.shift);

  /// The height of one line.
  final double line;

  /// How far the paper still has to come up, below 0 for down.
  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final paper = Offset.zero & size;
    canvas.drawRect(
      paper,
      Paint()
        ..shader = ui.Gradient.linear(
          paper.centerLeft,
          paper.centerRight,
          const [
            Color(0xFFE3D9C8),
            Color(0xFFFBF6EA),
            Color(0xFFFBF6EA),
            Color(0xFFE3D9C8),
          ],
          const [0, 0.08, 0.92, 1],
        ),
    );
    final dots = Paint()
      ..color = const Color(0xFFB9AC95)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var row = 0; row < 7; row++) {
      final y = size.height - ReceiptView._till - 3 - line * row - shift;
      for (var x = 14.0; x < size.width - 10; x += 9) {
        canvas.drawLine(Offset(x, y), Offset(x + 3, y), dots);
      }
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.shift != shift || old.line != line;
}

/// The slot that the paper comes out of.
class _TillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final till = Offset.zero & size;
    canvas
      ..drawRect(
        till,
        Paint()
          ..shader = ui.Gradient.linear(
            till.topCenter,
            till.bottomCenter,
            const [Color(0xFF6E5A45), Color(0xFF453729)],
          ),
      )
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width, 5),
        Paint()..color = const Color(0xFF17131F),
      );
  }

  @override
  bool shouldRepaint(_TillPainter old) => false;
}
