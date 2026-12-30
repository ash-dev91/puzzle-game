import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The SHA-1 of the key that signed this copy of the game, or null if the
/// phone doesn't say. Google signs players in only from copies whose code is
/// in Firebase, and Google Play signs with keys of its own.
final copyCodeProvider = FutureProvider<String?>(
  (ref) =>
      const OptionalMethodChannel('brain_crown/copy')
          .invokeMethod<String>('code'),
);
