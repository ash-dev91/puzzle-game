import 'dart:convert';

import 'package:flutter/foundation.dart';

/// What this phone knows about the last time it met the account.
@immutable
class SyncMemory {
  const new({
    required this.account,
    required this.email,
    this.saveId,
    this.base,
    this.sentFrom,
    this.sent,
  });

  factory parse(String text) {
    final all = (jsonDecode(text) as Map<String, dynamic>)
        .cast<String, String?>();
    return SyncMemory(
      account: all['account']!,
      email: all['email']!,
      saveId: all['saveId'],
      base: all['base'],
      sentFrom: all['sentFrom'],
      sent: all['sent'],
    );
  }

  /// The account that the progress on this phone belongs to.
  final String account;

  /// Its address. A new account with the same one follows a deleted account.
  final String email;

  /// The save that this phone met, or null before the first time.
  final String? saveId;

  /// The progress that both had then.
  final String? base;

  /// The progress of this phone that went into [sent].
  final String? sentFrom;

  /// The progress that was sent last, as long as nobody knows whether it
  /// arrived. Without it, growth could count twice after a lost connection.
  final String? sent;

  @override
  String toString() => jsonEncode({
    'account': account,
    'email': email,
    'saveId': saveId,
    'base': base,
    'sentFrom': sentFrom,
    'sent': sent,
  });
}
