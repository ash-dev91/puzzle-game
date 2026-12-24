import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/reminders.dart';
import 'package:brain_crown/data/sharing.dart';
import 'package:brain_crown/data/version.dart';
import 'package:brain_crown/drawing/brain_view.dart';
import 'package:brain_crown/drawing/frame_watch.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/buttons.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  /// Turns the reminder on only if the phone allows notifications.
  Future<void> _turnReminder(
    BuildContext context,
    WidgetRef ref, {
    required bool on,
  }) async {
    final keeper = ref.read(settingsProvider.notifier);
    if (!on) return keeper.turnReminder(null);
    final allowed = await ref.read(remindersProvider)?.askPermission() ?? true;
    if (allowed) {
      return keeper.turnReminder(ref.read(settingsProvider).lastReminder);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Your phone blocks notifications from this game. You can allow them '
          'in the phone’s settings.',
        ),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref, int now) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60),
      helpText: 'Remind me at',
    );
    if (picked == null) return;
    ref
        .read(settingsProvider.notifier)
        .turnReminder(picked.hour * 60 + picked.minute);
  }

  Future<void> _sendAnswers(WidgetRef ref) async {
    final log = await ref.read(databaseProvider).loadLog();
    await ref.read(sharerProvider).shareAnswers(log);
  }

  Future<void> _erase(BuildContext context, WidgetRef ref) async {
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) => const _EraseDialog(),
    );
    if (!(isSure ?? false)) return;
    await ref.read(progressProvider.notifier).eraseAll();
    if (context.mounted) context.go('/welcome');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final keeper = ref.read(settingsProvider.notifier);
    final reminder = settings.reminder;
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: text.titleLarge),
        backgroundColor: Palette.deepBoard,
        shape: const Border(bottom: BorderSide(color: Palette.metal, width: 4)),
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
              _Choice(
                title: 'Daily reminder',
                detail:
                    'Only on days when you haven’t finished the test or '
                    'Classic.',
                value: reminder != null,
                onChanged: (on) => _turnReminder(context, ref, on: on),
              ),
              if (reminder != null)
                ListTile(
                  title: Text('Reminder time', style: text.bodyLarge),
                  trailing: Text(
                    clockTime(context, reminder),
                    style: text.titleMedium,
                  ),
                  onTap: () => _pickTime(context, ref, reminder),
                ),
              const Divider(color: Palette.card, height: 32),
              if (ref.watch(testBuildProvider)) ...[
                ListTile(
                  title: Text('Send my results', style: text.bodyLarge),
                  subtitle: Text(
                    'For test players. The file holds your answers and times, '
                    'and nothing about you.',
                    style: text.bodySmall!.copyWith(color: Palette.quietText),
                  ),
                  trailing: const Icon(Icons.ios_share_rounded),
                  onTap: () => _sendAnswers(ref),
                ),
                const _MotionSpeed(),
              ],
              ListTile(
                title: Text('Privacy policy', style: text.bodyLarge),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/settings/privacy'),
              ),
              ListTile(
                title: Text('Licences', style: text.bodyLarge),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: gameName,
                ),
              ),
              ListTile(
                title: Text(
                  'Erase my data',
                  style: text.bodyLarge!.copyWith(color: Palette.wrong),
                ),
                subtitle: Text(
                  'Everything is saved only on this phone.',
                  style: text.bodySmall!.copyWith(color: Palette.quietText),
                ),
                onTap: () => _erase(context, ref),
              ),
              if (ref.watch(versionProvider).value case final version?)
                ListTile(
                  title: Text('Version', style: text.bodyLarge),
                  subtitle: Text(
                    version,
                    style: text.bodySmall!.copyWith(color: Palette.quietText),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many pictures a second this phone really shows, for test players.
class _MotionSpeed extends ConsumerWidget {
  const new();

  String _describe(BuildContext context, WidgetRef ref) {
    if (!ref.watch(brainMayMoveProvider)) {
      return 'The brain stands still, because this phone drew it too slowly.';
    }
    final watch = ref.watch(frameWatchProvider);
    final speed = watch.speed;
    final screen = View.of(context).display.refreshRate;
    if (speed == null || screen <= 0) return 'Not measured yet.';
    // One missed turn of the screen makes a picture late.
    final late = watch.lateShare(
      Duration(microseconds: (1.5e6 / screen).round()),
    );
    return '${speed.round()} pictures a second on a ${screen.round()} Hz '
        'screen, ${(100 * late).round()}% late.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return ListTile(
      title: Text('Motion on this phone', style: text.bodyLarge),
      subtitle: Text(
        _describe(context, ref),
        style: text.bodySmall!.copyWith(color: Palette.quietText),
      ),
    );
  }
}

class _EraseDialog extends StatelessWidget {
  const new();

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
            OneLine('Erase everything?', style: text.titleLarge),
            const SizedBox(height: 10),
            Text(
              'Your brain, streak, medals, badges and settings will be gone. '
              'This can’t be undone.',
              style: text.bodyMedium!.copyWith(color: Palette.quietText),
            ),
            const SizedBox(height: 20),
            BigButton(
              label: 'Keep my data',
              onPressed: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: 10),
            BigButton.quiet(
              label: 'Erase',
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
  }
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
      onChanged: onChanged,
    );
  }
}
