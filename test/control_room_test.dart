import 'package:flutter_test/flutter_test.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/domain/control_room.dart';
import 'package:ustara/domain/models.dart';

void main() {
  test('offer maths and codes', () {
    const o = Offer(code: 'EID20', value: 20);
    expect(o.discountOn(1000), 200);
    expect(const Offer(code: 'X', kind: OfferKind.amount, value: 500).discountOn(300), 300);
    expect(cleanOfferCode(' eid-20! '), 'EID20');
    expect(o.copyWith(active: false).usableAt(DateTime(2027)), isFalse);
    expect(const Offer(code: 'X', maxUses: 2, uses: 2).usableAt(DateTime(2027)), isFalse);
  });

  test('calendar link carries the booking time in UTC', () {
    final link = googleCalendarLink(
      title: 'USTARA',
      start: DateTime.utc(2027, 1, 5, 11),
      end: DateTime.utc(2027, 1, 5, 11, 30),
    );
    expect(link.host, 'calendar.google.com');
    expect(link.queryParameters['dates'], '20270105T110000Z/20270105T113000Z');
  });

  test('closed days block bookings', () async {
    final b = DemoBackend();
    await b.demoSignIn(Role.admin);
    final day = DateTime.now().add(const Duration(days: 2));
    String two(int n) => n.toString().padLeft(2, '0');
    await b.saveHolidays(['${day.year}-${two(day.month)}-${two(day.day)}']);
    final s = await b.watchSettings().first;
    expect(s.closedOn(day), isTrue);
    await b.demoSignIn(Role.customer);
    final services = await b.watchServices().first;
    expect(
      () => b.createBooking(serviceIds: [services.first.id], start: DateTime(day.year, day.month, day.day, 15)),
      throwsA(isA<Exception>()),
    );
  });

  test('owner edits services, limits and offers; every change is logged', () async {
    final b = DemoBackend();
    await b.demoSignIn(Role.admin);
    final all = await b.watchAllServices().first;
    final first = all.first;
    await b.saveService(
      Service(
        id: first.id,
        nameEn: first.nameEn,
        nameUr: first.nameUr,
        price: first.price + 100,
        minutes: first.minutes,
        active: false,
      ),
    );
    expect((await b.watchServices().first).any((s) => s.id == first.id), isFalse);
    expect((await b.watchAllServices().first).firstWhere((s) => s.id == first.id).price, first.price + 100);
    await b.saveShopSettings({'openHour': 11, 'partnerDiscountLimit': 500});
    expect((await b.watchSettings().first).partnerDiscountLimit, 500);
    expect(() => b.saveShopSettings({'openHour': 22, 'closeHour': 21}), throwsA(isA<Exception>()));
    await b.saveOffer(const Offer(code: 'eid 20', title: 'Eid', value: 20));
    expect(await b.checkOffer('EID20'), contains('20% off'));
    final log = await b.watchAudit().first;
    expect(log.length, greaterThanOrEqualTo(3));
    final csv = await b.exportCsv(ExportKind.sales, DateTime(2020), DateTime(2100));
    expect(csv.csv, startsWith('\ufeffDate,Customer'));
  });
}
