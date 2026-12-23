import 'package:brain_crown/data/providers.dart';
import 'package:brain_crown/screens/daily_test_screen.dart';
import 'package:brain_crown/screens/home_screen.dart';
import 'package:brain_crown/screens/practice_screen.dart';
import 'package:brain_crown/screens/result_screen.dart';
import 'package:brain_crown/screens/settings_screen.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'test',
            builder: (context, state) => const DailyTestScreen(),
          ),
          GoRoute(
            path: 'result/:day',
            redirect: (context, state) {
              final day = Day.parse(state.pathParameters['day']!);
              final isKnown = ref
                  .read(progressProvider)
                  .results
                  .containsKey(day);
              return isKnown ? null : '/';
            },
            builder: (context, state) =>
                ResultScreen(day: Day.parse(state.pathParameters['day']!)),
          ),
          GoRoute(
            path: 'practice/:area',
            builder: (context, state) =>
                PracticeScreen(Area.fromKey(state.pathParameters['area']!)),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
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
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Brain Crown',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    routerConfig: ref.watch(routerProvider),
  );
}
