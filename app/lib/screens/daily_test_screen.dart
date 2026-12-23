import 'package:brain_crown/flow/daily_game.dart';
import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/screens/game_screen.dart';
import 'package:brain_crown/screens/result_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DailyTestScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dailyGameProvider);
    final game = ref.watch(dailyGameProvider.notifier);
    return GameScreen(
      state: state,
      game: game,
      introDetail: '${state.count} questions, each a little harder',
      quitWarning:
          'You can continue until midnight. Leaving now uses up the question '
          'on screen.',
      finished: state.stage == GameStage.finished
          ? ResultScreen(day: game.day, reveal: true)
          : const SizedBox.shrink(),
    );
  }
}
