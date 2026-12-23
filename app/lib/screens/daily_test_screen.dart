import 'package:brain_crown/flow/daily_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/screens/result_screen.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DailyTestScreen extends ConsumerWidget {
  const new({this.friend, super.key});

  /// The code of a friend who played today's test, or null.
  final ChallengeCode? friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dailyGameProvider);
    final game = ref.watch(dailyGameProvider.notifier);
    return GameScreen(
      state: state,
      game: game,
      introDetail: '${state.count} questions, each a little harder',
      quitWarning:
          'You can continue until midnight. The question on screen is swapped '
          'for a new one, but only the first time you leave.',
      finished: state.stage == GameStage.finished
          ? ResultScreen(seed: game.seed, friend: friend, reveal: true)
          : const SizedBox.shrink(),
    );
  }
}
