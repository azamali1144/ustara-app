import 'package:flutter_test/flutter_test.dart';
import 'package:ustara/data/backend.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/domain/models.dart';

void main() {
  final now = DateTime(2027, 1, 10, 15, 2);
  late DemoBackend backend;

  setUp(() => backend = DemoBackend(clock: () => now));

  test('customers cannot complete services or give discounts', () async {
    await backend.demoSignIn(Role.customer);
    final b = await backend.joinQueue(serviceIds: const ['haircut']);
    expect(
      () => backend.completeService(bookingId: b.id, serviceIds: const ['haircut'], method: PaymentMethod.cash),
      throwsA(isA<BackendException>()),
    );
  });

  test('a booking cannot take a slot that is already held', () async {
    await backend.demoSignIn(Role.customer);
    final start = DateTime(2027, 1, 11, 12);
    await backend.createBooking(serviceIds: const ['haircut'], start: start, barberId: 'ali');
    expect(
      () => backend.createBooking(serviceIds: const ['haircut'], start: start, barberId: 'ali'),
      throwsA(isA<BackendException>()),
    );
    // "Any barber" still finds a free chair.
    final any = await backend.createBooking(serviceIds: const ['haircut'], start: start);
    expect(any.barberId, isNot('ali'));
  });

  test('partner discount over the limit is saved and sent to the owner', () async {
    await backend.demoSignIn(Role.partner);
    final b = await backend.joinQueue(serviceIds: const ['fade'], customerName: 'Test', customerPhone: '+923000000000');
    final bill = await backend.completeService(
      bookingId: b.id,
      serviceIds: const ['fade'],
      method: PaymentMethod.cash,
      discount: 500,
    );
    expect(bill.total, 500);
    final approvals = await backend.watchApprovals().first;
    expect(approvals.where((a) => a.type == ApprovalType.discount && a.status == ApprovalStatus.pending), hasLength(1));
    final alerts = await backend.watchAlerts().first;
    expect(alerts.first.kind, AlertKind.discountOverLimit);
  });

  test('paying adds a stamp and closing the drawer flags a cash gap', () async {
    await backend.demoSignIn(Role.partner);
    final b = await backend.joinQueue(
      serviceIds: const ['haircut'],
      customerName: 'Walk',
      customerPhone: '+923009999999',
    );
    await backend.completeService(bookingId: b.id, serviceIds: const ['haircut'], method: PaymentMethod.cash);
    final card = await backend.watchLoyalty(b.customerId).first;
    expect(card.stamps, 1);

    final open = await backend.watchCashSession(now).first;
    final closed = await backend.closeDrawer(open!.expectedCash! - 600);
    expect(closed.difference, -600);
    final alerts = await backend.watchAlerts().first;
    expect(alerts.first.kind, AlertKind.cashDifference);
  });

  test('partner delete becomes a request; owner approval voids the bill', () async {
    await backend.demoSignIn(Role.partner);
    final bills = await backend.watchBillsForDay(now).first;
    await backend.voidBill(bills.first.id, 'wrong customer');
    expect((await backend.watchBillsForDay(now).first).first.voided, isFalse);

    await backend.demoSignIn(Role.admin);
    final req = (await backend.watchApprovals().first).firstWhere((a) => a.type == ApprovalType.deleteBill);
    await backend.decideApproval(req.id, true);
    expect((await backend.watchBillsForDay(now).first).firstWhere((b) => b.id == bills.first.id).voided, isTrue);
  });

  test('barbers cannot record expenses by voice', () async {
    await backend.demoSignIn(Role.barber);
    final a = await backend.interpretVoice(text: '500 rupay ka kharcha', language: 'ur');
    expect(a.intent.name, 'unknown');
  });
}
