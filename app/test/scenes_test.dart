import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brain_crown/drawing/scene_painter.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_test/flutter_test.dart';

const _side = 180;

/// The colours of a picture of [columns] by [rows] pieces, as RGBA bytes.
Future<(ui.Image, ByteData)> _draw(Scene scene, int columns, int rows) async {
  final size = ui.Size(
    _side * columns / max(columns, rows),
    _side * rows / max(columns, rows),
  );
  final recorder = ui.PictureRecorder();
  ScenePainter(scene).paint(ui.Canvas(recorder), size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  return (image, (await image.toByteData())!);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no two pieces of a picture look the same', () async {
    final alike = <String>[];
    for (final scene in Scene.values) {
      for (final (columns, rows) in const [(2, 2), (2, 3), (3, 3)]) {
        final (image, bytes) = await _draw(scene, columns, rows);
        final width = image.width ~/ columns;
        final height = image.height ~/ rows;

        /// The part of a piece's area where two pieces clearly differ.
        double difference(int a, int b) {
          var count = 0;
          for (var y = 0; y < height; y++) {
            for (var x = 0; x < width; x++) {
              int channel(int piece, int channel) => bytes.getUint8(
                4 *
                        ((piece ~/ columns * height + y) * image.width +
                            piece % columns * width +
                            x) +
                    channel,
              );
              final gap = [
                for (var i = 0; i < 3; i++)
                  (channel(a, i) - channel(b, i)).abs(),
              ].reduce(max);
              if (gap > 40) count++;
            }
          }
          return count / (width * height);
        }

        for (var a = 0; a < columns * rows; a++) {
          for (var b = a + 1; b < columns * rows; b++) {
            if (difference(a, b) > 0.06) continue;
            alike.add('$scene, $columns by $rows, pieces $a and $b');
          }
        }
      }
    }
    expect(alike, isEmpty);
  });

  test('all pictures', () async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    for (final scene in Scene.values) {
      canvas
        ..save()
        ..translate(scene.index % 3 * 310, scene.index ~/ 3 * 310);
      ScenePainter(scene).paint(canvas, const ui.Size.square(300));
      canvas.restore();
    }
    final image = await recorder.endRecording().toImage(920, 610);
    await expectLater(image, matchesGoldenFile('pictures/scenes.png'));
  });
}
