import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are configured for Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBPCfKr6Ie8_fVt3ZR_W-i8DVcRtWFUUNs',
    appId: '1:134037637685:android:4fde49d7a7f43e0284ff7c',
    messagingSenderId: '134037637685',
    projectId: 'remoteward-fb-2026',
    storageBucket: 'remoteward-fb-2026.firebasestorage.app',
  );
}
