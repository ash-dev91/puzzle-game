import 'package:firebase_core/firebase_core.dart';

/// The Firebase project of the game, from its google-services.json. These
/// values are in every copy of the game and are not secret. The rules in
/// firebase/firestore.rules protect the saves.
const FirebaseOptions firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyCnIe9eQnCJBec0KE7kL68JeFj0VUD6ic4',
  appId: '1:681457348:android:7ab9c549ebac04cefcfb91',
  messagingSenderId: '681457348',
  projectId: 'brain-crown-cc0fb',
);

/// The web client in google-services.json, where `client_type` is 3.
const String googleClientId =
    '681457348-98manecj80bg1la6hhpbhpfa1uqsmhb3.apps.googleusercontent.com';
