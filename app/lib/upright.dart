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
  ///
  /// This measures the screen and not the game's window. When a phone unfolds,
  /// Android can put a game that wants to be upright in a narrow window, and by
  /// that window it would look like a phone for ever.
  @override
  void didChangeMetrics() {
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    // The size can come a little after the start.
    if (dispatcher.displays.isEmpty) return;
    final screen = dispatcher.implicitView?.display;
    if (screen == null || screen.size.isEmpty) return;
    final width = screen.size.shortestSide / screen.devicePixelRatio;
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
