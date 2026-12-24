import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/classic/medal_view.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/classic/exercise_card.dart';
import 'package:brain_crown/screens/classic/exercise_words.dart';
import 'package:brain_crown/screens/classic/rating_card.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every exercise of the Classic mode, to play one by itself.
class ExercisesPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final classic = ref.watch(progressProvider.select((one) => one.classic));
    return SimplePage(
      title: say('All exercises', 'كل التمارين'),
      spacing: 10,
      children: [
        Text(
          say(
            'Play one round as often as you like. Each has three levels: '
                'Junior, Master and Genius. Gold opens the next one.',
            'العب أي جولة متى شئت. لكل تمرين ثلاثة مستويات: '
                'مبتدئ وخبير وعبقري. الميدالية الذهبية تفتح المستوى التالي.',
          ),
          style: text.bodyMedium!.copyWith(color: Palette.quietText),
        ),
        const Padding(padding: EdgeInsets.only(top: 6), child: RatingCard()),
        for (final area in Exercise.areasInOrder) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              spacing: 8,
              children: [
                AreaIcon(area, colour: area.colour),
                Flexible(
                  child: Text(
                    area.title,
                    style: text.titleLarge!.copyWith(color: area.chalk),
                  ),
                ),
              ],
            ),
          ),
          for (final exercise in Exercise.of(area))
            if (classic.isUnlocked(exercise))
              ExerciseCard(
                exercise,
                detail: exercise.standingIn(classic),
                trailing: _Medals(classic, exercise),
                onTap: () => context.go('/classic/exercises/${exercise.key}'),
              )
            else
              LockedExercise(exercise),
        ],
      ],
    );
  }
}

/// A spot for the medal of each level.
class _Medals extends StatelessWidget {
  const new(this.classic, this.exercise);

  final ClassicProgress classic;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) => Semantics(
    label: [
      for (final level in Level.values)
        if (classic.medalOf(exercise, level) case final medal?)
          say(
            '${medal.name} in ${level.title}',
            '${medal.title} في ${level.title}',
          )
        else if (!classic.isOpen(exercise, level))
          say('${level.title} locked', '${level.title} مقفل'),
    ].join(comma),
    excludeSemantics: true,
    child: Row(
      spacing: 4,
      children: [
        for (final level in Level.values)
          _spot(
            classic.medalOf(exercise, level),
            isOpen: classic.isOpen(exercise, level),
          ),
      ],
    ),
  );

  Widget _spot(Medal? medal, {required bool isOpen}) => medal != null
      ? MedalDot(medal)
      : Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: isOpen
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFB4B5C8), width: 2),
                )
              : null,
          child: isOpen
              ? null
              : const Icon(
                  Icons.lock_rounded,
                  size: 16,
                  color: Palette.quietInk,
                ),
        );
}
