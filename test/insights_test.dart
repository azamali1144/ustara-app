import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ustara/app.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/data/providers.dart';
import 'package:ustara/domain/insights.dart';
import 'package:ustara/domain/models.dart';
import 'package:ustara/features/common/voice_io.dart';

import 'fake_voice.dart';

void main() {
  final now = DateTime(2027, 1, 10, 15, 2);

  Bill bill(
    String id,
    String customer,
    List<(String, int)> lines,
    DateTime at, {
    PaymentMethod m = PaymentMethod.cash,
  }) => Bill(
    id: id,
    customerId: customer,
    customerName: customer,
    barberId: 'ali',
    lines: [for (final (s, p) in lines) BillLine(serviceId: s, name: s, price: p)],
    discount: 0,
    method: m,
    createdAt: at,
    createdBy: 'p1',
  );

  test('insights count every service, payments, new and returning customers', () {
    final today = DateTime(2027, 1, 10);
    final x = buildInsights(
      from: today,
      to: today.add(const Duration(days: 1)),
      now: now,
      history: [
        bill('old', 'c1', [('fade', 1000)], today.subtract(const Duration(days: 40))),
        bill('old2', 'c1', [('fade', 1000)], today.subtract(const Duration(days: 35))),
        bill('a', 'c1', [('fade', 1000), ('beard', 400)], today.add(const Duration(hours: 12))),
        bill('b', 'c9', [('facial', 1500)], today.add(const Duration(hours: 13)), m: PaymentMethod.raast),
        bill('c', 'walk-1', [('haircut', 800)], today.add(const Duration(hours: 13))),
      ],
      bookings: const [],
      customers: [
        CustomerRecord(
          id: 'c9',
          name: 'Talha',
          phone: '+923001112223',
          registeredAt: today.add(const Duration(hours: 11)),
        ),
        CustomerRecord(id: 'c1', name: 'Hamza', phone: '+923001234567', registeredAt: DateTime(2026, 6, 1)),
      ],
    );
    expect(x.sales, 3700);
    expect(x.bills, 3);
    expect(x.serviceCount, 4);
    expect(x.services['facial']!.count, 1);
    expect(x.methods[PaymentMethod.raast]!.amount, 1500);
    expect(x.newCustomers.map((c) => c.name), ['Talha']);
    expect(x.returningClients, 1);
    expect(x.byHour[13], 2300);
    expect(x.topCustomers.first.name, 'c9');
  });

  testWidgets('owner sees Insights with new customers and services', (tester) async {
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
    await tester.tap(find.byKey(const Key('demo-admin')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Services done'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('new-customer-h0')),
      300,
      scrollable: find.descendant(of: find.byKey(const Key('insights-list')), matching: find.byType(Scrollable)),
    );
    expect(find.text('Talha'), findsWidgets);
    await tester.tap(find.byKey(const Key('period-month')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Facial'), findsWidgets);
  });
}
