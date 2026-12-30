import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who is signed in.
@immutable
class Account {
  const new({required this.id, required this.email, this.name});

  final String id;
  final String email;

  /// The given name, known only right after signing in.
  final String? name;
}

/// Why something with an account didn't work.
enum AccountProblem implements Exception {
  /// There is no internet connection.
  offline,

  /// A newer version of the game wrote the save.
  oldGame,

  /// The progress on this phone belongs to another account.
  otherAccount,

  /// Google can't sign anybody in on this phone.
  noGoogle,

  /// Firebase doesn't have the key that signed this copy of the game.
  strangeCopy,

  /// Anything else.
  unknown,
}

/// Progress as an account keeps it.
@immutable
class OnlineSave {
  const new({required this.id, required this.version, required this.progress});

  /// Stays the same until the player erases everything.
  final String id;

  /// The version of the text in [progress].
  final int version;
  final String progress;
}

/// Signs players in and keeps their saves. Everything here can throw an
/// [AccountProblem].
abstract interface class Accounts {
  /// Who is signed in, now and whenever that changes.
  Stream<Account?> get changes;

  /// Returns null if the player changed their mind.
  Future<Account?> signIn();

  Future<void> signOut();

  /// Whether the account still exists. If not, it is signed out.
  Future<bool> stillExists();

  /// Deletes the save and the account, after the player signed in once more.
  /// Returns false if they changed their mind.
  Future<bool> delete();

  /// Changes the save of [account] in one step that no other phone can come
  /// between. [change] gets the save, or null if there is none, and returns
  /// what to write, or null to leave it. It can run more than once.
  Future<void> changeSave(
    Account account,
    Future<OnlineSave?> Function(OnlineSave? save) change,
  );
}

/// Null where the game has no accounts. Then nothing about them shows.
final accountsProvider = Provider<Accounts?>((ref) => null);
