import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAmMRzmBTP2iqotraJjQsxxTFVkU7sJPYs',
    appId: '1:50352381107:android:afd8f86136871cd2cde4c6',
    messagingSenderId: '50352381107',
    projectId: 'homeserve-3f23b',
    storageBucket: 'homeserve-3f23b.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCeOLqnoxTWukn32KH9xgBNqkG0w8yEEvs',
    appId: '1:50352381107:ios:b0c01bfc92662baacde4c6',
    messagingSenderId: '50352381107',
    projectId: 'homeserve-3f23b',
    storageBucket: 'homeserve-3f23b.firebasestorage.app',
    iosBundleId: 'com.example.homeserveMobile',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAmMRzmBTP2iqotraJjQsxxTFVkU7sJPYs',
    appId: '1:50352381107:web:5d1f7d601d98d416cde4c6',
    messagingSenderId: '50352381107',
    projectId: 'homeserve-3f23b',
    authDomain: 'homeserve-3f23b.firebaseapp.com',
    storageBucket: 'homeserve-3f23b.firebasestorage.app',
  );
}
