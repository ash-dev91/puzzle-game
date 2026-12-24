import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Where the player types what the professor calls them.
class NameField extends StatelessWidget {
  const new({
    required this.controller,
    required this.onDone,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onDone;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        label: say('Your name', 'اسمك'),
        child: TextField(
          controller: controller,
          autofocus: autofocus,
          textAlign: TextAlign.center,
          autofillHints: const [AutofillHints.givenName],
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(ProgressKeeper.longestName),
          ],
          // The button below stays in sight above the keyboard.
          scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
          style: text.titleLarge,
          decoration: InputDecoration(
            hintText: say('Your name', 'اسمك'),
            hintStyle: text.titleLarge!.copyWith(
              color: Palette.quietText.withValues(alpha: 0.65),
            ),
            filled: true,
            fillColor: Palette.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (_) => onDone(),
        ),
      ),
    );
  }
}

/// Lets the player change their name. An empty one takes it away.
Future<void> askForName(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _NameDialog(),
);

class _NameDialog extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends ConsumerState<_NameDialog> {
  late final _name = TextEditingController(
    text: ref.read(progressProvider).name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(progressProvider.notifier).rename(_name.text);
    Navigator.pop(context);
  }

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
            OneLine(
              say('What should I call you?', 'بماذا أناديك؟'),
              style: text.titleLarge,
            ),
            const SizedBox(height: 16),
            NameField(controller: _name, onDone: _save, autofocus: true),
            const SizedBox(height: 20),
            BigButton(label: say('Save', 'حفظ'), onPressed: _save),
            const SizedBox(height: 10),
            BigButton.quiet(
              label: say('Cancel', 'إلغاء'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
