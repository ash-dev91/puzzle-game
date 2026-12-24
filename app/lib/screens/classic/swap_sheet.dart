import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_card.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Asks which of the [choices] the player wants today in place of
/// [exercise]. Null means that it stays.
Future<Exercise?> askToSwap(
  BuildContext context, {
  required Exercise exercise,
  required List<Exercise> choices,
}) => showModalBottomSheet<Exercise>(
  context: context,
  backgroundColor: Palette.background,
  isScrollControlled: true,
  barrierLabel: say('Keep ${exercise.title}', 'أبقِ ${exercise.title}'),
  builder: (context) => _SwapSheet(exercise, choices),
);

class _SwapSheet extends ConsumerWidget {
  const new(this.exercise, this.choices);

  final Exercise exercise;
  final List<Exercise> choices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classic = ref.watch(progressProvider.select((one) => one.classic));
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              say('Swap ${exercise.title}?', 'استبدال ${exercise.title}؟'),
              style: text.headlineMedium,
            ),
            Text(
              say(
                'You can swap one exercise a day. '
                    'Which one do you want instead?',
                'يمكنك استبدال تمرين واحد كل يوم. أيها تريد بدلًا منه؟',
              ),
              style: text.bodyLarge!.copyWith(color: Palette.quietText),
            ),
            const SizedBox(height: 4),
            for (final choice in choices)
              ExerciseCard(
                choice,
                detail: choice.standingIn(classic),
                onTap: () => Navigator.pop(context, choice),
              ),
            const SizedBox(height: 4),
            BigButton.quiet(
              label: say('Keep ${exercise.title}', 'أبقِ ${exercise.title}'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
