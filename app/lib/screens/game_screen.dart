import 'dart:async';

import 'package:brain_crown/flow/game.dart';
import 'package:brain_crown/screens/puzzle/puzzle_intro.dart';
import 'package:brain_crown/screens/puzzle/question_view.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/page_body.dart';
import 'package:brain_crown/widgets/transitions.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the right screen for each stage of any kind of game.
class GameScreen extends StatefulWidget {
  const new({
    required this.state,
    required this.game,
    required this.introDetail,
    required this.finished,
    required this.quitWarning,
    this.usesUpQuestion = true,
    this.exit = '/',
    super.key,
  });

  final GameState state;
  final Game game;

  /// Shown under the rule, such as `5 questions`.
  final String introDetail;

  /// The screen for [GameStage.finished].
  final Widget finished;

  /// What the player loses by stopping now.
  final String quitWarning;

  /// Whether stopping uses up the question on screen.
  final bool usesUpQuestion;

  /// The route to go to when the player stops.
  final String exit;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  /// The first question after another kind of screen.
  late int _firstAttempt = widget.state.attempt;

  @override
  void didUpdateWidget(GameScreen old) {
    super.didUpdateWidget(old);
    if (old.state.stage != GameStage.playing) {
      _firstAttempt = widget.state.attempt;
    }
  }

  void _leave() => context.go(widget.exit);

  Future<void> _askToQuit() async {
    if (widget.state.stage != GameStage.playing) return _leave();
    final wantsToStop = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Palette.background,
      isScrollControlled: true,
      builder: (context) => _QuitSheet(widget.quitWarning),
    );
    if (!mounted || !(wantsToStop ?? false)) return;
    if (widget.usesUpQuestion) widget.game.interrupt();
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final game = widget.game;
    return PopScope(
      canPop: state.stage == GameStage.finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askToQuit());
      },
      child: PartSwitcher(
        // Questions follow each other inside one part. The header stays.
        child: KeyedSubtree(
          key: ValueKey((
            state.stage,
            state.stage == GameStage.intro ? state.question.puzzle : null,
          )),
          child: switch (state.stage) {
            GameStage.intro => PuzzleIntro(
              puzzle: state.question.puzzle,
              detail: widget.introDetail,
              onGo: game.begin,
              onQuit: _leave,
            ),
            GameStage.waiting => _WaitingView(
              state: state,
              stopLabel: widget.exit == '/' ? 'Back to home' : 'Stop here',
              onContinue: game.begin,
              onQuit: _leave,
            ),
            GameStage.playing => QuestionView(
              key: ValueKey(state.attempt),
              state: state,
              isFirst: state.attempt == _firstAttempt,
              onAnswer: game.answer,
              onDone: game.next,
              onInterrupted: game.interrupt,
              onQuit: () => unawaited(_askToQuit()),
            ),
            GameStage.finished => widget.finished,
          },
        ),
      ),
    );
  }
}

class _QuitSheet extends StatelessWidget {
  const new(this.warning);

  final String warning;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Stop for now?', style: text.headlineMedium),
            const SizedBox(height: 10),
            Text(
              warning,
              style: text.bodyLarge!.copyWith(color: Palette.quietText),
            ),
            const SizedBox(height: 24),
            BigButton(
              label: 'Keep playing',
              onPressed: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: 10),
            BigButton.quiet(
              label: 'Stop',
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
  }
}

/// Waits until the player is ready, after they left the app.
class _WaitingView extends StatelessWidget {
  const new({
    required this.state,
    required this.stopLabel,
    required this.onContinue,
    required this.onQuit,
  });

  final GameState state;
  final String stopLabel;
  final VoidCallback onContinue;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PageBody(
      children: [
        const PageGap(),
        Text(
          'Welcome back',
          style: text.headlineLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Text(
          switch (state.interruption) {
            Interruption.replaced =>
              'You left during a question, so we swapped it for a new one. '
                  'That works once in each round.',
            Interruption.missed =>
              'You left during a question. The one swap was already used, so '
                  'it counted as wrong.',
            Interruption.resumed => 'Your test is just as you left it.',
          },
          textAlign: TextAlign.center,
          style: text.bodyLarge!.copyWith(color: Palette.quietText),
        ),
        const SizedBox(height: 14),
        Text(
          'Next: ${state.area.title}, '
          'question ${state.number} of ${state.count}',
          textAlign: TextAlign.center,
          style: text.titleMedium!.copyWith(color: state.area.colour),
        ),
        const PageGap(),
        BigButton(
          label: 'Continue',
          colour: state.area.colour,
          onPressed: onContinue,
        ),
        const SizedBox(height: 10),
        BigButton.quiet(label: stopLabel, onPressed: onQuit),
      ],
    );
  }
}
