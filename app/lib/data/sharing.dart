import 'dart:typed_data';

import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

final sharerProvider = Provider<Sharer>((ref) => const Sharer());

/// Opens the phone's own share sheet. Tests replace it.
class Sharer {
  const new();

  Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  Future<void> sharePicture(Uint8List png, {required String text}) =>
      SharePlus.instance.share(
        ShareParams(
          text: text,
          files: [
            XFile.fromData(png, mimeType: 'image/png', name: 'brain.png'),
          ],
          fileNameOverrides: const ['brain.png'],
        ),
      );
}

/// The message that carries a challenge code.
String challengeText(ChallengeCode code) =>
    'I scored ${Duel.overall(code.scores)}% in Brain Crown. Can you beat me? '
    'Tap “Challenge a friend” in the game and type this code: $code';
