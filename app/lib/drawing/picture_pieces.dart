import 'package:brain_crown/drawing/scene_painter.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// A picture cut into pieces, which slide when they change places.
class PicturePieces extends StatelessWidget {
  const new({
    required this.scene,
    required this.columns,
    required this.pieces,
    this.selected,
    this.isDimmed,
    this.gap = 4,
    super.key,
  });

  final Scene scene;
  final int columns;

  /// The piece at each place, row by row.
  final List<int> pieces;

  /// The place of the piece that is picked up.
  final int? selected;

  /// Whether the piece at a place can't be used now.
  final bool Function(int place)? isDimmed;

  /// The space between pieces.
  final double gap;

  int get _rows => pieces.length ~/ columns;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: columns / _rows,
    child: LayoutBuilder(
      builder: (context, limits) {
        final whole = limits.biggest;
        final piece = Size(whole.width / columns, whole.height / _rows);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // In the order of the pieces, so that each keeps its own place in
            // the list. The one picked up is drawn last.
            for (final id in _drawingOrder)
              _place(pieces.indexOf(id), id, whole, piece),
          ],
        );
      },
    ),
  );

  List<int> get _drawingOrder {
    final top = selected == null ? null : pieces[selected!];
    return [
      for (var id = 0; id < pieces.length; id++)
        if (id != top) id,
      ?top,
    ];
  }

  Widget _place(int place, int id, Size whole, Size piece) {
    final isSelected = place == selected;
    return AnimatedPositioned(
      key: ValueKey(id),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      left: place % columns * piece.width,
      top: place ~/ columns * piece.height,
      width: piece.width,
      height: piece.height,
      child: AnimatedScale(
        scale: isSelected ? 1.06 : 1,
        duration: const Duration(milliseconds: 120),
        child: Padding(
          padding: EdgeInsets.all(gap / 2),
          child: AnimatedOpacity(
            opacity: isDimmed?.call(place) ?? false ? 0.45 : 1,
            duration: const Duration(milliseconds: 120),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(gap * 2),
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.transparent,
                  width: 4,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(gap * 2),
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: PiecePainter(
                      scene,
                      whole: whole,
                      corner: Offset(
                        id % columns * piece.width + gap / 2,
                        id ~/ columns * piece.height + gap / 2,
                      ),
                    ),
                    size: Size.infinite,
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

/// Paints the part of a scene that starts at [corner].
class PiecePainter extends CustomPainter {
  const new(this.scene, {required this.whole, required this.corner});

  final Scene scene;

  /// The size of the whole picture.
  final Size whole;
  final Offset corner;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(-corner.dx, -corner.dy);
    ScenePainter(scene).paint(canvas, whole);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PiecePainter old) =>
      old.scene != scene || old.whole != whole || old.corner != corner;
}
