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
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDtbxjN856uEzcF6MUg0O2RXCSg5gGk5KE',
    appId: '1:556486230879:web:1f3b5d5f358081b868acea',
    messagingSenderId: '556486230879',
    projectId: 'fyp-revised',
    authDomain: 'fyp-revised.firebaseapp.com',
    storageBucket: 'fyp-revised.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDb5Gs_no74Hy4QvoejZpq9ieL9HHjzNDc',
    appId: '1:556486230879:android:e45e420f343d316368acea',
    messagingSenderId: '556486230879',
    projectId: 'fyp-revised',
    storageBucket: 'fyp-revised.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAGGgyisCjxuXNDaYpWWOc7u0Z_VS7PAuQ',
    appId: '1:556486230879:ios:89a864da1ca8867768acea',
    messagingSenderId: '556486230879',
    projectId: 'fyp-revised',
    storageBucket: 'fyp-revised.firebasestorage.app',
    iosBundleId: 'com.example.fypRevised',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAGGgyisCjxuXNDaYpWWOc7u0Z_VS7PAuQ',
    appId: '1:556486230879:ios:89a864da1ca8867768acea',
    messagingSenderId: '556486230879',
    projectId: 'fyp-revised',
    storageBucket: 'fyp-revised.firebasestorage.app',
    iosBundleId: 'com.example.fypRevised',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDtbxjN856uEzcF6MUg0O2RXCSg5gGk5KE',
    appId: '1:556486230879:web:df417bdf0b2c30a568acea',
    messagingSenderId: '556486230879',
    projectId: 'fyp-revised',
    authDomain: 'fyp-revised.firebaseapp.com',
    storageBucket: 'fyp-revised.firebasestorage.app',
  );
}
