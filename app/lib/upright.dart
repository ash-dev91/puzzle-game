import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Holds the game upright on phones. On a tablet and on an unfolded phone, it
/// turns with the screen.
///
/// This can't be in the Android manifest, where it would also hold the large
/// screens. Google Play warns about games that do so.
void keepPhonesUpright() {
  final upright = _Upright();
  WidgetsBinding.instance.addObserver(upright);
  upright.didChangeMetrics();
}

class _Upright with WidgetsBindingObserver {
  /// From here on, Android calls a screen large.
  static const double _large = 600;

  bool? _isPhone;

  /// Also when a phone folds or unfolds.
  @override
  void didChangeMetrics() {
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    // The size can come a little after the start.
    if (view == null || view.physicalSize.isEmpty) return;
    final width = view.physicalSize.shortestSide / view.devicePixelRatio;
    final isPhone = width < _large;
    if (isPhone == _isPhone) return;
    _isPhone = isPhone;
    unawaited(
      SystemChrome.setPreferredOrientations([
        if (isPhone) DeviceOrientation.portraitUp,
      ]),
    );
  }
}
