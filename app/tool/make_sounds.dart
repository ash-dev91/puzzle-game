// Makes every sound in the game from plain tones, so there is nothing to
// license. Run from the app folder:
//   dart run tool/make_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 44100;

const _c5 = 523.25;
const _d5 = 587.33;
const _e5 = 659.25;
const _g5 = 783.99;
const _a5 = 880.0;
const _c6 = 1046.50;

typedef _Note = ({double at, double pitch, double length, double volume});

_Note _note(double at, double pitch, double length, [double volume = 0.5]) =>
    (at: at, pitch: pitch, length: length, volume: volume);

void main() {
  final sounds = {
    // The six Memory shapes.
    'note_1': [_note(0, _c5, 0.45)],
    'note_2': [_note(0, _d5, 0.45)],
    'note_3': [_note(0, _e5, 0.45)],
    'note_4': [_note(0, _g5, 0.45)],
    'note_5': [_note(0, _a5, 0.45)],
    'note_6': [_note(0, _c6, 0.45)],
    'tap': [_note(0, _c5 / 2, 0.06, 0.25)],
    'right': [_note(0, _g5, 0.18, 0.4), _note(0.09, _c6, 0.4)],
    'wrong': [_note(0, _e5 / 2, 0.2, 0.4), _note(0.12, _c5 / 2, 0.45, 0.4)],
    'crown': [
      _note(0, _c5, 0.3, 0.35),
      _note(0.1, _e5, 0.3, 0.35),
      _note(0.2, _g5, 0.3, 0.35),
      _note(0.32, _c6, 1.1, 0.45),
      _note(0.32, _e5, 1.1, 0.25),
      _note(0.32, _g5, 1.1, 0.25),
    ],
    // A box that lands.
    'thud': [_note(0, _c5 / 4, 0.16, 0.6), _note(0, _g5 / 8, 0.12, 0.4)],
    // A phone with a small bell.
    'ring': [
      for (var i = 0; i < 8; i++)
        _note(i * 0.045, i.isEven ? _c6 * 1.5 : _c6 * 1.25, 0.1, 0.16),
    ],
  };
  for (final MapEntry(key: name, value: notes) in sounds.entries) {
    File('assets/sounds/$name.wav')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(_wav(_mix(notes)));
  }
}

/// Soft mallet tones: a sine with two quieter overtones that fade first.
Float64List _mix(List<_Note> notes) {
  final end = notes.map((note) => note.at + note.length).reduce(max);
  final samples = Float64List((end * _rate).ceil());
  for (final note in notes) {
    final start = (note.at * _rate).round();
    final count = (note.length * _rate).round();
    for (var i = 0; i < count && start + i < samples.length; i++) {
      final t = i / _rate;
      final attack = min(1, t / 0.004);
      final release = min(1, (note.length - t) / 0.02);
      final turn = 2 * pi * note.pitch * t;
      final tone =
          sin(turn) * exp(-5 * t / note.length) +
          0.28 * sin(2 * turn) * exp(-9 * t / note.length) +
          0.10 * sin(4 * turn) * exp(-16 * t / note.length);
      samples[start + i] += note.volume * attack * release * tone;
    }
  }
  return samples;
}

Uint8List _wav(Float64List samples) {
  final data = ByteData(44 + samples.length * 2);
  void text(int at, String value) {
    for (final (i, unit) in value.codeUnits.indexed) {
      data.setUint8(at + i, unit);
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (final (i, sample) in samples.indexed) {
    final value = (sample.clamp(-1.0, 1.0) * 32767).round();
    data.setInt16(44 + i * 2, value, Endian.little);
  }
  return data.buffer.asUint8List();
}
