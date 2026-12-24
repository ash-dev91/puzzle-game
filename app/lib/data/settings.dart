import 'package:brain_crown/language.dart';
import 'package:flutter/foundation.dart';

/// The player's choices.
@immutable
class Settings {
  const new({
    this.sound = true,
    this.vibration = true,
    this.lessMotion = false,
    this.reminder,
    this.lastReminder = suggestedReminder,
    this.isWelcomed = false,
    this.language = Language.english,
  });

  /// The hour that the settings screen suggests for a reminder.
  static const int suggestedReminder = 19 * 60;

  final bool sound;
  final bool vibration;

  /// Still pictures in place of moving ones. The phone's own setting for less
  /// motion is respected too.
  final bool lessMotion;

  /// When to remind the player each day, in minutes after midnight. Null
  /// means never.
  final int? reminder;

  /// The time to offer when the player turns the reminder on again.
  final int lastReminder;

  /// Whether the player has seen the welcome pages.
  final bool isWelcomed;

  /// The language of every text in the game.
  final Language language;

  Settings copyWith({
    bool? sound,
    bool? vibration,
    bool? lessMotion,
    int? Function()? reminder,
    int? lastReminder,
    bool? isWelcomed,
    Language? language,
  }) => Settings(
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    lessMotion: lessMotion ?? this.lessMotion,
    reminder: reminder == null ? this.reminder : reminder(),
    lastReminder: lastReminder ?? this.lastReminder,
    isWelcomed: isWelcomed ?? this.isWelcomed,
    language: language ?? this.language,
  );
}
