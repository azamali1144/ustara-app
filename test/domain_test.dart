import 'package:flutter_test/flutter_test.dart';
import 'package:ustara/domain/billing.dart';
import 'package:ustara/domain/models.dart';
import 'package:ustara/domain/permissions.dart';
import 'package:ustara/domain/scheduling.dart';
import 'package:ustara/domain/voice_action.dart';

const services = [
  Service(id: 'haircut', nameEn: 'Haircut', nameUr: '', price: 800, minutes: 30),
  Service(id: 'fade', nameEn: 'Fade', nameUr: '', price: 1000, minutes: 40),
  Service(id: 'beard', nameEn: 'Beard trim', nameUr: '', price: 400, minutes: 15),
];
final serviceMap = {for (final s in services) s.id: s};
const barbers = [
  Barber(id: 'ali', name: 'Ali', chair: 1),
  Barber(id: 'bilal', name: 'Bilal', chair: 2),
];

Booking booking(String id, String? barber, DateTime start, int minutes,
        {BookingStatus status = BookingStatus.booked, DateTime? queuedAt, DateTime? startedAt}) =>
    Booking(
      id: id,
      customerId: 'c',
      customerName: id,
      serviceIds: const ['haircut'],
      start: start,
      minutes: minutes,
      barberId: barber,
      status: status,
      queuedAt: queuedAt,
      startedAt: startedAt,
    );

void main() {
  final day = DateTime(2027, 1, 10);
  DateTime at(int h, [int m = 0]) => DateTime(2027, 1, 10, h, m);

  group('scheduling', () {
    test('slots skip times when every barber is busy', () {
      final bookings = [booking('a', 'ali', at(10), 30), booking('b', 'bilal', at(10), 30)];
      final slots = freeSlots(
        day: day,
        minutes: 30,
        barbers: barbers,
        bookings: bookings,
        settings: const ShopSettings(),
        now: at(9),
      );
      expect(slots.first, at(10, 30));
      expect(slots.last, at(21, 30));
    });

    test('slots for one barber ignore the other barber being free', () {
      final bookings = [booking('a', 'ali', at(10), 60)];
      final slots = freeSlots(
          day: day, minutes: 30, barbers: barbers, bookings: bookings, settings: const ShopSettings(), now: at(9), barberId: 'ali');
      expect(slots.first, at(11));
    });

    test('past times are not offered', () {
      final slots = freeSlots(day: day, minutes: 30, barbers: barbers, bookings: const [], settings: const ShopSettings(), now: at(15, 5));
      expect(slots.first, at(15, 15));
    });

    test('cancelled bookings free the slot', () {
      final bookings = [booking('a', 'ali', at(10), 30, status: BookingStatus.cancelled)];
      expect(barberFreeAt(barberId: 'ali', start: at(10), minutes: 30, bookings: bookings), isTrue);
    });

    test('fastest barber picks the least loaded free barber', () {
      final bookings = [booking('a', 'ali', at(12), 60)];
      expect(fastestBarber(start: at(10), minutes: 30, barbers: barbers, bookings: bookings), 'bilal');
      expect(fastestBarber(start: at(12), minutes: 30, barbers: barbers, bookings: bookings), 'bilal');
      expect(
        fastestBarber(start: at(12), minutes: 30, barbers: [barbers.first], bookings: bookings),
        isNull,
      );
    });

    test('queue is ordered by join time and wait accounts for chairs', () {
      final now = at(15);
      final q = queueOrder([
        booking('late', null, now, 30, status: BookingStatus.queued, queuedAt: at(14, 50)),
        booking('early', null, now, 20, status: BookingStatus.queued, queuedAt: at(14, 40)),
      ]);
      expect(q.map((b) => b.id), ['early', 'late']);
      final inChair = [
        booking('x', 'ali', at(14, 50), 30, status: BookingStatus.inChair, startedAt: at(14, 50)), // 20 left
        booking('y', 'bilal', at(14, 55), 30, status: BookingStatus.inChair, startedAt: at(14, 55)), // 25 left
      ];
      expect(estimateWaitMinutes(position: 0, queue: q, inChair: inChair, activeChairs: 2, now: now), 20);
      expect(estimateWaitMinutes(position: 1, queue: q, inChair: inChair, activeChairs: 2, now: now), 25);
      expect(estimateWaitMinutes(position: 2, queue: q, inChair: inChair, activeChairs: 2, now: now), 40);
    });
  });

  group('billing', () {
    test('ten stamps become one free cut, and using it earns no stamp', () {
      var card = const LoyaltyCard(customerId: 'c', stamps: 8);
      card = addVisit(card, stampsForFreeCut: 10, usedFreeCut: false);
      expect((card.stamps, card.freeCuts), (9, 0));
      card = addVisit(card, stampsForFreeCut: 10, usedFreeCut: false);
      expect((card.stamps, card.freeCuts), (0, 1));
      card = addVisit(card, stampsForFreeCut: 10, usedFreeCut: true);
      expect((card.stamps, card.freeCuts, card.visits), (0, 0, 3));
    });

    test('free cut covers the dearest haircut line only', () {
      const lines = [
        BillLine(serviceId: 'fade', name: 'Fade', price: 1000),
        BillLine(serviceId: 'beard', name: 'Beard', price: 400),
      ];
      expect(freeCutValue(lines, {'fade', 'haircut'}), 1000);
      expect(freeCutValue(lines.sublist(1), {'fade', 'haircut'}), 0);
    });

    Bill bill(int price, PaymentMethod m, {int discount = 0, int tip = 0, bool voided = false}) => Bill(
          id: '$price$m',
          customerId: 'c',
          customerName: 'c',
          barberId: 'ali',
          lines: [BillLine(serviceId: 'haircut', name: 'Haircut', price: price)],
          discount: discount,
          method: m,
          createdAt: at(12),
          createdBy: 'p',
          tip: tip,
          voided: voided,
        );

    test('expected cash counts only live cash bills and cash tips', () {
      final bills = [
        bill(800, PaymentMethod.cash, tip: 100),
        bill(1000, PaymentMethod.cash, discount: 200),
        bill(1000, PaymentMethod.jazzCash),
        bill(500, PaymentMethod.cash, voided: true),
      ];
      expect(expectedCash(openingCash: 5000, bills: bills), 5000 + 900 + 800);
    });

    test('day summary splits by method and barber', () {
      final s = summarizeDay([bill(800, PaymentMethod.cash), bill(1000, PaymentMethod.raast, discount: 100)]);
      expect(s.sales, 1700);
      expect(s.cuts, 2);
      expect(s.byMethod[PaymentMethod.raast], 900);
      expect(s.byBarber['ali'], 2);
      expect(s.discounts, 100);
    });

    test('rupees use the Pakistani grouping', () {
      expect(formatRs(950), 'Rs 950');
      expect(formatRs(27400), 'Rs 27,400');
      expect(formatRs(120000), 'Rs 1,20,000');
      expect(formatRs(6650000), 'Rs 66,50,000');
      expect(formatRs(-500), '-Rs 500');
    });
  });

  group('permissions', () {
    const s = ShopSettings();
    test('discount limits follow the role table', () {
      expect(checkDiscount(Role.partner, 300, s), DiscountDecision.allowed);
      expect(checkDiscount(Role.partner, 301, s), DiscountDecision.needsApproval);
      expect(checkDiscount(Role.barber, 50, s), DiscountDecision.notAllowed);
      expect(checkDiscount(Role.admin, 5000, s), DiscountDecision.allowed);
    });

    test('barbers cannot see phones or approve; partner cannot change prices', () {
      expect(can(Role.barber, Permission.seeCustomerPhones), isFalse);
      expect(can(Role.partner, Permission.approveRequests), isFalse);
      expect(can(Role.partner, Permission.editPricesAndRules), isFalse);
      expect(can(Role.admin, Permission.editPricesAndRules), isTrue);
    });

    test('barber may cancel own bill only within 10 minutes', () {
      final b = Bill(
        id: 'x',
        customerId: 'c',
        customerName: 'c',
        barberId: 'ali',
        lines: const [],
        discount: 0,
        method: PaymentMethod.cash,
        createdAt: at(12),
        createdBy: 'b',
      );
      expect(barberCanEditBill(bill: b, barberId: 'ali', now: at(12, 9), s: s), isTrue);
      expect(barberCanEditBill(bill: b, barberId: 'ali', now: at(12, 10), s: s), isFalse);
      expect(barberCanEditBill(bill: b, barberId: 'bilal', now: at(12, 1), s: s), isFalse);
    });
  });

  group('offline voice parser', () {
    VoiceAction parse(String t) => parseVoiceText(t, services: services, barbers: barbers);

    test('completes a service with amount and method', () {
      final a = parse('Bilal bhai ka fade aur beard ho gaya, 1,200 JazzCash diye');
      expect(a.intent, VoiceIntent.completeService);
      expect(a.customerName, 'Bilal');
      expect(a.serviceIds, ['fade', 'beard']);
      expect(a.amount, 1200);
      expect(a.method, PaymentMethod.jazzCash);
    });

    test('recognises the other staff phrases from the plan', () {
      expect(parse('Next customer kaun hai?').intent, VoiceIntent.nextClient);
      expect(parse('Usman ka haircut start').intent, VoiceIntent.startService);
      expect(parse('Usman ka haircut start').customerName, 'Usman');
      expect(parse('Kal 3 baje chutti chahiye').intent, VoiceIntent.requestLeave);
      expect(parse('Blades khatam hone wali hain').item, 'Blades');
      expect(parse('Aaj meri kamai kitni hui?').intent, VoiceIntent.myEarnings);
      expect(parse('500 rupay ki chai aur safai ka kharcha').intent, VoiceIntent.recordExpense);
      expect(parse('Hamza ka 6 baje ka booking Ali ke paas shift karo').toBarberName, 'Ali');
      expect(parse('mausam acha hai').intent, VoiceIntent.unknown);
    });

    test('roles limit which intents are allowed', () {
      expect(roleMayUse(Role.barber, VoiceIntent.recordExpense), isFalse);
      expect(roleMayUse(Role.partner, VoiceIntent.recordExpense), isTrue);
      expect(roleMayUse(Role.customer, VoiceIntent.completeService), isFalse);
    });
  });
}
