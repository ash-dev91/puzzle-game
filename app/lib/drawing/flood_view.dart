import 'package:brain_crown/drawing/shapes.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Coloured tiles, where the patch from the top left corner is one piece.
class FloodView extends StatelessWidget {
  const new({
    required this.side,
    required this.tiles,
    this.hasWave = true,
    super.key,
  });

  final int side;

  /// The colour of each tile, row by row.
  final List<Tint> tiles;

  /// Whether a new colour runs over the tiles one by one. Otherwise they all
  /// change at once, which suits moves that follow each other fast.
  final bool hasWave;

  @override
  Widget build(BuildContext context) {
    final patch = FloodQuestion.patch(tiles, side);
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            for (var row = 0; row < side; row++)
              Expanded(
                child: Row(
                  children: [
                    for (var column = 0; column < side; column++)
                      Expanded(
                        child: _Tile(
                          tiles[row * side + column],
                          isInPatch: patch.contains(row * side + column),
                          distance: hasWave ? row + column : 0,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const new(this.tint, {required this.isInPatch, required this.distance});

  final Tint tint;
  final bool isInPatch;

  /// Steps from the corner. A new colour runs outwards like a wave.
  final int distance;

  static const _change = 140;
  static const _perStep = 28;

  @override
  Widget build(BuildContext context) {
    final wait = _perStep * distance;
    final colour = tint.colour;
    return LayoutBuilder(
      builder: (context, limits) {
        final size = limits.biggest.shortestSide;
        return AnimatedContainer(
          duration: lessMotionOf(context)
              ? Duration.zero
              : Duration(milliseconds: wait + _change),
          curve: Interval(wait / (wait + _change), 1),
          margin: EdgeInsets.all(isInPatch ? 0 : size * 0.05),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colour,
            // Hides the thin gaps between the tiles of the patch.
            boxShadow: [
              if (isInPatch) BoxShadow(color: colour, spreadRadius: 0.7),
            ],
            borderRadius: BorderRadius.circular(isInPatch ? 0 : size * 0.2),
          ),
          child: ShapeIcon(
            tint.mark,
            size: size * 0.4,
            colour: Palette.ink.withValues(alpha: 0.45),
          ),
        );
      },
    );
  }
}
