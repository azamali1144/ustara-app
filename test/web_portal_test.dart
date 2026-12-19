import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ustara/app.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/data/providers.dart';
import 'package:ustara/domain/app_config.dart';
import 'package:ustara/features/common/voice_io.dart';
import 'package:ustara/l10n/app_localizations.dart';

import 'fake_voice.dart';

void main() {
  final now = DateTime(2027, 1, 10, 15, 2);

  Future<DemoBackend> pumpAs(WidgetTester tester, String role, {Size size = const Size(390, 844)}) async {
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
        child: const UstaraApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('demo-$role')));
    await tester.pumpAndSettle();
    return backend;
  }

  Future<void> openMe(WidgetTester tester) async {
    await tester.tap(find.text('Me').last);
    await tester.pumpAndSettle();
  }

  testWidgets('owner saves email and sends the report now', (tester) async {
    final backend = await pumpAs(tester, 'admin');
    await openMe(tester);
    await tester.tap(find.byKey(const Key('open-my-profile')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('owner-email')), 'not-an-email');
    await tester.tap(find.byKey(const Key('owner-save')));
    await tester.pumpAndSettle();
    expect(find.text('Please check the email address'), findsOneWidget);
    expect(backend.reportsSent, 0);

    await tester.enterText(find.byKey(const Key('owner-email')), 'owner@example.com');
    await tester.enterText(find.byKey(const Key('owner-name')), 'Muhammad Azam');
    await tester.tap(find.byKey(const Key('owner-save')));
    await tester.pumpAndSettle();
    var me = (await backend.watchSession().first)!;
    expect(me.email, 'owner@example.com');
    expect(me.name, 'Muhammad Azam');

    await tester.ensureVisible(find.byKey(const Key('daily-report')));
    await tester.tap(find.byKey(const Key('daily-report')));
    await tester.pumpAndSettle();
    me = (await backend.watchSession().first)!;
    expect(me.dailyReport, isFalse);

    await tester.ensureVisible(find.byKey(const Key('send-report')));
    await tester.tap(find.byKey(const Key('send-report')));
    await tester.pumpAndSettle();
    expect(backend.reportsSent, 1);
  });

  testWidgets('owner edits the website profile', (tester) async {
    final backend = await pumpAs(tester, 'admin');
    await openMe(tester);
    await tester.tap(find.byKey(const Key('open-site-profile')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('site-address')), 'B1 corner shop');
    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.byKey(const Key('site-whatsapp')), 200, scrollable: list);
    await tester.enterText(find.byKey(const Key('site-whatsapp')), '03001234567');
    await tester.scrollUntilVisible(find.byKey(const Key('site-offerUr')), 200, scrollable: list);
    await tester.enterText(find.byKey(const Key('site-offerUr')), 'پہلی کٹنگ پر رعایت');
    await tester.scrollUntilVisible(find.textContaining('USTARA artwork'), 200, scrollable: list);
    await tester.tap(find.byKey(const Key('site-save')));
    await tester.pumpAndSettle();
    final site = (await backend.watchConfig().first).site;
    expect(site.address, 'B1 corner shop');
    expect(site.whatsapp, '03001234567');
    expect(site.offerUr, 'پہلی کٹنگ پر رعایت');
  });

  test('site profile survives a save and load', () {
    const site = ShopSite(address: 'B1', instagram: 'https://instagram.com/ustara', gallery: ['https://x/1.jpg']);
    final back = AppConfig.fromMap(const AppConfig(site: site).toMap()).site;
    expect(back.address, 'B1');
    expect(back.instagram, 'https://instagram.com/ustara');
    expect(back.gallery, ['https://x/1.jpg']);
  });

  testWidgets('laptop screens get the side menu', (tester) async {
    await pumpAs(tester, 'admin', size: const Size(1366, 800));
    expect(find.byKey(const Key('side-nav')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('phones keep the bottom tabs', (tester) async {
    await pumpAs(tester, 'customer');
    expect(find.byKey(const Key('side-nav')), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  test('staff are only blocked in the web portal build', () {
    // Tests run the phone build, where barbers and the partner are welcome.
    expect(staffBlockedOnWeb(false), isFalse);
  });

  testWidgets('web staff screen points to the phone app', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(DemoBackend(clock: () => now))],
        child: const MaterialApp(
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: WebStaffScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ustara.apk'), findsOneWidget);
  });
}
