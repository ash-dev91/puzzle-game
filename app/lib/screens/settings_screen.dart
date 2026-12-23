import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final keeper = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: text.titleLarge),
        backgroundColor: Palette.background,
        scrolledUnderElevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Choice(
                title: 'Sound',
                value: settings.sound,
                onChanged: (on) => keeper.change(settings.copyWith(sound: on)),
              ),
              _Choice(
                title: 'Vibration',
                value: settings.vibration,
                onChanged: (on) =>
                    keeper.change(settings.copyWith(vibration: on)),
              ),
              _Choice(
                title: 'Less motion',
                detail:
                    'The brain glows without moving, and birds fade in and out '
                    'instead of flying.',
                value: settings.lessMotion,
                onChanged: (on) =>
                    keeper.change(settings.copyWith(lessMotion: on)),
              ),
              ListTile(
                title: Text('Licences', style: text.bodyLarge),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    showLicensePage(context: context, applicationName: _name),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _name = 'Brain Crown';
}

class _Choice extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.detail,
  });

  final String title;
  final String? detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detail = this.detail;
    return SwitchListTile(
      title: Text(title, style: text.bodyLarge),
      subtitle: detail == null
          ? null
          : Text(
              detail,
              style: text.bodySmall!.copyWith(color: Palette.quietText),
            ),
      value: value,
      activeThumbColor: Palette.ink,
      activeTrackColor: Palette.logic,
      onChanged: onChanged,
    );
  }
}
