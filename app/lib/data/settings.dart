import 'package:flutter/foundation.dart';

/// The player's choices.
@immutable
class Settings {
  const new({
    this.sound = true,
    this.vibration = true,
    this.lessMotion = false,
  });

  final bool sound;
  final bool vibration;

  /// Still pictures in place of moving ones. The phone's own setting for less
  /// motion is respected too.
  final bool lessMotion;

  Settings copyWith({bool? sound, bool? vibration, bool? lessMotion}) =>
      Settings(
        sound: sound ?? this.sound,
        vibration: vibration ?? this.vibration,
        lessMotion: lessMotion ?? this.lessMotion,
      );
}
