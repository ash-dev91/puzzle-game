import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Changes the language and opens the same page again in it.
void _speak(BuildContext context, WidgetRef ref, Language language) {
  final settings = ref.read(settingsProvider);
  if (settings.language == language) return;
  final page = GoRouterState.of(context).uri;
  ref.read(feedbackProvider).tap();
  final container = ProviderScope.containerOf(context, listen: false);
  container
      .read(settingsProvider.notifier)
      .change(settings.copyWith(language: language));
  container.read(routerProvider).go('$page');
}

/// The languages side by side, each under its own name.
class LanguageChoice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final chosen = ref.watch(settingsProvider.select((one) => one.language));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(say('Language', 'اللغة'), style: text.bodyLarge),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                // A minimum height has no effect on segments.
                padding: const EdgeInsets.symmetric(vertical: 14),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: Palette.text,
                selectedForegroundColor: Palette.ink,
                selectedBackgroundColor: Palette.logic,
                side: const BorderSide(color: Palette.quietText),
                textStyle: text.labelLarge,
              ),
              segments: [
                for (final language in Language.values)
                  ButtonSegment(value: language, label: Text(language.ownName)),
              ],
              selected: {chosen},
              onSelectionChanged: (choice) =>
                  _speak(context, ref, choice.single),
            ),
          ),
        ],
      ),
    );
  }
}

/// Offers the other language to a new player, in that language.
class LanguageButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final other = Language.values[1 - spokenLanguage.index];
    return TextButton.icon(
      onPressed: () => _speak(context, ref, other),
      icon: const Icon(Icons.language_rounded, color: Palette.quietText),
      label: Text(
        other.ownName,
        style: Theme.of(context).textTheme.bodyLarge!
            .copyWith(color: Palette.quietText),
      ),
    );
  }
}
