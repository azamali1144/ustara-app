import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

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
  static const _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  /// The USTARA server (functions/ on Netlify's free plan), for example
  /// https://ustara-api.netlify.app. Sign-in codes, bookings, bills, photos.
  static const apiUrl = String.fromEnvironment('API_URL');

  /// Android download link shown to barbers and the partner on the web.
  static const apkUrl = 'https://github.com/azamali1144/ustara-app/releases/latest/download/ustara.apk';
  static const _iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID', defaultValue: 'pk.ustara.ustara');

  /// Built for the web portal (ustara-web): only customers and the owner may
  /// use it; barbers and the partner are sent to the phone app.
  static const webPortal = bool.fromEnvironment('USTARA_WEB_PORTAL');

  /// Force demo mode even when Firebase values are present.
  static const forceDemo = bool.fromEnvironment('USTARA_DEMO');

  static bool get hasFirebase =>
      _apiKey.isNotEmpty && _projectId.isNotEmpty && apiUrl.isNotEmpty && (!kIsWeb || _webAppId.isNotEmpty);
  static bool get useDemo => forceDemo || !hasFirebase;

  static FirebaseOptions firebaseOptions({required bool ios, bool web = false}) => FirebaseOptions(
    apiKey: _apiKey,
    appId: web ? _webAppId : (ios ? _iosAppId : _androidAppId),
    authDomain: web ? (_authDomain.isEmpty ? '$_projectId.firebaseapp.com' : _authDomain) : null,
    messagingSenderId: _senderId,
    projectId: _projectId,
    storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
    iosBundleId: ios && !web ? _iosBundleId : null,
  );
}
