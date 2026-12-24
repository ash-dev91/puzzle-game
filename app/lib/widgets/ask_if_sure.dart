import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before something that can't be undone. [no] is the main button.
Future<bool> askIfSure(
  BuildContext context, {
  required String title,
  required String warning,
  required String no,
  required String yes,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) =>
          _SureDialog(title: title, warning: warning, no: no, yes: yes),
    ) ??
    false;

class _SureDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.warning,
    required this.no,
    required this.yes,
  });

  final String title;
  final String warning;
  final String no;
  final String yes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: Palette.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OneLine(title, style: text.titleLarge),
            const SizedBox(height: 10),
            Text(
              warning,
              style: text.bodyMedium!.copyWith(color: Palette.quietText),
            ),
            const SizedBox(height: 20),
            BigButton(
              label: no,
              onPressed: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: 10),
            BigButton.quiet(
              label: yes,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
  }
}
