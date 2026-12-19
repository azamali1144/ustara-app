import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ustara/app.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/data/providers.dart';
import 'package:ustara/domain/app_config.dart';
import 'package:ustara/domain/models.dart';
import 'package:ustara/domain/team.dart';
import 'package:ustara/features/common/voice_io.dart';
import 'package:ustara/l10n/app_localizations_en.dart';
import 'package:ustara/l10n/l10n_overrides.dart';
import 'package:ustara/theme/ustara_theme.dart';

import 'fake_voice.dart';

void main() {
  final now = DateTime(2027, 1, 10, 15, 2);

  test('owner texts replace built-in ones, placeholders filled', () {
    final l = L10nWithOverrides(L10nEn(), {'navHome': 'Dashboard', 'hello': 'Salaam, {name}!'});
    expect(l.navHome, 'Dashboard');
    expect(l.hello('Hamza'), 'Salaam, Hamza!');
    expect(l.navBook, L10nEn().navBook);
  });

  Future<DemoBackend> pumpAs(WidgetTester tester, String role, {AppConfig? config}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(() => UstaraColors.palette = ustaraPalettes.first);
    final backend = DemoBackend(clock: () => now);
    if (config != null) {
      backend.debugSignInAs('a1');
      await backend.saveConfig(config);
      await backend.signOut();
    }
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
    await tester.tap(find.byKey(Key('demo-$role')));
    await tester.pumpAndSettle();
    return backend;
  }

  testWidgets('owner acts as a barber, works for him, and comes back', (tester) async {
    final backend = await pumpAs(tester, 'admin');
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-backoffice')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bo-act')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('act-b-ali')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stop-acting')), findsOneWidget);
    expect(find.text('Bilal Ahmed'), findsWidgets); // Ali's client in the chair
    await backend.presence('checkIn');
    await tester.tap(find.byKey(const Key('stop-acting')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stop-acting')), findsNothing);
    expect(find.byKey(const Key('open-backoffice')), findsNothing); // back on Home
    final log = await backend.watchActivity(now).first;
    expect(log.any((e) => e.kind == ActivityKind.checkIn && e.actorName == 'Ali' && e.byOwner), isTrue);
  });

  testWidgets('a turned-off feature disappears from that mode', (tester) async {
    await pumpAs(
      tester,
      'customer',
      config: const AppConfig(features: {'customer.queue': false, 'customer.voice': false}),
    );
    expect(find.text('Queue'), findsNothing);
    expect(find.text('Book'), findsOneWidget);
    expect(find.byKey(const Key('voice-fab')), findsNothing);
  });

  testWidgets('owner phrases, texts and theme show in the app', (tester) async {
    await pumpAs(
      tester,
      'barber',
      config: const AppConfig(
        theme: 'emerald',
        voicePhrases: {
          'barber.en': ['Shop ki safai ho gayi'],
          'barber.ur': ['دکان کی صفائی ہو گئی'],
        },
        texts: {
          'en': {'navToday': 'My chair'},
          'ur': {'navToday': 'میری کرسی'},
        },
      ),
    );
    expect(UstaraColors.brass, paletteById('emerald').accent);
    expect(find.text('My chair').evaluate().isNotEmpty || find.text('میری کرسی').evaluate().isNotEmpty, isTrue);
    await tester.tap(find.byKey(const Key('voice-fab')));
    await tester.pumpAndSettle();
    expect(
      find.text('Shop ki safai ho gayi').evaluate().isNotEmpty ||
          find.text('دکان کی صفائی ہو گئی').evaluate().isNotEmpty,
      isTrue,
    );
  });

  test('only the owner saves settings; customers cannot act as anyone', () async {
    final backend = DemoBackend(clock: () => now);
    await backend.demoSignIn(Role.customer);
    expect(() => backend.saveConfig(const AppConfig()), throwsA(anything));
    expect(() => backend.actAs(null), throwsA(anything));
  });
}
