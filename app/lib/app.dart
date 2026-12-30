import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/language.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_crown/screens/account_screen.dart';
import 'package:brain_crown/screens/area_screen.dart';
import 'package:brain_crown/screens/calendar_screen.dart';
import 'package:brain_crown/screens/challenge_screen.dart';
import 'package:brain_crown/screens/classic/brain_page.dart';
import 'package:brain_crown/screens/classic/classic_screen.dart';
import 'package:brain_crown/screens/classic/exercises_page.dart';
import 'package:brain_crown/screens/daily_test_screen.dart';
import 'package:brain_crown/screens/duel_screen.dart';
import 'package:brain_crown/screens/home_screen.dart';
import 'package:brain_crown/screens/medals_screen.dart';
import 'package:brain_crown/screens/name_screen.dart';
import 'package:brain_crown/screens/practice_screen.dart';
import 'package:brain_crown/screens/practise_screen.dart';
import 'package:brain_crown/screens/privacy_page.dart';
import 'package:brain_crown/screens/report_screen.dart';
import 'package:brain_crown/screens/result_screen.dart';
import 'package:brain_crown/screens/settings_screen.dart';
import 'package:brain_crown/screens/trial_screen.dart';
import 'package:brain_crown/screens/welcome_screen.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/british_words.dart';
import 'package:brain_crown/widgets/busy.dart';
import 'package:brain_crown/widgets/enough_room.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// Another app on the phone can open the game at any address. So each part of an
// address is null here if it makes no sense, and its page then sends the player
// to the page above it.

Area? _areaOf(GoRouterState state) => Area.values
    .where((area) => area.key == state.pathParameters['area'])
    .firstOrNull;

Puzzle? _puzzleOf(GoRouterState state) => Puzzle.values
    .where(
      (puzzle) =>
          puzzle.key == state.pathParameters['puzzle'] &&
          puzzle.area == _areaOf(state),
    )
    .firstOrNull;

Day? _dayOf(GoRouterState state) => Day.tryParse(state.pathParameters['day']!);

TestSeed? _seedOf(GoRouterState state) =>
    TestSeed.tryParse(state.pathParameters['seed']!);

Exercise? _exerciseOf(GoRouterState state) =>
    Exercise.fromKey(state.pathParameters['exercise']!);

ChallengeCode? _friendOf(GoRouterState state) =>
    ChallengeCode.tryParse(state.uri.queryParameters['friend'] ?? '');

/// Whether the page at [address] is a game that is being played, or leads
/// straight into one.
bool isGame(Uri address) => switch (address.pathSegments) {
  ['welcome', 'try'] || ['test' || 'classic', ...] => true,
  ['practise', _, 'practice' || 'trial', ...] => true,
  ['challenge', 'play', ...] => true,
  _ => false,
};

/// A new language gets a new router, so that every screen is built again.
final routerProvider = Provider<GoRouter>((ref) {
  ref.watch(settingsProvider.select((settings) => settings.language));
  final router = GoRouter(
    onException: (context, state, router) => router.go('/'),
    redirect: (context, state) {
      final isWelcomed = ref.read(settingsProvider).isWelcomed;
      final isWelcome = state.uri.path.startsWith('/welcome');
      return isWelcomed || isWelcome ? null : '/welcome';
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
        routes: [
          GoRoute(
            path: 'try',
            builder: (context, state) => const WelcomeTryScreen(),
          ),
          GoRoute(
            path: 'name',
            builder: (context, state) => const NameScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'test',
            builder: (context, state) =>
                DailyTestScreen(friend: _friendOf(state)),
          ),
          GoRoute(
            path: 'result/:day',
            redirect: (context, state) =>
                ref.read(progressProvider).results.containsKey(_dayOf(state))
                ? null
                : '/',
            builder: (context, state) =>
                ResultScreen(seed: TestSeed.day(_dayOf(state)!)),
          ),
          GoRoute(
            path: 'practise',
            builder: (context, state) => const PractiseScreen(),
            routes: [
              GoRoute(
                path: ':area',
                redirect: (context, state) =>
                    _areaOf(state) == null ? '/practise' : null,
                builder: (context, state) => AreaScreen(_areaOf(state)!),
                routes: [
                  GoRoute(
                    path: 'practice/:puzzle',
                    redirect: (context, state) => _puzzleOf(state) == null
                        ? '/practise/${_areaOf(state)!.key}'
                        : null,
                    builder: (context, state) =>
                        PracticeScreen(_puzzleOf(state)!),
                  ),
                  GoRoute(
                    path: 'trial',
                    redirect: (context, state) {
                      final area = _areaOf(state)!;
                      final progress = ref.read(progressProvider);
                      return progress.areas[area]!.openTrial == null
                          ? '/practise/${area.key}'
                          : null;
                    },
                    builder: (context, state) => TrialScreen(_areaOf(state)!),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'calendar',
            builder: (context, state) => const CalendarScreen(),
            routes: [
              GoRoute(
                path: 'report/:day',
                redirect: (context, state) {
                  final day = _dayOf(state);
                  final results = ref.read(progressProvider).results;
                  return day == null || WeeklyReport.of(results, day) == null
                      ? '/calendar'
                      : null;
                },
                builder: (context, state) => ReportScreen(_dayOf(state)!),
              ),
              GoRoute(
                path: 'classic/:day',
                redirect: (context, state) {
                  final day = _dayOf(state);
                  final classic = ref.read(progressProvider).classic;
                  return day != null && classic.isFinished(day)
                      ? null
                      : '/calendar';
                },
                builder: (context, state) {
                  final day = _dayOf(state)!;
                  final classic = ref.read(progressProvider).classic;
                  return BrainPage(
                    brain: ClassicBrain(classic.roundsOn(day)),
                    day: day,
                    onQuit: () => context.go('/calendar'),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: 'medals',
            builder: (context, state) => const MedalsScreen(),
          ),
          GoRoute(
            path: 'challenge',
            builder: (context, state) => const ChallengeScreen(),
            routes: [
              GoRoute(
                path: 'play/:seed',
                redirect: (context, state) =>
                    _seedOf(state) == null ? '/challenge' : null,
                builder: (context, state) => ChallengePlayScreen(
                  seed: _seedOf(state)!,
                  friend: _friendOf(state),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'duel/:code',
            redirect: (context, state) {
              final code = ChallengeCode.tryParse(
                state.pathParameters['code']!,
              );
              final hasPlayed =
                  code != null &&
                  ref.read(progressProvider).resultOf(code.seed) != null;
              return hasPlayed ? null : '/challenge';
            },
            builder: (context, state) => DuelScreen(
              ChallengeCode.tryParse(state.pathParameters['code']!)!,
            ),
          ),
          GoRoute(
            path: 'classic',
            builder: (context, state) => const ClassicScreen(),
            routes: [
              GoRoute(
                path: 'exercises',
                builder: (context, state) => const ExercisesPage(),
                routes: [
                  GoRoute(
                    path: ':exercise',
                    redirect: (context, state) {
                      final exercise = _exerciseOf(state);
                      final classic = ref.read(progressProvider).classic;
                      return exercise != null && classic.isUnlocked(exercise)
                          ? null
                          : '/classic/exercises';
                    },
                    builder: (context, state) =>
                        ClassicScreen(single: _exerciseOf(state)),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'account',
                redirect: (context, state) =>
                    ref.read(accountsProvider) == null ? '/settings' : null,
                builder: (context, state) => const AccountScreen(),
              ),
              GoRoute(
                path: 'privacy',
                builder: (context, state) => const PrivacyPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class BrainCrownApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(
      settingsProvider.select((settings) => settings.language),
    );
    final lessMotion = ref.watch(
      settingsProvider.select((settings) => settings.lessMotion),
    );
    return MaterialApp.router(
      title: gameName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: language.locale,
      supportedLocales: [for (final one in Language.values) one.locale],
      localizationsDelegates: const [
        BritishWords.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
      // The player's own choice works like the phone's setting.
      builder: (context, screen) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations:
              lessMotion || MediaQuery.disableAnimationsOf(context),
        ),
        // Screens fade into this colour, not into black.
        child: ColoredBox(
          color: Palette.background,
          child: EnoughRoom(child: BusyCover(child: screen!)),
        ),
      ),
    );
  }
}
