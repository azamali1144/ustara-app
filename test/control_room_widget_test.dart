import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ustara/app.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/data/providers.dart';
import 'package:ustara/features/admin/admin_shell.dart';
import 'package:ustara/features/common/voice_io.dart';
import 'package:ustara/theme/ustara_theme.dart';

import 'fake_voice.dart';

void main() {
  final now = DateTime(2027, 1, 10, 15, 2);

  for (final (label, size) in [('phone', const Size(1080, 2340)), ('laptop', const Size(2880, 1800))]) {
    for (final lang in ['en', 'ur']) {
      testWidgets('owner control room pages open ($label, $lang)', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = label == 'phone' ? 3 : 2;
        addTearDown(tester.view.reset);
        addTearDown(() => UstaraColors.palette = ustaraPalettes.first);
        final backend = DemoBackend(clock: () => now);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              backendProvider.overrideWithValue(backend),
              clockProvider.overrideWithValue(() => now),
              voiceIoProvider.overrideWithValue(FakeVoiceIO()),
            ],
            child: const UstaraApp(),
          ),
        );
        await tester.pumpAndSettle();
        if (lang == 'ur') {
          await tester.tap(find.text('اردو'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const Key('demo-admin')));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.person_outline).first);
        await tester.pumpAndSettle();
        for (final key in ['cr-services', 'cr-hours', 'cr-offers', 'cr-campaign', 'cr-export', 'cr-audit']) {
          await tester.scrollUntilVisible(
            find.byKey(Key(key)),
            300,
            scrollable: find.descendant(of: find.byType(AdminMe), matching: find.byType(Scrollable)).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(Key(key)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: key);
          expect(find.byType(BackButton), findsOneWidget, reason: key);
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
