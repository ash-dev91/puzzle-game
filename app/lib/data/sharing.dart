import 'dart:convert';
import 'dart:typed_data';

import 'package:brain_crown/language.dart';
import 'package:brain_crown/name.dart';
import 'package:brain_engine/brain_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Whether this build is for test players. They can send their answers, which
/// shows whether the four areas are equally hard.
final testBuildProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('TEST_BUILD'),
);

final sharerProvider = Provider<Sharer>((ref) => const Sharer());

/// Opens the phone's own share sheet. Tests replace it.
class Sharer {
  const new();

  Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  Future<void> sharePicture(Uint8List png, {required String text}) =>
      _shareFile(png, name: 'brain.png', type: 'image/png', text: text);

  Future<void> shareAnswers(PlayerLog log) => _shareFile(
    utf8.encode('$log'),
    name: 'brain-answers.txt',
    type: 'text/plain',
  );

  Future<void> _shareFile(
    Uint8List bytes, {
    required String name,
    required String type,
    String? text,
  }) => SharePlus.instance.share(
    ShareParams(
      text: text,
      files: [XFile.fromData(bytes, mimeType: type, name: name)],
      fileNameOverrides: [name],
    ),
  );
}

/// The message that carries a challenge code.
String challengeText(ChallengeCode code) => say(
  'I scored ${Duel.overall(code.scores)}% in $gameName. Can you beat me? '
      'My code: $code. Tap “Challenge a friend” in the game and paste it.',
  'حصلت على ${percent(Duel.overall(code.scores))} في $gameName. '
      'هل تستطيع التغلب عليّ؟ رمزي: $code. '
      'اضغط على «تحدَّ صديقًا» في اللعبة والصقه.',
);
