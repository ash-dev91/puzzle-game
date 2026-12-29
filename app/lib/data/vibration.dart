import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What the phone can do with its motor.
///
/// Android gets the name and makes the pattern itself, in Vibration.kt.
/// Flutter's own [HapticFeedback] counts as touch vibration there, which many
/// players have turned off for the whole phone.
enum Vibration {
  /// A finger on a key.
  tap(HapticFeedback.selectionClick),

  /// Something heavy that lands.
  thud(HapticFeedback.heavyImpact),

  /// Two quick ones.
  right(HapticFeedback.successNotification),

  /// One long one.
  wrong(HapticFeedback.errorNotification);

  new(this._onIPhone);

  final Future<void> Function() _onIPhone;

  /// Does nothing where there is no motor, such as in tests.
  static const channel = OptionalMethodChannel('brain_crown/vibration');

  Future<void> start() => defaultTargetPlatform == TargetPlatform.android
      ? channel.invokeMethod<void>(name)
      : _onIPhone();
}
