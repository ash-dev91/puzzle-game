import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/blend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _size = Size(120, 80);
const _colours = [
  Color(0xFF5478BE),
  Color(0xFFF7C6A0),
  Color(0x8022396E),
  Color(0x0022396E),
];

void main() {
  tearDown(Blend.unload);

  test('every drawing uses our blends', () {
    final others = RegExp(r'(ui\.Gradient|(Linear|Radial|Sweep)Gradient)\b');
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.endsWith('drawing/blend.dart'));
    expect([
      for (final file in files)
        if (others.hasMatch(file.readAsStringSync())) file.path,
    ], isEmpty);
  });

  for (final (name, shader) in [
    (
      'two colours on a line',
      () => Blend.linear(
        const Offset(20, 10),
        const Offset(90, 60),
        _colours.sublist(0, 2),
      ),
    ),
    (
      'three colours on a line',
      () => Blend.linear(
        const Offset(20, 10),
        const Offset(90, 60),
        _colours.sublist(0, 3),
        const [0, 0.55, 1],
      ),
    ),
    (
      'two colours around a point that start late',
      () => Blend.radial(
        const Offset(50, 40),
        36,
        _colours.sublist(1, 3),
        const [0.35, 1],
      ),
    ),
    (
      'four colours around a point',
      () => Blend.radial(const Offset(50, 40), 36, _colours, const [
        0,
        0.45,
        0.78,
        1,
      ]),
    ),
    (
      'a decoration from top to bottom',
      () => LinearBlend(
        colors: _colours.sublist(0, 2),
        stops: const [0, 0.6],
      ).createShader(Offset.zero & _size),
    ),
    (
      'a round decoration',
      () => RadialBlend(
        center: const Alignment(-0.2, -0.6),
        radius: 1.1,
        colors: _colours.sublist(0, 2),
      ).createShader(Offset.zero & _size),
    ),
  ]) {
    testWidgets('our program draws $name as Flutter does', (tester) async {
      await tester.runAsync(() async {
        Blend.unload();
        final before = await _draw(shader());
        await Blend.load();
        final after = await _draw(shader());
        expect(before.any((value) => value != 0), isTrue);
        var most = 0;
        for (var i = 0; i < before.length; i++) {
          most = max(most, (before[i] - after[i]).abs());
        }
        expect(most, lessThanOrEqualTo(3));
      });
    });
  }
}

Future<Uint8List> _draw(ui.Shader shader) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..translate(5, 3)
    ..scale(0.9)
    ..drawRect(Offset.zero & _size, Paint()..shader = shader);
  final image = await recorder.endRecording().toImage(120, 80);
  final pixels = await image.toByteData();
  image.dispose();
  return Uint8List.sublistView(pixels!);
}
