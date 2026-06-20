// ─────────────────────────────────────────────────────────────────────────────
//  firebase_options.dart
//
//  IMPORTANT: This file contains PLACEHOLDER values.
//  You MUST replace every value here with your own Firebase project credentials.
//
//  HOW TO GENERATE THIS FILE AUTOMATICALLY:
//  ─────────────────────────────────────────
//  1. Install FlutterFire CLI:
//       dart pub global activate flutterfire_cli
//
//  2. Log in to Firebase:
//       firebase login
//
//  3. Run from inside flutter_app/:
//       flutterfire configure
//
//  That command will:
//    • Let you pick your Firebase project
//    • Auto-generate this file with real values
//    • Auto-create android/app/google-services.json
//    • Auto-create ios/Runner/GoogleService-Info.plist
//
//  See SETUP_GUIDE.md for full step-by-step instructions.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions not configured for this platform.',
        );
    }
  }

  // ── Replace all REPLACE_WITH_* values below with your real Firebase values ──

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCfO7K_a22EUixS9jcMnfFTvx-r_IbIUa0',
    appId: '1:70755960261:web:f408f4769e5b55195037ac',
    messagingSenderId: '70755960261',
    projectId: 'habits-with-ai',
    authDomain: 'habits-with-ai.firebaseapp.com',
    storageBucket: 'habits-with-ai.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCjp1xFGzL8J__VZ2twEM5OiOj4mrvKGrw',
    appId: '1:70755960261:android:26a906aa6b9c640f5037ac',
    messagingSenderId: '70755960261',
    projectId: 'habits-with-ai',
    storageBucket: 'habits-with-ai.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_IOS_API_KEY',
    appId: 'REPLACE_WITH_IOS_APP_ID',
    messagingSenderId: 'REPLACE_WITH_SENDER_ID',
    projectId: 'REPLACE_WITH_PROJECT_ID',
    storageBucket: 'REPLACE_WITH_PROJECT_ID.firebasestorage.app',
    iosBundleId: 'com.aihabit.flutterApp',
  );
}