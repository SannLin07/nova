// Public Firebase client configuration for NOVA Development. No admin credentials.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

abstract final class NovaFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => throw UnsupportedError(
        'Firebase is configured for Android, iOS, and web.',
      ),
    };
  }

  static const web = FirebaseOptions(
    apiKey: "AIzaSyAf-FupogKTuM0r-c5ynUTdnWws5Ebm1EE",
    appId: "1:137607386564:web:039d6e3024888f6b568091",
    messagingSenderId: "137607386564",
    projectId: "nova-universe-dev-20261111",
    authDomain: "nova-universe-dev-20261111.firebaseapp.com",
    storageBucket: "nova-universe-dev-20261111.firebasestorage.app",
  );
  static const android = FirebaseOptions(
    apiKey: "AIzaSyD24wJ-2RyjIX-YB_AfUzEt5uirISQZ9eQ",
    appId: "1:137607386564:android:df7a494cc249cc0e568091",
    messagingSenderId: "137607386564",
    projectId: "nova-universe-dev-20261111",
    storageBucket: "nova-universe-dev-20261111.firebasestorage.app",
  );
  static const ios = FirebaseOptions(
    apiKey: "AIzaSyCSUz28eb0YxtPINMUk-u9lKTfWEZDqurM",
    appId: "1:137607386564:ios:d1f1f1cb68e1f452568091",
    messagingSenderId: "137607386564",
    projectId: "nova-universe-dev-20261111",
    storageBucket: "nova-universe-dev-20261111.firebasestorage.app",
    iosBundleId: "app.nova.nova",
  );
}
