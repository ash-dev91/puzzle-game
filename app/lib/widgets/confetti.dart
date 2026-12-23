import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/drawing/burst.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Paper that flies up where the crown lands on a [brain].
class Confetti extends StatelessWidget {
  const new({
    required this.time,
    required this.leader,
    required this.brain,
    super.key,
  });

  static const length = Duration(milliseconds: 2200);

  /// From 0 to 1 over [length].
  final ValueListenable<double> time;

  /// The area with the crown.
  final Area leader;
  final Widget brain;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      brain,
      Positioned.fill(
        child: IgnorePointer(
          child: LayoutBuilder(
            builder: (context, limits) => CustomPaint(
              painter: BurstPainter(
                time: time,
                length: length,
                kind: BurstKind.confetti,
                origin: BrainView.crownSpot(leader, limits.biggest),
                colours: [
                  leader.colour,
                  Colors.white,
                  for (final area in Area.values)
                    if (area != leader) area.colour,
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
