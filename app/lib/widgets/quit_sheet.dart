import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';

/// Asks whether the player wants to stop the game. The [warning] says what
/// they lose.
Future<bool> askToStop(BuildContext context, String warning) async =>
    await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Palette.background,
      isScrollControlled: true,
      barrierLabel: 'Keep playing',
      builder: (context) => _QuitSheet(warning),
    ) ??
    false;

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
