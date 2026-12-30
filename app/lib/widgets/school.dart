import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/drawing/outline.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// How the phone draws its own bars in front of the board. The game goes on
/// behind them, up to the edges of the screen.
final SystemUiOverlayStyle barsOnBoard = SystemUiOverlayStyle.light.copyWith(
  statusBarColor: Colors.transparent,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
);

/// The same with the metal tray at the lower edge.
final SystemUiOverlayStyle barsOnTray = barsOnBoard.copyWith(
  systemNavigationBarIconBrightness: Brightness.dark,
);
final SystemUiOverlayStyle _barsOnWall = barsOnTray.copyWith(
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);

/// The board or the wall behind a whole screen.
class Ground extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: context.isOnWall ? _barsOnWall : barsOnBoard,
    child: CustomPaint(
      painter: context.isOnWall ? const _WallPainter() : const _BoardPainter(),
      // What moves in front doesn't paint the wall again.
      child: RepaintBoundary(child: SizedBox.expand(child: child)),
    ),
  );
}

class _BoardPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = Blend.linear(
          Offset.zero,
          size.bottomRight(Offset.zero),
          const [Color(0xFF295247), Color(0xFF326255), Color(0xFF264D42)],
          const [0, 0.5, 1],
        ),
    );
    // Where the sponge went over the chalk.
    final dust = Paint()
      ..shader = Blend.radial(
        Offset.zero,
        1,
        [
          for (final alpha in const [0.055, 0.045, 0.018, 0.0])
            Palette.text.withValues(alpha: alpha),
        ],
        const [0, 0.45, 0.78, 1],
      );
    for (final (x, y, turn) in const [
      (0.28, 0.3, -0.24),
      (0.74, 0.56, -0.35),
      (0.24, 0.84, 0.2),
    ]) {
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(turn)
        ..scale(0.33 * size.width + 30, 62)
        ..drawCircle(Offset.zero, 1, dust)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) => false;
}

/// Broad beams of light on a pale green wall.
class _WallPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFD5DDC0), BlendMode.src);
    void beam(List<(double, double)> corners, Color colour) => canvas.drawPath(
      Path()..addPolygon([
        for (final (x, y) in corners) Offset(x * size.width, y * size.height),
      ], true),
      Paint()..color = colour,
    );
    beam(const [(0, 0), (1, 0), (1, 0.31), (0, 0.73)], const Color(0xFFE3E9D0));
    beam(const [
      (0.38, 0),
      (1, 0),
      (1, 0.11),
      (0.15, 1),
      (0, 1),
      (0, 0.62),
    ], const Color(0xBFEEF2DF));
    beam(const [(1, 0.39), (1, 1), (0.64, 1)], const Color(0xB3C6D1AE));
  }

  @override
  bool shouldRepaint(_WallPainter old) => false;
}

/// The green bar with chalk words at the top of a puzzle.
class ChalkBar extends StatelessWidget {
  const new({
    required this.title,
    this.left,
    this.right,
    this.sideWidth = 50,
    super.key,
  });

  final String title;

  /// The room at both ends of the title.
  final double sideWidth;
  final Widget? left;
  final Widget? right;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AnnotatedRegion(value: barsOnBoard, child: _bar(context)),
      const _Metal(height: 9),
    ],
  );

  Widget _bar(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearBlend(
        colors: [Palette.deepBoard, Palette.background],
        stops: [0, 0.6],
      ),
      border: Border(bottom: BorderSide(color: Color(0xFF17332B), width: 3)),
    ),
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: 62,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: sideWidth,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: left,
                    ),
                  ),
                  Expanded(
                    child: OneLine(
                      title,
                      alignment: Alignment.center,
                      style: Theme.of(context).textTheme.headlineMedium!
                          .copyWith(color: Palette.text),
                    ),
                  ),
                  SizedBox(
                    width: sideWidth,
                    child: right == null ? null : Center(child: right),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Metal extends StatelessWidget {
  const new({this.height});

  final double? height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearBlend(colors: [Palette.lightMetal, Color(0xFFB0B0C6)]),
        border: Border(bottom: BorderSide(color: Palette.darkMetal, width: 2)),
      ),
    ),
  );
}

/// A band of metal below a [ChalkBar], with what belongs to it.
class MetalTray extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearBlend(colors: [Color(0xFFD2D2E0), Color(0xFFB0B0C6)]),
      border: Border(bottom: BorderSide(color: Palette.darkMetal, width: 2)),
    ),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: child,
        ),
      ),
    ),
  );
}

/// A band of metal at the bottom of the screen, behind a button or the time.
class MetalFooter extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 12, 18, 14),
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearBlend(colors: [Palette.lightMetal, Color(0xFFB0B0C6)]),
      border: Border(top: BorderSide(color: Palette.darkMetal, width: 2)),
    ),
    child: SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}

/// The four corners of a sheet of paper, one in the colour of each area.
class PaperCorners extends CustomPainter {
  const new({this.size = 20, this.inset = 6});

  final double size;
  final double inset;

  @override
  void paint(Canvas canvas, Size room) {
    final inner = (Offset.zero & room).deflate(inset);
    for (final (corner, right, down, colour) in [
      (inner.topLeft, 1.0, 1.0, Palette.calculation),
      (inner.topRight, -1.0, 1.0, Palette.memory),
      (inner.bottomLeft, 1.0, -1.0, Palette.visual),
      (inner.bottomRight, -1.0, -1.0, Palette.logic),
    ]) {
      canvas.drawPath(
        Path()..addPolygon([
          corner,
          corner + Offset(right * size, 0),
          corner + Offset(0, down * size),
        ], true),
        Paint()..color = colour,
      );
    }
  }

  @override
  bool shouldRepaint(PaperCorners old) => false;
}

/// A sheet of paper with coloured corners. Words on it are dark.
class PaperCard extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.hasCorners = true,
    this.cornerSize = 20,
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool hasCorners;
  final double cornerSize;

  static const decoration = BoxDecoration(
    color: Palette.paper,
    border: Border.fromBorderSide(
      BorderSide(color: Color(0xFF8E8FA6), width: 2),
    ),
    borderRadius: BorderRadius.all(Radius.circular(10)),
    boxShadow: [BoxShadow(color: Color(0xFFA9AABD), offset: Offset(0, 3))],
  );

  @override
  Widget build(BuildContext context) => WallTheme(
    child: DecoratedBox(
      decoration: decoration,
      child: CustomPaint(
        painter: hasCorners ? PaperCorners(size: cornerSize) : null,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// The tail of a speech bubble, which hangs from a [PaperCard].
class SpeechTail extends CustomPainter {
  const new({this.isSideways = false});

  /// Whether it points to the right and not down.
  final bool isSideways;

  @override
  void paint(Canvas canvas, Size size) {
    final tail = isSideways
        ? (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width, size.height * 0.6)
            ..lineTo(0, size.height))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width, size.height)
            ..lineTo(size.width * 0.75, 0));
    canvas
      ..drawPath(tail, Paint()..color = Palette.paper)
      ..drawPath(
        tail,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF8E8FA6),
      )
      // It grows out of the paper without a line between them.
      ..drawRect(
        isSideways
            ? Rect.fromLTWH(-3, 1, 4, size.height - 2)
            : Rect.fromLTWH(1, -4, size.width * 0.75 - 2, 6),
        Paint()..color = Palette.paper,
      );
  }

  @override
  bool shouldRepaint(SpeechTail old) => old.isSideways != isSideways;
}

/// A picture in a metal frame, where a puzzle is played.
class PictureFrame extends StatelessWidget {
  const new({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.colour = cream,
    super.key,
  });

  static const cream = Color(0xFFF6EDD3);
  static const night = Color(0xFF274468);

  final Widget child;
  final EdgeInsets padding;
  final Color colour;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFF3C4A5E),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFDAD9E6), width: 3),
      boxShadow: const [
        BoxShadow(color: Color(0x33000000), offset: Offset(0, 2)),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ColoredBox(
          color: colour,
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}

/// A thin metal frame over the edge of a drawing that fills its room.
class MetalRim extends StatelessWidget {
  const new({required this.child, super.key});

  /// The corners of a drawing that sits in a rim.
  static const double radius = 8;

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0xFFDAD9E6), width: 4),
    ),
    child: child,
  );
}

/// A blue calculator: what is typed at the top, and its [keys] below.
class Calculator extends StatelessWidget {
  const new({required this.display, required this.keys, this.below, super.key});

  final Widget display;
  final Widget keys;

  /// A line between the display and the keys.
  final Widget? below;

  static const Color _edge = Color(0xFF3E7896);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearBlend(
        colors: [Color(0xFFB9E1F4), Color(0xFF7DBCDD)],
      ),
      border: Border.all(color: _edge, width: 3),
      borderRadius: BorderRadius.circular(26),
      boxShadow: const [
        BoxShadow(color: Color(0xFF2F6582), offset: Offset(0, 5)),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 130),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              decoration: BoxDecoration(
                color: Palette.paper,
                border: Border.all(color: _edge, width: 4),
                borderRadius: BorderRadius.circular(65),
              ),
              child: FittedBox(fit: BoxFit.scaleDown, child: display),
            ),
          ),
          SizedBox(height: 34, child: Center(child: below)),
          Expanded(flex: 6, child: keys),
        ],
      ),
    ),
  );
}

final Map<Area, List<(Path, Color)>> _marks = {
  Area.visual: [
    (outline('M5 20C10 11 30 11 35 20C30 29 10 29 5 20Z'), Colors.white),
    (
      Path()..addOval(Rect.fromCircle(center: const Offset(20, 20), radius: 5)),
      const Color(0xFF3B6FB6),
    ),
  ],
  Area.memory: [
    (
      outline(
        'M20 13C16 10 11 10 7 12V28C11 26 16 26 20 29C24 26 29 26 33 28V12 '
        'C29 10 24 10 20 13ZM20 13V29',
      ),
      Colors.white,
    ),
  ],
  Area.logic: [
    (
      outline(
        'M9 13H16C14 7 24 7 22 13H30V20C36 18 36 28 30 26V32H9V26 '
        'C15 28 15 18 9 20Z',
      ),
      Colors.white,
    ),
  ],
};

final Path _signs = outline(
  'M10 13h8M14 9v8M23 13h8M11 25l6 6M17 25l-6 6M23 26h8M23 31h8',
);

/// The round sign of an area, or one with an [icon].
class RoundBadge extends StatelessWidget {
  const new area(Area this.area, {this.size = 40, super.key})
    : colour = null,
      icon = null;

  const new icon(
    IconData this.icon, {
    required Color this.colour,
    this.size = 40,
    super.key,
  }) : area = null;

  final Area? area;
  final Color? colour;
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _BadgePainter(area, colour ?? area!.colour),
    child: switch (icon) {
      null => null,
      final icon => SizedBox.square(
        dimension: size,
        child: Icon(icon, size: size * 0.6, color: Palette.ink),
      ),
    },
  );
}

class _BadgePainter extends CustomPainter {
  const new(this.area, this.colour);

  final Area? area;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    const middle = Offset(20, 20);
    canvas
      ..scale(size.shortestSide / 40)
      ..drawCircle(middle, 19.6, Paint()..color = Palette.text)
      ..drawCircle(middle, 17.4, Paint()..color = colour)
      ..drawPath(
        outline('M6 14A16 16 0 0 1 34 14A20 20 0 0 0 6 14Z'),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.4
      ..color = Palette.ink;
    if (area == Area.calculation) {
      canvas
        ..drawPath(_signs, line..strokeWidth = 6.4)
        ..drawPath(
          _signs,
          line
            ..strokeWidth = 3
            ..color = Colors.white,
        );
      return;
    }
    for (final (path, fill) in _marks[area] ?? const <(Path, Color)>[]) {
      canvas
        ..drawPath(path, Paint()..color = fill)
        ..drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.area != area || old.colour != colour;
}
