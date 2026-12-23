import 'dart:math';

import 'package:brain_crown/drawing/picture_pieces.dart';
import 'package:brain_crown/drawing/scene_painter.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Eight tiles of a picture in a wooden frame. The missing one joins them
/// when the picture is whole.
class SliderView extends StatelessWidget {
  const new({
    required this.scene,
    required this.tiles,
    this.isWhole = false,
    this.pulled = const {},
    this.pull = Offset.zero,
    super.key,
  });

  final Scene scene;

  /// The tile at each place, row by row.
  final List<int> tiles;

  /// Whether the picture is finished, with all gaps closed.
  final bool isWhole;

  /// The tiles under the finger, or pushed along by it.
  final Set<int> pulled;

  /// How far they are away from their places, in tiles.
  final Offset pull;

  /// The width of the frame around the tiles.
  static double frameOf(Size size) => size.shortestSide * 0.035;

  static const _slide = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: LayoutBuilder(
      builder: (context, limits) {
        final frame = frameOf(limits.biggest);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF9A6A3F), Color(0xFF6E4526)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(frame),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: ColoredBox(
                color: const Color(0xFF2E1D10),
                child: _tiles(limits.biggest.shortestSide - 2 * frame),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _tiles(double side) {
    final tile = side / SliderTask.side;
    return Glide(
      value: isWhole ? 0 : 1,
      builder: (context, apart) => Stack(
        children: [
          for (var id = 0; id < tiles.length; id++)
            if (id != SliderTask.hole)
              _tile(id, tile, side, apart)
            else if (isWhole)
              _lastTile(tile, side, apart),
          // It hides the thin lines between joined tiles.
          if (isWhole)
            Positioned.fill(
              child: Entrance(
                delay: const Duration(milliseconds: 380),
                duration: const Duration(milliseconds: 120),
                from: Offset.zero,
                child: CustomPaint(painter: ScenePainter(scene)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tile(int id, double tile, double side, double apart) {
    final place = tiles.indexOf(id);
    final offset = pulled.contains(id) ? pull : Offset.zero;
    return AnimatedPositioned(
      key: ValueKey(id),
      // A tile under the finger follows at once.
      duration: pulled.contains(id) ? Duration.zero : _slide,
      curve: Curves.easeOutCubic,
      left: (place % SliderTask.side + offset.dx) * tile,
      top: (place ~/ SliderTask.side + offset.dy) * tile,
      width: tile,
      height: tile,
      child: _Tile(scene, id: id, side: side, apart: apart),
    );
  }

  /// The tile that fills the hole in the end.
  Widget _lastTile(double tile, double side, double apart) => Positioned(
    right: 0,
    bottom: 0,
    width: tile,
    height: tile,
    child: Entrance(
      delay: const Duration(milliseconds: 90),
      duration: const Duration(milliseconds: 340),
      from: Offset.zero,
      scaleFrom: 0.4,
      curve: const Springy(8),
      child: _Tile(scene, id: SliderTask.hole, side: side, apart: apart),
    ),
  );
}

/// One tile, with its number in a corner until the picture is whole.
class _Tile extends StatelessWidget {
  const new(
    this.scene, {
    required this.id,
    required this.side,
    required this.apart,
  });

  final Scene scene;
  final int id;

  /// The width of the whole picture.
  final double side;

  /// 1 while the tiles are apart, and 0 when they have joined.
  final double apart;

  @override
  Widget build(BuildContext context) {
    final tile = side / SliderTask.side;
    final gap = 1.5 * apart;
    return Padding(
      padding: EdgeInsets.all(gap),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10 * apart),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: PiecePainter(
                  scene,
                  whole: Size.square(side),
                  corner:
                      Offset(
                            1.0 * (id % SliderTask.side),
                            1.0 * (id ~/ SliderTask.side),
                          ) *
                          tile +
                      Offset(gap, gap),
                ),
              ),
            ),
            // Light from above, on the edge of each tile.
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10 * apart),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4 * apart),
                  width: 2,
                ),
              ),
            ),
            if (id != SliderTask.hole)
              Positioned(
                left: tile * 0.07,
                top: tile * 0.07,
                child: Opacity(
                  opacity: apart,
                  child: _Number(id + 1, size: min(30, tile * 0.27)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const new(this.number, {required this.size});

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: Palette.ink.withValues(alpha: 0.8),
    child: MediaQuery.withNoTextScaling(
      child: Text(
        '$number',
        style: Theme.of(context).textTheme.labelLarge!
            .copyWith(fontSize: size * 0.56, height: 1, color: Palette.text),
      ),
    ),
  );
}
