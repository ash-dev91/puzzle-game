import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/wording.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/growth_bar.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The four areas to choose from, and how far each has come.
class PractiseScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areas = ref.watch(progressProvider.select((one) => one.areas));
    return SimplePage(
      title: say('Practise one area', 'تدرّب على مجال واحد'),
      spacing: 16,
      children: [for (final area in Area.values) _AreaCard(areas[area]!)],
    );
  }
}

class _AreaCard extends ConsumerWidget {
  const new(this.progress);

  final AreaProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    child: Pressable(
      child: GestureDetector(
        onTap: () {
          ref.read(feedbackProvider).tap();
          context.go('/practise/${progress.area.key}');
        },
        child: PaperCard(
          hasCorners: false,
          padding: const EdgeInsets.all(16),
          child: Builder(
            builder: (context) {
              final text = Theme.of(context).textTheme;
              return Column(
                spacing: 12,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      RoundBadge.area(progress.area, size: 46),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            OneLine(
                              progress.area.title,
                              style: text.titleLarge,
                            ),
                            Text(
                              levelAndLight(progress),
                              style: text.bodySmall,
                            ),
                            if (progress.openTrial != null)
                              Text(
                                say('Trial open', 'اختبار الترقية مفتوح'),
                                style: text.labelLarge!.copyWith(
                                  color: Palette.wrongOnPaper,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  GrowthBar(progress),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
