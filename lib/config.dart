import 'package:firebase_core/firebase_core.dart';

/// Build-time settings, passed with --dart-define (see docs/SETUP.md).
///
/// With no Firebase values the app runs in demo mode with sample data, so it
/// can be installed and tried before the Firebase project exists.
class AppConfig {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const _storageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
  static const _androidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const _iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID', defaultValue: 'pk.ustara.ustara');

  /// Force demo mode even when Firebase values are present.
  static const forceDemo = bool.fromEnvironment('USTARA_DEMO');

  static bool get hasFirebase => _apiKey.isNotEmpty && _projectId.isNotEmpty;
  static bool get useDemo => forceDemo || !hasFirebase;

  static FirebaseOptions firebaseOptions({required bool ios}) => FirebaseOptions(
    apiKey: _apiKey,
    appId: ios ? _iosAppId : _androidAppId,
    messagingSenderId: _senderId,
    projectId: _projectId,
    storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
    iosBundleId: ios ? _iosBundleId : null,
  );
}
