
// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD4SgkZXp7y1YDuPRCUvGXoB82ZXR1dVOQ',
    appId: '1:1006294414887:web:049c18890cd7e989a68002',
    messagingSenderId: '1006294414887',
    projectId: 'website-8b9be',
    authDomain: 'website-8b9be.firebaseapp.com',
    databaseURL: 'https://website-8b9be-default-rtdb.firebaseio.com',
    storageBucket: 'website-8b9be.appspot.com',
    measurementId: 'G-ENGR26FR9H',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD4SgkZXp7y1YDuPRCUvGXoB82ZXR1dVOQ',
    appId: '1:1006294414887:android:049c18890cd7e989a68002',
    messagingSenderId: '1006294414887',
    projectId: 'website-8b9be',
    authDomain: 'website-8b9be.firebaseapp.com',
    databaseURL: 'https://website-8b9be-default-rtdb.firebaseio.com',
    storageBucket: 'website-8b9be.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD4SgkZXp7y1YDuPRCUvGXoB82ZXR1dVOQ',
    appId: '1:1006294414887:ios:049c18890cd7e989a68002',
    messagingSenderId: '1006294414887',
    projectId: 'website-8b9be',
    authDomain: 'website-8b9be.firebaseapp.com',
    databaseURL: 'https://website-8b9be-default-rtdb.firebaseio.com',
    storageBucket: 'website-8b9be.appspot.com',
    iosBundleId: 'com.example.hotelManagement',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyD4SgkZXp7y1YDuPRCUvGXoB82ZXR1dVOQ',
    appId: '1:1006294414887:macos:049c18890cd7e989a68002',
    messagingSenderId: '1006294414887',
    projectId: 'website-8b9be',
    authDomain: 'website-8b9be.firebaseapp.com',
    databaseURL: 'https://website-8b9be-default-rtdb.firebaseio.com',
    storageBucket: 'website-8b9be.appspot.com',
    iosBundleId: 'com.example.hotelManagement',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD4SgkZXp7y1YDuPRCUvGXoB82ZXR1dVOQ',
    appId: '1:1006294414887:web:049c18890cd7e989a68002',
    messagingSenderId: '1006294414887',
    projectId: 'website-8b9be',
    authDomain: 'website-8b9be.firebaseapp.com',
    databaseURL: 'https://website-8b9be-default-rtdb.firebaseio.com',
    storageBucket: 'website-8b9be.appspot.com',
  );
}