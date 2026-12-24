import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sharing.dart';
import 'package:brain_crown/drawing/area_icon.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Two brains side by side, after the same test.
class DuelScreen extends ConsumerWidget {
  const new(this.friend, {super.key});

  final ChallengeCode friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final result = ref.watch(progressProvider).resultOf(friend.seed)!;
    final mine = result.rounded;
    final theirs = friend.scores;
    final myCode = ChallengeCode.of(friend.seed, result);
    return PageBody(
      children: [
        const SizedBox(height: 8),
        Text(
          switch (Duel.between(mine, theirs)) {
            Duel.won => say('You win', 'فزت'),
            Duel.draw => say('It’s a draw', 'تعادل'),
            Duel.lost => say('Your friend wins', 'فاز صديقك'),
          },
          textAlign: TextAlign.center,
          style: text.headlineLarge,
        ),
        const PageGap(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 18,
          children: [
            Expanded(
              child: Entrance(
                duration: const Duration(milliseconds: 460),
                from: const Offset(-60, 0),
                child: _Side(
                  name: say('You', 'أنت'),
                  scores: mine,
                  crown: result.crown,
                ),
              ),
            ),
            Expanded(
              child: Entrance(
                duration: const Duration(milliseconds: 460),
                from: const Offset(60, 0),
                child: _Side(
                  name: say('Friend', 'صديقك'),
                  scores: theirs,
                  crown: _crownOf(theirs),
                ),
              ),
            ),
          ],
        ),
        const PageGap(),
        for (final area in Area.values)
          _AreaDuel(area: area, mine: mine[area]!, theirs: theirs[area]!),
        const PageGap(),
        BigButton(
          label: say('Send your code back', 'أرسل رمزك إليه'),
          detail: '$myCode',
          onPressed: () =>
              ref.read(sharerProvider).shareText(challengeText(myCode)),
        ),
        const SizedBox(height: 10),
        BigButton.quiet(
          label: say('Back to home', 'العودة إلى الرئيسية'),
          onPressed: () => context.go('/'),
        ),
      ],
    );
  }

  /// A code holds no times, so the first of two equal areas gets the crown.
  static Area? _crownOf(Map<Area, int> scores) {
    final best = Area.values.reduce((a, b) => scores[b]! > scores[a]! ? b : a);
    return scores[best] == 0 ? null : best;
  }
}

class _Side extends ConsumerWidget {
  const new({required this.name, required this.scores, required this.crown});

  final String name;
  final Map<Area, int> scores;
  final Area? crown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final overall = Duel.overall(scores);
    return Column(
      spacing: 8,
      children: [
        Glide(
          from: 0,
          value: 1,
          duration: const Duration(milliseconds: 1600),
          curve: const Interval(0.35, 1),
          builder: (context, drop) => BrainView(
            light: lightOf(scores, crown),
            leader: crown,
            crownDrop: drop,
            lessMotion: lessMotionOf(context),
            label: crown == null
                ? say('$name, crown on no area', '$name، بلا تاج')
                : say(
                    '$name, crown on ${crown!.title}',
                    '$name، التاج على ${crown!.title}',
                  ),
          ),
        ),
        MergeSemantics(
          child: Column(
            children: [
              Text('$overall%', style: text.headlineMedium),
              Text(
                name,
                style: text.bodyMedium!.copyWith(color: Palette.quietText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One area's two scores, with the higher one bold.
class _AreaDuel extends StatelessWidget {
  const new({required this.area, required this.mine, required this.theirs});

  final Area area;
  final int mine;
  final int theirs;

  @override
  Widget build(BuildContext context) => Semantics(
    label: say(
      '${area.title}, you $mine percent, friend $theirs percent',
      '${area.title}، أنت $mine بالمئة، صديقك $theirs بالمئة',
    ),
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: _score(context, mine, wins: mine > theirs)),
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 8,
                children: [
                  AreaIcon(area, colour: area.colour),
                  Text(
                    area.title,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _score(context, theirs, wins: theirs > mine)),
        ],
      ),
    ),
  );

  Widget _score(BuildContext context, int score, {required bool wins}) {
    final style = Theme.of(context).textTheme.titleMedium!;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '$score%',
        style: wins
            ? style
            : style.copyWith(
                fontWeight: FontWeight.w400,
                color: Palette.quietText,
              ),
      ),
    );
  }
}
