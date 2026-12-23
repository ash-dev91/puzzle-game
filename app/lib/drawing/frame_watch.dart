import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How smoothly this phone draws the moving brain.
final frameWatchProvider = Provider<FrameWatch>((ref) => FrameWatch());

/// Measures the time between the pictures that reach the screen. How long a
/// picture takes to draw says less, because that includes waiting for the
/// screen.
class FrameWatch {
  /// A longer pause is the app standing still, not a slow phone.
  static const _pause = Duration(milliseconds: 250);

  /// The newest frames count, about five seconds at 120 a second.
  static const _kept = 600;

  final List<int> _gaps = [];
  int? _last;

  /// The number of frames measured.
  int get count => _gaps.length;

  /// Forgets everything, before a new measurement.
  void restart() {
    _gaps.clear();
    _last = null;
  }

  /// Leaves out the time until the next frame.
  void pause() => _last = null;

  void add(List<FrameTiming> frames) {
    for (final frame in frames) {
      addFrameAt(frame.timestampInMicroseconds(FramePhase.vsyncStart));
    }
  }

  /// Adds a frame that began at [microseconds].
  void addFrameAt(int microseconds) {
    final last = _last;
    _last = microseconds;
    if (last == null) return;
    final gap = microseconds - last;
    if (gap <= 0 || gap > _pause.inMicroseconds) return;
    if (_gaps.length == _kept) _gaps.removeAt(0);
    _gaps.add(gap);
  }

  /// Frames a second, or null without a measurement.
  double? get speed => _gaps.isEmpty
      ? null
      : 1e6 * _gaps.length / _gaps.reduce((sum, gap) => sum + gap);

  /// The part of the frames that came later than [limit] after the one
  /// before.
  double lateShare(Duration limit) => _gaps.isEmpty
      ? 0
      : _gaps.where((gap) => gap > limit.inMicroseconds).length / _gaps.length;
}
