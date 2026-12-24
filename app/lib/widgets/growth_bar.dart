import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/bar.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:material_ui/material_ui.dart';

/// The growth of one area from 0% to 100%, with a mark where each level
/// starts.
class GrowthBar extends StatelessWidget {
  const new(this.progress, {super.key});

  final AreaProgress progress;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!;
    return Column(
      spacing: 6,
      children: [
        Stack(
          children: [
            Bar(
              value: progress.growth / 100,
              colour: progress.area.colour,
              label: say(
                '${progress.growth.floor()} percent lit',
                'مضاء بنسبة ${progress.growth.floor()} بالمئة',
              ),
            ),
            for (final level in const [Level.junior, Level.master])
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional(level.ceiling / 50 - 1, 0),
                  child: const SizedBox(
                    width: 4,
                    height: double.infinity,
                    child: ColoredBox(color: Palette.deepBoard),
                  ),
                ),
              ),
          ],
        ),
        Row(
          children: [
            for (final level in Level.values)
              Expanded(
                flex: switch (level) {
                  Level.junior => 30,
                  Level.master => 40,
                  Level.genius => 30,
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    level.title,
                    style: style.copyWith(
                      color: level == progress.level
                          ? Theme.of(context).colorScheme.onSurface
                          : context.quietColour,
                      fontWeight: level == progress.level
                          ? FontWeight.w700
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
