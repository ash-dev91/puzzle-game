import 'dart:async';

import 'package:brain_crown/data/account/accounts.dart';
import 'package:brain_crown/data/account/firebase_config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logging/logging.dart';

final _log = Logger('Accounts');

/// Whether Google refused this copy of the game. It then says that the player
/// closed the page, and only its words tell the difference: "[16] Account
/// reauth failed." or "[28444] Developer console is not set up correctly."
@visibleForTesting
bool isStrangeCopy(GoogleSignInException error) => RegExp(
  r'reauth failed|\[28444\]',
  caseSensitive: false,
).hasMatch(error.description ?? '');

/// Google accounts, with the saves in Firestore.
class FirebaseAccounts implements Accounts {
  new _(FirebaseOptions options) : _isReady = _start(options);

  /// Null on iPhones, where the game has no accounts yet. Apple also asks for
  /// its own way to sign in there.
  static FirebaseAccounts? open() =>
      defaultTargetPlatform == TargetPlatform.android
      ? FirebaseAccounts._(firebaseOptions)
      : null;

  /// The player sees a turning circle meanwhile, so it must end.
  static const _patience = Duration(seconds: 30);

  final Future<void> _isReady;

  static Future<void> _start(FirebaseOptions options) async {
    await Firebase.initializeApp(options: options);
    await GoogleSignIn.instance.initialize(serverClientId: googleClientId);
  }

  static Account? _accountOf(User? user) =>
      user == null ? null : Account(id: user.uid, email: user.email ?? '');

  @override
  Stream<Account?> get changes async* {
    await _isReady;
    yield* FirebaseAuth.instance.authStateChanges().map(_accountOf);
  }

  @override
  Future<Account?> signIn() => _explained(() async {
    final google = await _askGoogle();
    if (google == null) return null;
    final signedIn = await FirebaseAuth.instance
        .signInWithCredential(google)
        .timeout(_patience);
    final user = signedIn.user;
    if (user == null) return null;
    final profile = signedIn.additionalUserInfo?.profile;
    return Account(
      id: user.uid,
      email: user.email ?? '',
      name: profile?['given_name'] as String? ?? user.displayName,
    );
  });

  /// Lets the player pick a Google account. Null if they close the page.
  Future<AuthCredential?> _askGoogle() async {
    try {
      final account = await GoogleSignIn.instance.authenticate();
      return GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        _log.info('Google sign-in was closed: ${error.description}');
        if (isStrangeCopy(error)) throw AccountProblem.strangeCopy;
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<void> signOut() => _explained(() async {
    await FirebaseAuth.instance.signOut();
    // Without this, Google would pick the same account again.
    await GoogleSignIn.instance.signOut();
  });

  @override
  Future<bool> stillExists() => _explained(() async {
    try {
      await FirebaseAuth.instance.currentUser?.reload();
    } on FirebaseAuthException catch (error) {
      const gone = {'user-not-found', 'user-disabled', 'user-token-expired'};
      if (!gone.contains(error.code)) rethrow;
      await FirebaseAuth.instance.signOut();
    }
    return FirebaseAuth.instance.currentUser != null;
  });

  @override
  Future<bool> delete() => _explained(() async {
    final user = FirebaseAuth.instance.currentUser!;
    // Firebase deletes an account only right after signing in.
    final google = await _askGoogle();
    if (google == null) return false;
    await user.reauthenticateWithCredential(google);
    await FirestoreSaves(FirebaseFirestore.instance).delete(user.uid);
    await user.delete();
    await GoogleSignIn.instance.signOut();
    return true;
  });

  @override
  Future<void> changeSave(
    Account account,
    Future<OnlineSave?> Function(OnlineSave? save) change,
  ) => _explained(
    () => FirestoreSaves(FirebaseFirestore.instance).change(account.id, change),
  );

  Future<T> _explained<T>(Future<T> Function() action) async {
    try {
      await _isReady;
      return await action();
    } on AccountProblem {
      rethrow;
    } on GoogleSignInException catch (error) {
      _log.warning('Google sign-in failed', error);
      throw switch (error.code) {
        GoogleSignInExceptionCode.interrupted => AccountProblem.offline,
        GoogleSignInExceptionCode.providerConfigurationError =>
          AccountProblem.noGoogle,
        _ => AccountProblem.unknown,
      };
    } on FirebaseException catch (error) {
      _log.warning('Firebase failed', error);
      const offline = {
        'network-request-failed',
        'unavailable',
        'deadline-exceeded',
      };
      throw switch (error.code) {
        final code when offline.contains(code) => AccountProblem.offline,
        'user-mismatch' => AccountProblem.otherAccount,
        _ => AccountProblem.unknown,
      };
    } on TimeoutException {
      throw AccountProblem.offline;
    } on Exception catch (error) {
      _log.warning('Something else failed', error);
      throw AccountProblem.unknown;
    }
  }
}

/// The saves in the database, one document for each account. The rules in
/// firebase/firestore.rules check every field.
class FirestoreSaves {
  const new(this._store);

  final FirebaseFirestore _store;

  DocumentReference<Map<String, dynamic>> _saveOf(String player) =>
      _store.collection('saves').doc(player);

  Future<void> change(
    String player,
    Future<OnlineSave?> Function(OnlineSave? save) change,
  ) => _store.runTransaction((transaction) async {
    final document = _saveOf(player);
    final data = (await transaction.get(document)).data();
    final next = await change(
      data == null
          ? null
          : OnlineSave(
              id: data['id'] as String,
              version: data['version'] as int,
              progress: data['progress'] as String,
            ),
    );
    if (next == null) return;
    transaction.set(document, {
      'id': next.id,
      'version': next.version,
      'progress': next.progress,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }, timeout: const Duration(seconds: 15));

  /// A plain delete would wait for the internet and then come back later. A
  /// transaction fails at once.
  Future<void> delete(String player) => _store.runTransaction(
    (transaction) async => transaction.delete(_saveOf(player)),
    timeout: const Duration(seconds: 15),
  );
}
