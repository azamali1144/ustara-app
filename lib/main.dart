import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'config.dart';
import 'data/backend.dart';
import 'data/demo_backend.dart';
import 'data/firebase_backend.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Backend backend;
  if (AppConfig.useDemo) {
    backend = DemoBackend();
  } else {
    await Firebase.initializeApp(
      options: AppConfig.firebaseOptions(ios: defaultTargetPlatform == TargetPlatform.iOS, web: kIsWeb),
    );
    backend = FirebaseBackend();
  }
  runApp(ProviderScope(overrides: [backendProvider.overrideWithValue(backend)], child: const UstaraApp()));
}
