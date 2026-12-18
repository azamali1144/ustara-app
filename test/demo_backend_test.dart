import 'package:flutter_test/flutter_test.dart';
import 'package:ustara/data/backend.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/domain/growth.dart';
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

  group('stage 2', () {
    test('referral gives both people credit, used on the next bill', () async {
      await backend.demoSignIn(Role.partner);
      final walkIn = await backend.joinQueue(
        serviceIds: const ['haircut'],
        customerName: 'Friend',
        customerPhone: '+923007777777',
      );
      await backend.demoSignIn(Role.customer);
      final code = referralCode('Hamza', 'c1');
      // A customer with past visits cannot use a code.
      expect(() => backend.applyReferral(code), throwsA(isA<BackendException>()));

      // Sign in as the new walk-in customer through the demo session.
      backend.debugSignInAs(walkIn.customerId);
      await backend.applyReferral(code);
      expect((await backend.watchLoyalty(walkIn.customerId).first).credit, 200);
      expect((await backend.watchLoyalty('c1').first).credit, 200);

      await backend.demoSignIn(Role.partner);
      final bill = await backend.completeService(
        bookingId: walkIn.id,
        serviceIds: const ['haircut'],
        method: PaymentMethod.cash,
      );
      expect(bill.total, 600);
      expect((await backend.watchLoyalty(walkIn.customerId).first).credit, 0);
    });

    test('stock going under the reorder level alerts the owner', () async {
      await backend.demoSignIn(Role.partner);
      final foam = (await backend.watchStock().first).firstWhere((s) => s.id == 'foam');
      await backend.adjustStock(foam.id, -3);
      expect((await backend.watchAlerts().first).first.kind, AlertKind.lowStock);
    });

    test('approved advances come off the payslip', () async {
      await backend.demoSignIn(Role.barber);
      await backend.requestAdvance(3000, 'rent');
      await backend.demoSignIn(Role.admin);
      final req = (await backend.watchApprovals().first).firstWhere(
        (a) => a.type == ApprovalType.advance && a.refId == 'ali',
      );
      await backend.decideApproval(req.id, true);
      final approved = (await backend.watchApprovals().first).where(
        (a) => a.type == ApprovalType.advance && a.status == ApprovalStatus.approved && a.refId == 'ali',
      );
      final bills = await backend.watchBills(DateTime(2027), DateTime(2027, 2)).first;
      final rule = (await backend.watchPayRules().first)['ali']!;
      final slip = payslip(
        barberId: 'ali',
        monthBills: bills,
        rule: rule,
        advances: approved.fold(0, (s, a) => s + a.amount),
      );
      expect(slip.advances, 3000);
      await backend.markPayslipPaid('2027-01', slip);
      expect(await backend.watchPaidPayslips('2027-01').first, {'ali'});
    });

    test('partner expenses over the limit need approval', () async {
      await backend.demoSignIn(Role.partner);
      await backend.recordExpense(4500, 'New trimmer');
      final e = await backend.watchExpenses(DateTime(2027), DateTime(2028)).first;
      expect(e.first.pending, isTrue);
      expect((await backend.watchApprovals().first).first.type, ApprovalType.purchase);
    });
  });
}
