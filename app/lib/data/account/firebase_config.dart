import 'package:firebase_core/firebase_core.dart';

/// The Firebase project of the game, from its google-services.json. These
/// values are in every copy of the game and are not secret. The rules in
/// firebase/firestore.rules protect the saves.
///
/// Null until the project exists. Then the game has no accounts.
const FirebaseOptions? firebaseOptions = null;

/// The web client in google-services.json, where `client_type` is 3.
const String googleClientId = '';
