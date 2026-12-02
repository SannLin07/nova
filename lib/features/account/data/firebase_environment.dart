import 'package:firebase_core/firebase_core.dart';

import '../../../firebase_options.dart';

abstract final class FirebaseEnvironment {
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static bool get configured => !const bool.fromEnvironment('NOVA_OFFLINE');
  static String get projectId => options.projectId;
  static FirebaseOptions get options {
    if ([_projectId, _apiKey, _appId, _senderId].every((v) => v.isEmpty)) {
      return NovaFirebaseOptions.currentPlatform;
    }
    if ([_projectId, _apiKey, _appId, _senderId].any((v) => v.isEmpty)) {
      throw StateError('Firebase environment override is incomplete.');
    }
    return const FirebaseOptions(
      projectId: _projectId,
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _senderId,
      authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
      storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
      iosBundleId: 'app.nova.nova',
    );
  }
}
