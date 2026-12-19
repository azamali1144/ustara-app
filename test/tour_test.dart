import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ustara/app.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/data/providers.dart';
import 'package:ustara/features/common/voice.dart';
import 'package:ustara/features/common/voice_io.dart';

import 'fake_voice.dart';

/// Visits every tab of every role in English and Urdu on a small phone
/// and scrolls each one to the end. Any overflow or exception fails.
/// With SHOTS=1 it also saves a screenshot of each tab to build/tour/.
void main() {
  final now = DateTime(2027, 1, 10, 15, 2);
  final shots = Platform.environment['SHOTS'] == '1';
  const boundary = Key('tour-root');

  setUpAll(() async {
    if (!shots) return;
    Future<void> load(String family, Future<ByteData> bytes) async {
      final l = FontLoader(family)..addFont(bytes);
      await l.load();
    }

    await load('Inter', rootBundle.load('assets/fonts/Inter.ttf'));
    await load('Cinzel', rootBundle.load('assets/fonts/Cinzel.ttf'));
    await load('NotoNastaliqUrdu', rootBundle.load('assets/fonts/NotoNastaliqUrdu.ttf'));
    final icons = File('build/unit_test_assets/fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      await load('MaterialIcons', Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    }
  });

  Future<void> snap(WidgetTester tester, String name) async {
    if (!shots) return;
    final ro = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
    await tester.runAsync(() async {
      final img = await ro.toImage(pixelRatio: 1);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      final f = File('build/tour/$name.png')..createSync(recursive: true);
      f.writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> scrollToEnd(WidgetTester tester) async {
    final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
    if (lists.evaluate().isEmpty) return;
    for (var i = 0; i < 12; i++) {
      await tester.drag(lists.first, const Offset(0, -500), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
  }

  for (final lang in ['en', 'ur']) {
    testWidgets('tour backoffice ($lang)', (tester) async {
      final size = shots ? const Size(390, 1500) : const Size(360, 740);
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final backend = DemoBackend(clock: () => now);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            backendProvider.overrideWithValue(backend),
            clockProvider.overrideWithValue(() => now),
            voiceIoProvider.overrideWithValue(FakeVoiceIO()),
          ],
          child: const RepaintBoundary(key: boundary, child: UstaraApp()),
        ),
      );
      await tester.pumpAndSettle();
      if (lang == 'ur') {
        await tester.tap(find.text('اردو'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(const Key('demo-admin')));
      await tester.pumpAndSettle();
      if (lang == 'ur') await backend.updateProfile(language: 'ur');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(NavigationDestination).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-backoffice')));
      await tester.pumpAndSettle();
      await snap(tester, '${lang}_bo_0');
      for (final page in ['bo-act', 'bo-features', 'bo-voice', 'bo-brand', 'bo-texts']) {
        await tester.ensureVisible(find.byKey(Key(page)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key(page)));
        await tester.pumpAndSettle();
        await snap(tester, '${lang}_$page');
        await scrollToEnd(tester);
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
      }
    });
  }

  for (final lang in ['en', 'ur']) {
    for (final role in ['customer', 'barber', 'partner', 'admin']) {
      testWidgets('tour $role ($lang)', (tester) async {
        final size = shots ? const Size(390, 1500) : const Size(360, 740);
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final backend = DemoBackend(clock: () => now);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              backendProvider.overrideWithValue(backend),
              clockProvider.overrideWithValue(() => now),
              voiceIoProvider.overrideWithValue(FakeVoiceIO()),
            ],
            child: const RepaintBoundary(key: boundary, child: UstaraApp()),
          ),
        );
        await tester.pumpAndSettle();
        if (lang == 'ur') {
          await tester.tap(find.text('اردو'));
          await tester.pumpAndSettle();
        }
        if (role == 'customer') await snap(tester, '${lang}_0_signin');
        await tester.tap(find.byKey(Key('demo-$role')));
        await tester.pumpAndSettle();
        final tabs = find.byType(NavigationDestination).evaluate().length;
        expect(tabs, greaterThanOrEqualTo(3));
        for (var i = 0; i < tabs; i++) {
          await tester.tap(find.byType(NavigationDestination).at(i));
          await tester.pumpAndSettle();
          await snap(tester, '${lang}_${role}_$i');
          await scrollToEnd(tester);
        }
        // The voice agent sheet, with a spoken question answered.
        await tester.tap(find.byKey(const Key('voice-fab')));
        await tester.pumpAndSettle();
        await snap(tester, '${lang}_${role}_voice');
        await tester.tap(find.descendant(of: find.byType(VoiceSheet), matching: find.byType(ActionChip)).first);
        await tester.pumpAndSettle();
        await snap(tester, '${lang}_${role}_voice_answer');
      });
    }
  }
}
