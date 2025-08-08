
import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static const String workspaceId = 'default'; // keep in sync with backend rules
  static const String ownerEmail = 'kehsaram001@gmail.com';

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBDPh3tLM8-EeVv0ihO8b6JJdNrJAhfJnQ',
    appId: '1:938074109660:web:c7da53da8d615ca8bce619',
    messagingSenderId: '938074109660',
    projectId: 'nandhu-firelogin',
    authDomain: 'nandhu-firelogin.firebaseapp.com',
    storageBucket: 'nandhu-firelogin.appspot.com',
    measurementId: 'G-5ZRTDZVJZH',
  );
}
