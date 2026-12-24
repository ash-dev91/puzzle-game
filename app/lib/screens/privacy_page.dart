import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/widgets/simple_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The same file is the public privacy page, so both always say the same.
final _privacyProvider = FutureProvider<String>((ref) {
  final language = ref.watch(settingsProvider.select((one) => one.language));
  return rootBundle.loadString(switch (language) {
    Language.english => 'assets/privacy.md',
    Language.arabic => 'assets/privacy_ar.md',
  }, cache: false);
});

class PrivacyPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SimplePage(
    title: say('Privacy policy', 'سياسة الخصوصية'),
    spacing: 12,
    children: [
      if (ref.watch(_privacyProvider).value case final words?)
        // The first part is the title.
        for (final part in words.trim().split('\n\n').skip(1)) ..._draw(part),
      // The fonts and packages in the game ask for this.
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: () =>
              showLicensePage(context: context, applicationName: gameName),
          child: _Paragraph(say('Licences', 'التراخيص')),
        ),
      ),
    ],
  );

  /// Knows only the marks that the file uses: headings, lists and bold words.
  List<Widget> _draw(String part) {
    if (part.startsWith('## ')) return [_Heading(part.substring(3))];
    if (!part.startsWith('- ')) return [_Paragraph(part)];
    return [
      for (final point in part.substring(2).split('\n- '))
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            const ExcludeSemantics(child: _Paragraph('•')),
            Expanded(child: _Paragraph(point)),
          ],
        ),
    ];
  }
}

class _Heading extends StatelessWidget {
  const new(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Semantics(
      header: true,
      child: Text(words, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

class _Paragraph extends StatelessWidget {
  const new(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final (index, piece)
            in words.replaceAll(RegExp(r'\s+'), ' ').split('**').indexed)
          TextSpan(
            text: piece,
            style: index.isOdd
                ? const TextStyle(fontWeight: FontWeight.w700)
                : null,
          ),
      ],
    ),
    style: Theme.of(context).textTheme.bodyLarge,
  );
}
