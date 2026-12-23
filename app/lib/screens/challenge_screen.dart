import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/sharing.dart';
import 'package:brain_crown/flow/challenge_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/flow/random_game.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/screens/result_screen.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Type a friend's code, or make a new challenge.
class ChallengeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  final _typed = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  /// Goes to the test of the typed code, or straight to the comparison if the
  /// player has finished it before.
  void _useCode() {
    final code = ChallengeCode.find(_typed.text);
    final progress = ref.read(progressProvider);
    final today = ref.read(progressProvider.notifier).today;
    final day = code?.seed.day;
    if (_typed.text.trim().isEmpty) {
      _show('Type or paste your friend’s code first.');
    } else if (code == null) {
      _show('That code has a mistake. Check each letter and try again.');
    } else if (!code.isPlayable) {
      _show(
        'That code comes from another version of the game. You both need the '
        'newest one.',
      );
    } else if (progress.resultOf(code.seed) != null) {
      context.go('/duel/$code');
    } else if (day != null && day > today) {
      _show('That test is for ${day.inWords}. Try the code again then.');
    } else if (day == today) {
      context.go('/test?friend=$code');
    } else {
      context.go('/challenge/play/${code.seed}?friend=$code');
    }
  }

  void _show(String problem) => setState(() => _problem = problem);

  void _startNew() {
    final number = ref.read(randomProvider).nextInt(TestSeed.numberCount);
    context.go('/challenge/play/${TestSeed.random(number)}');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final quiet = text.bodyMedium!.copyWith(color: Palette.quietText);
    final today = ref.read(progressProvider.notifier).today;
    final result = ref.watch(
      progressProvider.select((progress) => progress.results[today]),
    );
    return SimplePage(
      title: 'Challenge a friend',
      spacing: 12,
      children: [
        Text('You both answer the same 20 questions.', style: text.bodyLarge),
        Text(
          'Only today’s test counts for your brain and your streak.',
          style: quiet,
        ),
        const SizedBox(height: 8),
        Text('Your friend sent a code', style: text.titleMedium),
        MergeSemantics(
          child: Semantics(
            label: 'Your friend’s code',
            child: TextField(
              controller: _typed,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.go,
              // The button below stays in sight above the keyboard.
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
              style: text.titleLarge,
              decoration: InputDecoration(
                hintText: 'ABCD-EFGH-JKMN',
                hintStyle: text.titleLarge!.copyWith(
                  color: Palette.quietText.withValues(alpha: 0.65),
                ),
                errorText: _problem,
                errorMaxLines: 4,
                errorStyle: text.bodySmall!.copyWith(color: Palette.wrong),
                filled: true,
                fillColor: Palette.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) {
                if (_problem != null) setState(() => _problem = null);
              },
              onSubmitted: (_) => _useCode(),
            ),
          ),
        ),
        BigButton(label: 'Use this code', onPressed: _useCode),
        const SizedBox(height: 16),
        Text('Start a challenge', style: text.titleMedium),
        if (result != null)
          BigButton(
            label: 'Send today’s result',
            detail: '${result.overall.round()}% overall',
            onPressed: () => ref
                .read(sharerProvider)
                .shareText(
                  challengeText(ChallengeCode.of(TestSeed.day(today), result)),
                ),
          ),
        BigButton.quiet(
          label: 'Play a new test',
          detail: 'Then send your friend the code',
          onPressed: _startNew,
        ),
      ],
    );
  }
}

/// Plays the questions of a challenge.
class ChallengePlayScreen extends ConsumerWidget {
  const new({required this.seed, required this.friend, super.key});

  final TestSeed seed;

  /// The code of the friend to compare with, or null for a new challenge.
  final ChallengeCode? friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(challengeGameProvider(seed));
    return GameScreen(
      state: state,
      game: ref.watch(challengeGameProvider(seed).notifier),
      introDetail: '${state.count} questions, each a little harder',
      quitWarning: 'This challenge will start again from the first question.',
      usesUpQuestion: false,
      finished: state.stage == GameStage.finished
          ? ResultScreen(seed: seed, friend: friend, reveal: true)
          : const SizedBox.shrink(),
    );
  }
}
