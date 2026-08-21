import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    throw UnsupportedError(
      'Firebase is currently configured for Web only.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyATDFi-UPT42x87PRsVZixYnZisfgb9LaM",
    authDomain: "portfolio-ebb6c.firebaseapp.com",
    projectId: "portfolio-ebb6c",
    storageBucket: "portfolio-ebb6c.firebasestorage.app",
    messagingSenderId: "538323352045",
    appId: "1:538323352045:web:a4464ed26597a5b94bcfe4",
    measurementId: "G-7VMNFGM1LF"
  );
}
