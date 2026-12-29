import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/sync.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/data/reminders.dart';
import 'package:brain_crown/data/sharing.dart';
import 'package:brain_crown/data/version.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/screens/account_screen.dart';
import 'package:brain_crown/screens/dates.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/ask_if_sure.dart';
import 'package:brain_crown/widgets/busy.dart';
import 'package:brain_crown/widgets/language_choice.dart';
import 'package:brain_crown/widgets/name_field.dart';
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
      SnackBar(
        content: Text(
          say(
            'Your phone blocks notifications from this game. You can allow '
                'them in the phone’s settings.',
            'يحظر هاتفك إشعارات هذه اللعبة. '
                'يمكنك السماح بها من إعدادات الهاتف.',
          ),
        ),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref, int now) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60),
      helpText: say('Remind me at', 'ذكّرني في'),
    );
    if (picked == null) return;
    ref
        .read(settingsProvider.notifier)
        .turnReminder(picked.hour * 60 + picked.minute);
  }

  Future<void> _sendAnswers(WidgetRef ref) async {
    final sharer = ref.read(sharerProvider);
    final log = await ref
        .read(busyProvider.notifier)
        .during(
          say('Collecting your results…', 'نجمع نتائجك…'),
          ref.read(databaseProvider).loadLog,
        );
    await sharer.shareAnswers(log);
  }

  Future<void> _erase(BuildContext context, WidgetRef ref) async {
    final hasAccount = ref.read(syncProvider).account != null;
    final isSure = await askIfSure(
      context,
      title: say('Erase everything?', 'مسح كل شيء؟'),
      warning: hasAccount
          ? say(
              'Your brain, streak, medals, badges and settings will be '
                  'gone, here and in your account. This can’t be undone.',
              'سيزول عقلك وأيامك المتتالية وميدالياتك وشاراتك وإعداداتك، '
                  'هنا وفي حسابك. لا يمكن التراجع عن ذلك.',
            )
          : say(
              'Your brain, streak, medals, badges and settings will be '
                  'gone. This can’t be undone.',
              'سيزول عقلك وأيامك المتتالية وميدالياتك وشاراتك وإعداداتك. '
                  'لا يمكن التراجع عن ذلك.',
            ),
      no: say('Keep my data', 'أبقِ بياناتي'),
      yes: say('Erase', 'امسح'),
    );
    if (!isSure) return;
    try {
      await ref
          .read(busyProvider.notifier)
          .during(
            say('Erasing…', 'نمسح بياناتك…'),
            ref.read(syncProvider.notifier).eraseAll,
          );
      if (context.mounted) context.go('/welcome');
    } on AccountProblem catch (problem) {
      if (context.mounted) tellProblem(context, problem);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final keeper = ref.read(settingsProvider.notifier);
    final reminder = settings.reminder;
    final name = ref.watch(progressProvider.select((one) => one.name));
    final account = ref.watch(syncProvider.select((one) => one.account));
    return Scaffold(
      appBar: AppBar(
        title: Text(say('Settings', 'الإعدادات'), style: text.titleLarge),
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
              ListTile(
                title: Text(say('Your name', 'اسمك'), style: text.bodyLarge),
                subtitle: Text(
                  name ??
                      say(
                        'What the professor calls you.',
                        'ما يناديك به الأستاذ.',
                      ),
                  style: text.bodySmall!.copyWith(color: Palette.quietText),
                ),
                trailing: const Icon(Icons.edit_rounded),
                onTap: () => askForName(context),
              ),
              const LanguageChoice(),
              _Choice(
                title: say('Sound', 'الصوت'),
                value: settings.sound,
                onChanged: (on) => keeper.change(settings.copyWith(sound: on)),
              ),
              _Choice(
                title: say('Vibration', 'الاهتزاز'),
                value: settings.vibration,
                onChanged: (on) {
                  keeper.change(settings.copyWith(vibration: on));
                  // Lets the player feel it at once. Off, it stays silent.
                  if (on) ref.read(feedbackProvider).tap();
                },
              ),
              _Choice(
                title: say('Less motion', 'حركة أقل'),
                detail: say(
                  'The brain glows without moving, and birds fade in and out '
                      'instead of flying.',
                  'يتوهّج العقل دون حركة، '
                      'وتظهر الطيور وتختفي بدلًا من الطيران.',
                ),
                value: settings.lessMotion,
                onChanged: (on) =>
                    keeper.change(settings.copyWith(lessMotion: on)),
              ),
              _Choice(
                title: say('Daily reminder', 'التذكير اليومي'),
                detail: say(
                  'Only on days when you haven’t finished the test or '
                      'Classic.',
                  'فقط في الأيام التي لم تكمل فيها الاختبار أو الكلاسيكي.',
                ),
                value: reminder != null,
                onChanged: (on) => _turnReminder(context, ref, on: on),
              ),
              if (reminder != null)
                ListTile(
                  title: Text(
                    say('Reminder time', 'وقت التذكير'),
                    style: text.bodyLarge,
                  ),
                  trailing: Text(
                    clockTime(context, reminder),
                    style: text.titleMedium,
                  ),
                  onTap: () => _pickTime(context, ref, reminder),
                ),
              const Divider(color: Palette.card, height: 32),
              if (ref.watch(accountsProvider) != null)
                ListTile(
                  title: Text(say('Account', 'الحساب'), style: text.bodyLarge),
                  subtitle: Text(
                    account?.email ??
                        say(
                          'Sign in to keep your progress safe.',
                          'سجّل الدخول ليبقى تقدّمك محفوظًا.',
                        ),
                    style: text.bodySmall!.copyWith(color: Palette.quietText),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/settings/account'),
                ),
              if (ref.watch(testBuildProvider)) ...[
                ListTile(
                  title: Text(
                    say('Send my results', 'أرسل نتائجي'),
                    style: text.bodyLarge,
                  ),
                  subtitle: Text(
                    say(
                      'For test players. The file holds your answers and '
                          'times, and nothing about you.',
                      'للاعبين المختبِرين. '
                          'يحمل الملف إجاباتك وأوقاتها، ولا شيء عنك.',
                    ),
                    style: text.bodySmall!.copyWith(color: Palette.quietText),
                  ),
                  trailing: const Icon(Icons.ios_share_rounded),
                  onTap: () => _sendAnswers(ref),
                ),
              ],
              ListTile(
                title: Text(
                  say('Privacy policy', 'سياسة الخصوصية'),
                  style: text.bodyLarge,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/settings/privacy'),
              ),
              ListTile(
                title: Text(
                  say('Erase my data', 'مسح بياناتي'),
                  style: text.bodyLarge!.copyWith(color: Palette.wrong),
                ),
                subtitle: Text(
                  account == null
                      ? say(
                          'Everything is saved only on this phone.',
                          'كل شيء محفوظ على هذا الهاتف فقط.',
                        )
                      : say(
                          'On this phone and in your account.',
                          'على هذا الهاتف وفي حسابك.',
                        ),
                  style: text.bodySmall!.copyWith(color: Palette.quietText),
                ),
                onTap: () => _erase(context, ref),
              ),
              if (ref.watch(versionProvider).value case final version?)
                ListTile(
                  title: Text(say('Version', 'الإصدار'), style: text.bodyLarge),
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
