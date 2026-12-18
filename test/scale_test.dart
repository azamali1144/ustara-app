import 'package:flutter_test/flutter_test.dart';
import 'package:ustara/data/backend.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/domain/billing.dart';
import 'package:ustara/domain/models.dart';
import 'package:ustara/domain/scale.dart';

void main() {
  final now = DateTime(2027, 1, 10, 15, 2);

  group('rules', () {
    const lines = [
      BillLine(serviceId: 'fade', name: 'Fade', price: 1000),
      BillLine(serviceId: 'kids', name: 'Kids', price: 600),
      BillLine(serviceId: 'beard', name: 'Beard', price: 400),
      BillLine(serviceId: 'hot_towel', name: 'Towel', price: 200),
    ];
    final active = Membership(
      customerId: 'c',
      planId: 'monthly',
      status: MembershipStatus.active,
      cutsLeft: 1,
      validUntil: DateTime(2027, 2, 1),
    );

    test('membership covers the dearest cut per cut left, plus beard', () {
      final c = membershipCover(lines, active, now);
      expect((c.covered, c.cutsUsed), (1400, 1));
      expect(membershipCover(lines, active.copyWith(cutsLeft: 0), now).covered, 400);
      expect(membershipCover(lines, active, DateTime(2027, 2, 2)).covered, 0);
      expect(membershipCover(lines, null, now).covered, 0);
    });

    test('deposits after 2 no-shows', () {
      expect(depositRequired(1), isFalse);
      expect(depositRequired(2), isTrue);
    });

    test('group quote gets 10% off from 4 people', () {
      const p = ServicePackage(id: 'g', name: 'G', description: '', pricePerPerson: 2000, minutesPerPerson: 45);
      expect(suggestedQuote(p, 3), 6000);
      expect(suggestedQuote(p, 4), 7200);
    });

    test('footfall gap allows for companions', () {
      expect(footfall(visitors: 40, bills: 32).worthChecking, isFalse); // 40 - 32 - 6 = 2
      expect(footfall(visitors: 50, bills: 32).gap, 10); // 50 - 32 - 8
    });

    test('ask the shop answers from bills', () {
      Bill bill(String barber, String customer, DateTime at, int price) => Bill(
        id: '$barber$customer$at',
        customerId: customer,
        customerName: customer,
        barberId: barber,
        lines: [BillLine(serviceId: 'haircut', name: 'Haircut', price: price)],
        discount: 0,
        method: PaymentMethod.cash,
        createdAt: at,
        createdBy: 'p',
      );
      final stats = shopStats(
        [
          bill('ali', 'a', DateTime(2027, 1, 8, 18), 800), // Friday
          bill('ali', 'a', DateTime(2027, 1, 9, 18), 800),
          bill('bilal', 'b', DateTime(2027, 1, 8, 19), 1000),
          bill('bilal', 'c', DateTime(2027, 1, 4, 12), 800),
        ],
        barberNames: {'ali': 'Ali', 'bilal': 'Bilal'},
      );
      expect(answerFromStats('Which barber has the most repeat customers?', stats), contains('Ali'));
      expect(answerFromStats('Sab se busy din kaun sa tha?', stats), contains('Friday'));
      expect(stats.newCustomers, 3);
      expect(stats.toJson()['sales'], 3400);
    });
  });

  group('demo backend', () {
    late DemoBackend backend;
    setUp(() => backend = DemoBackend(clock: () => now));

    test('membership: request, activate at the counter, cuts covered', () async {
      await backend.demoSignIn(Role.customer);
      await backend.requestMembership('monthly');
      await backend.demoSignIn(Role.partner);
      expect((await backend.watchMembershipRequests().first).single.customerName, 'Hamza');
      await backend.activateMembership('c1', method: PaymentMethod.cash);
      final m = await backend.watchMembership('c1').first;
      expect((m!.status, m.cutsLeft), (MembershipStatus.active, 2));

      final hamza = (await backend.watchBookingsForDay(now).first).firstWhere((b) => b.customerId == 'c1');
      final bill = await backend.completeService(
        bookingId: hamza.id,
        serviceIds: const ['fade', 'beard'],
        method: PaymentMethod.cash,
      );
      expect(bill.total, 0);
      expect(bill.membershipCovered, 1400);
      expect((await backend.watchMembership('c1').first)!.cutsLeft, 1);
      // The membership payment itself is money in, not a cut.
      final s = summarizeDay(await backend.watchBillsForDay(now).first);
      expect(s.byMethod[PaymentMethod.cash], greaterThanOrEqualTo(2500));
    });

    test('two no-shows mean a deposit, taken off the final bill', () async {
      await backend.demoSignIn(Role.customer);
      for (var i = 0; i < 2; i++) {
        final b = await backend.createBooking(serviceIds: const ['haircut'], start: DateTime(2027, 1, 11, 11 + i));
        await backend.demoSignIn(Role.partner);
        await backend.setBookingStatus(b.id, BookingStatus.noShow);
        await backend.demoSignIn(Role.customer);
      }
      final b = await backend.createBooking(serviceIds: const ['haircut'], start: DateTime(2027, 1, 11, 15));
      expect(b.deposit, 300);
      await backend.demoSignIn(Role.partner);
      await backend.markDepositPaid(b.id);
      final bill = await backend.completeService(
        bookingId: b.id,
        serviceIds: const ['haircut'],
        method: PaymentMethod.cash,
      );
      expect(bill.total, 500);
    });

    test('package: request, quote, accept', () async {
      await backend.demoSignIn(Role.customer);
      await backend.requestPackage(packageId: 'groom', date: DateTime(2027, 2, 14), people: 1);
      expect(() => backend.quotePackage('x', 1), throwsA(isA<BackendException>()));
      await backend.demoSignIn(Role.partner);
      final req = (await backend.watchPackageRequests().first).firstWhere((r) => r.customerId == 'c1');
      await backend.quotePackage(req.id, 6000);
      await backend.demoSignIn(Role.customer);
      await backend.answerPackageQuote(req.id, accept: true);
      final mine = await backend.watchPackageRequests().first;
      expect(mine.single.status, PackageRequestStatus.confirmed);
    });

    test('only the owner can ask the shop or add branches', () async {
      await backend.demoSignIn(Role.partner);
      expect(() => backend.askShop('x', language: 'en'), throwsA(isA<BackendException>()));
      await backend.demoSignIn(Role.admin);
      expect(await backend.askShop('Which barber did the most cuts?', language: 'en'), contains('cuts'));
      await backend.addBranch('USTARA DHA');
      expect((await backend.watchBranches().first).length, 2);
    });
  });
}
