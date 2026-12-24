import 'dart:async';

import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:logging/logging.dart';

/// The short tones of the game, named after their files.
enum Sound {
  note1('note_1'),
  note2('note_2'),
  note3('note_3'),
  note4('note_4'),
  note5('note_5'),
  note6('note_6'),
  tap('tap'),
  right('right'),
  wrong('wrong'),
  crown('crown'),
  thud('thud'),
  ring('ring');

  new(this.file);

  final String file;

  /// The note that belongs to a Memory shape.
  static Sound ofShape(Shape shape) => values[shape.index];
}

/// Plays sounds. The game works the same without them.
class SoundPlayer {
  new(this._engine);

  final SoLoud _engine;
  final Map<Sound, AudioSource> _loaded = {};
  static final _log = Logger('SoundPlayer');

  /// Loads every sound. A phone that can't play sound stays silent.
  Future<void> load() async {
    try {
      await _engine.init();
      for (final sound in Sound.values) {
        final path = 'assets/sounds/${sound.file}.wav';
        final bytes = await rootBundle.load(path);
        _loaded[sound] = await _engine.loadMem(
          path,
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        );
      }
    } on Exception catch (error, stack) {
      _log.warning('No sound on this device', error, stack);
    }
  }

  void play(Sound sound) {
    final source = _loaded[sound];
    if (source != null && _engine.isInitialized) _engine.play(source);
  }
}
