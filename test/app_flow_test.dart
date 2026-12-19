import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ustara/app.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/data/providers.dart';
import 'package:ustara/domain/models.dart';
import 'package:ustara/features/common/voice_io.dart';

import 'fake_voice.dart';

/// End-to-end flows on the demo backend, one per role.
/// Scrolls the visible tab's list until [finder] is built and on screen.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  final scrollable = find
      .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
      .hitTestable();
  await tester.scrollUntilVisible(finder, 300, scrollable: scrollable.first);
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime(2027, 1, 10, 15, 2);

  Future<DemoBackend> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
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
    return backend;
  }

  testWidgets('customer books again in one tap', (tester) async {
    final backend = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('demo-customer')));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Hamza'), findsOneWidget);
    final before = (await backend.watchCustomerBookings('c1').first).length;
    await tester.tap(find.byKey(const Key('book-again')));
    await tester.pumpAndSettle();
    expect((await backend.watchCustomerBookings('c1').first).length, before + 1);
    expect(find.textContaining('Booked for'), findsOneWidget);
  });

  testWidgets('partner takes payment at the counter', (tester) async {
    final backend = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('demo-partner')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Counter'));
    await tester.pumpAndSettle();
    final payButtons = find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('pay-'),
    );
    expect(payButtons, findsWidgets);
    final billsBefore = (await backend.watchBillsForDay(now).first).length;
    await tester.tap(payButtons.first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('bill-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bill-confirm')));
    await tester.pumpAndSettle();
    expect((await backend.watchBillsForDay(now).first).length, billsBefore + 1);
  });

  testWidgets('owner approves a request', (tester) async {
    final backend = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('demo-admin')));
    await tester.pumpAndSettle();
    expect(find.text('Today so far'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('approve-ap1')));
    await tester.tap(find.byKey(const Key('approve-ap1')).first);
    await tester.pumpAndSettle();
    final a = (await backend.watchApprovals().first).firstWhere((x) => x.id == 'ap1');
    expect(a.status, ApprovalStatus.approved);
  });

  testWidgets('barber completes a cut by voice with a confirm card', (tester) async {
    final backend = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('demo-barber')));
    await tester.pumpAndSettle();
    expect(find.text('Bilal Ahmed'), findsOneWidget);
    await tester.tap(find.byKey(const Key('voice-fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('voice-text')), 'Bilal bhai ka fade aur beard ho gaya, 1400 cash diye');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Save this?'), findsOneWidget);
    final billsBefore = (await backend.watchBillsForDay(now).first).length;
    await tester.ensureVisible(find.byKey(const Key('voice-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('voice-confirm')));
    await tester.pumpAndSettle();
    final bills = await backend.watchBillsForDay(now).first;
    expect(bills.length, billsBefore + 1);
    expect(bills.first.customerName, 'Bilal Ahmed');
    expect(bills.first.total, 1400);
  });

  testWidgets('Urdu switches the app to right-to-left', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byKey(const Key('demo-customer')))), TextDirection.rtl);
  });

  testWidgets('customer sees level and referral code on Rewards', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('demo-customer')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rewards'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Regular'));
    expect(find.text('Regular'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('referral-code')));
    expect(find.byKey(const Key('referral-code')), findsOneWidget);
  });

  testWidgets('partner lowers stock and owner sees payroll', (tester) async {
    final backend = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('demo-partner')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stock'));
    await tester.pumpAndSettle();
    expect(find.text('WhatsApp chats for you'), findsOneWidget);
    await tester.tap(find.byKey(const Key('stock-minus-blades')));
    await tester.pumpAndSettle();
    expect((await backend.watchStock().first).firstWhere((s) => s.id == 'blades').quantity, 17);

    await backend.demoSignIn(Role.admin);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Payroll this month'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('pay-ali')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay-ali')));
    await tester.pumpAndSettle();
    expect(await backend.watchPaidPayslips('2027-01').first, contains('ali'));
  });
}
