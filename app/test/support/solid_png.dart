import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A PNG file without see-through parts, which the stores ask for. Flutter
/// itself only writes PNG files that can have them.
///
/// [pixels] holds red, green, blue and alpha for every dot.
Uint8List solidPng(int width, int height, Uint8List pixels) {
  final rows = Uint8List(height * (1 + width * 3));
  var to = 0;
  for (var y = 0; y < height; y++) {
    // Every row starts with its filter: 0 for none.
    rows[to++] = 0;
    for (var from = y * width * 4; from < (y + 1) * width * 4; from += 4) {
      rows[to++] = pixels[from];
      rows[to++] = pixels[from + 1];
      rows[to++] = pixels[from + 2];
    }
  }
  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  return (BytesBuilder()
        ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
        ..add(_chunk('IHDR', Uint8List.sublistView(header)))
        ..add(_chunk('IDAT', ZLibCodec(level: 9).encode(rows)))
        ..add(_chunk('IEND', const [])))
      .toBytes();
}

Uint8List _chunk(String name, List<int> data) {
  final body = [...ascii.encode(name), ...data];
  return (BytesBuilder()
        ..add(_number(data.length))
        ..add(body)
        ..add(_number(_checksum(body))))
      .toBytes();
}

List<int> _number(int value) =>
    Uint8List.sublistView(ByteData(4)..setUint32(0, value));

/// The CRC-32 checksum of the PNG format.
int _checksum(List<int> bytes) {
  var sum = 0xFFFFFFFF;
  for (final byte in bytes) {
    sum ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      sum = sum.isOdd ? sum >> 1 ^ 0xEDB88320 : sum >> 1;
    }
  }
  return sum ^ 0xFFFFFFFF;
}
