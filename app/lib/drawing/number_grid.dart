import 'dart:math';

import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Numbers in a grid with a path over them.
class NumberGrid extends StatelessWidget {
  const new({
    required this.columns,
    required this.numbers,
    required this.path,
    this.next = const {},
    this.isSolved = false,
    super.key,
  });

  final int columns;
  final List<int> numbers;

  /// The places on the path, in order.
  final List<int> path;

  /// The places the path can go to.
  final Set<int> next;

  /// Whether the path is right. A wave then runs along it.
  final bool isSolved;

  int get _rows => numbers.length ~/ columns;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: columns / _rows,
    child: LayoutBuilder(
      builder: (context, limits) {
        final cell = limits.maxWidth / columns;
        return CustomPaint(
          foregroundPainter: _FlagPainter(cell),
          child: Column(
            children: [
              for (var row = 0; row < _rows; row++)
                Expanded(
                  child: Row(
                    children: [
                      for (var column = 0; column < columns; column++)
                        Expanded(
                          child: _cell(context, row * columns + column, cell),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );

  Widget _cell(BuildContext context, int place, double size) {
    final isOnPath = path.contains(place);
    return CustomPaint(
      painter: _LinkPainter([
        for (var i = 1; i < path.length; i++)
          if (path[i] == place)
            _direction(place, path[i - 1])
          else if (path[i - 1] == place)
            _direction(place, path[i]),
      ]),
      child: Padding(
        padding: EdgeInsets.all(size * 0.07),
        child: Pop(
          trigger: isOnPath ? isSolved : null,
          delay: Duration(
            milliseconds: isSolved ? 45 * max(0, path.indexOf(place)) : 0,
          ),
          size: isSolved ? 0.16 : 0.1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isOnPath ? Palette.calculation : Palette.card,
              borderRadius: BorderRadius.circular(size * 0.22),
              border: Border.all(
                color: next.contains(place)
                    ? Palette.calculation
                    : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                signed(numbers[place]),
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontSize: size * 0.36,
                  color: isOnPath ? Palette.ink : Palette.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Offset _direction(int from, int to) => Offset(
    (to % columns - from % columns).toDouble(),
    (to ~/ columns - from ~/ columns).toDouble(),
  );

  /// The number with a real minus sign.
  static String signed(int number) => number < 0 ? '−${-number}' : '$number';
}

/// Joins a place on the path to the places before and after it.
class _LinkPainter extends CustomPainter {
  const new(this.directions);

  final List<Offset> directions;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final paint = Paint()
      ..color = Palette.calculation
      ..strokeWidth = size.width * 0.2;
    for (final direction in directions) {
      canvas.drawLine(middle, middle + direction * (size.width / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_LinkPainter old) => true;
}

/// A small flag on the last place.
class _FlagPainter extends CustomPainter {
  const new(this.cell);

  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    const icon = Icons.flag_rounded;
    TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: cell * 0.26,
            color: Palette.quietText,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(
        canvas,
        Offset(size.width - cell * 0.38, size.height - cell * 0.38),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.cell != cell;
}

/// How a path grows as the player taps or drags over the grid.
extension PathSteps on PathQuestion {
  /// The path after the player touches [place]. Going back along the path
  /// takes the last part away. Null when nothing changes.
  List<int>? touched(List<int> path, int place) {
    final at = path.indexOf(place);
    if (at == path.length - 1) return null;
    if (at >= 0) return path.sublist(0, at + 1);
    return canStep(path.last, place) ? [...path, place] : null;
  }

  /// The places that can come after [path].
  Set<int> nextFor(List<int> path) => {
    for (var place = 0; place < numbers.length; place++)
      if (!path.contains(place) && canStep(path.last, place)) place,
  };
}
