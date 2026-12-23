import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:brain_crown/app.dart';
import 'package:brain_crown/data/database.dart';
import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/main.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the game or only its board without a break, to find what a virtual
/// phone can't take. With "old_" before the name, Flutter draws the blends:
///
///     adb shell setprop debug.scene old_board
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final answer = await Process.run('getprop', ['debug.scene']);
  final scene = '${answer.stdout}'.trim();
  if (!scene.startsWith('old_')) await Blend.load();
  if (scene.contains('board')) {
    runApp(
      MaterialApp(
        theme: buildTheme(),
        home: const Ground(child: _Dot()),
      ),
    );
    return;
  }
  final container = await openGame(
    AppDatabase(),
    brainShader: await ui.FragmentProgram.fromAsset(
      'shaders/living_brain.frag',
    ),
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BrainCrownApp(),
    ),
  );
}

/// A dot that never rests.
class _Dot extends StatefulWidget {
  const new();

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void initState() {
    super.initState();
    _turn.repeat();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _turn,
    builder: (context, _) => Align(
      alignment: Alignment(
        0.8 * cos(2 * pi * _turn.value),
        0.8 * sin(2 * pi * _turn.value),
      ),
      child: const SizedBox.square(
        dimension: 24,
        child: DecoratedBox(decoration: BoxDecoration(color: Palette.logic)),
      ),
    ),
  );
}
