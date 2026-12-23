import 'package:brain_crown/drawing/frame_watch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Adds [count] frames that are [gap] microseconds apart.
  int film(FrameWatch watch, int from, int count, int gap) {
    for (var i = 0; i < count; i++) {
      watch.addFrameAt(from + i * gap);
    }
    return from + count * gap;
  }

  test('a screen of 120 Hz counts as 120 frames a second', () {
    final watch = FrameWatch();
    film(watch, 1000, 121, 8333);
    expect(watch.count, 120);
    expect(watch.speed, closeTo(120, 0.1));
    expect(watch.lateShare(const Duration(microseconds: 12500)), 0);
  });

  test('missed turns of the screen count as late', () {
    final watch = FrameWatch();
    final end = film(watch, 0, 60, 8333);
    film(watch, end, 21, 25000);
    expect(
      watch.lateShare(const Duration(microseconds: 12500)),
      closeTo(20 / 80, 0.01),
    );
  });

  test('a pause of the app is not a slow frame', () {
    final watch = FrameWatch();
    final end = film(watch, 0, 10, 16667);
    film(watch, end + 5000000, 10, 16667);
    expect(watch.speed, closeTo(60, 0.1));
    watch.pause();
    film(watch, end + 10000000, 1, 16667);
    expect(watch.count, 18);
  });

  test('only the newest frames count', () {
    final watch = FrameWatch();
    final end = film(watch, 0, 600, 33333);
    film(watch, end, 601, 8333);
    expect(watch.count, 600);
    expect(watch.speed, closeTo(120, 0.2));
  });

  test('nothing is known before the first frames', () {
    final watch = FrameWatch();
    expect(watch.speed, isNull);
    expect(watch.lateShare(const Duration(milliseconds: 1)), 0);
  });
}
