import 'package:flutter_test/flutter_test.dart';
import 'package:ustara/domain/growth.dart';
import 'package:ustara/domain/models.dart';

void main() {
  test('tiers by visits', () {
    expect(tierFor(0), Tier.member);
    expect(tierFor(3), Tier.regular);
    expect(tierFor(10), Tier.gold);
    expect(tierFor(25), Tier.brass);
    expect(visitsToNextTier(8), 2);
    expect(visitsToNextTier(30), isNull);
  });

  test('referral codes are stable and readable', () {
    expect(referralCode('Hamza', 'c1'), referralCode('Hamza', 'c1'));
    expect(referralCode('Hamza', 'c1'), matches(RegExp(r'^HAMZ\d{4}$')));
    expect(referralCode('', 'x'), startsWith('USTA'));
    expect(referralCode('Al', 'x'), startsWith('ALXX'));
  });

  test('usual gap is the median and drives one nudge', () {
    final visits = [DateTime(2027, 1, 1), DateTime(2027, 1, 25), DateTime(2027, 2, 18), DateTime(2027, 3, 30)];
    expect(usualGapDays(visits), 24);
    expect(rebookNudge(visits: visits, now: DateTime(2027, 4, 20)), RebookNudge.none);
    expect(rebookNudge(visits: visits, now: DateTime(2027, 4, 24)), RebookNudge.reminder);
    expect(rebookNudge(visits: visits, now: DateTime(2027, 5, 8)), RebookNudge.missYou);
    expect(rebookNudge(visits: visits, now: DateTime(2027, 5, 8), hasUpcoming: true), RebookNudge.none);
    expect(usualGapDays([DateTime(2027)]), isNull);
  });

  test('payslip: salary + commission on own live bills + tips - advances', () {
    Bill bill(String barber, int price, {int tip = 0, bool voided = false}) => Bill(
      id: '$barber$price$tip$voided',
      customerId: 'c',
      customerName: 'c',
      barberId: barber,
      lines: [BillLine(serviceId: 'haircut', name: 'Haircut', price: price)],
      discount: 0,
      method: PaymentMethod.cash,
      createdAt: DateTime(2027, 1, 5),
      createdBy: 'p',
      tip: tip,
      voided: voided,
    );
    final p = payslip(
      barberId: 'ali',
      monthBills: [bill('ali', 1000, tip: 100), bill('ali', 800), bill('ali', 500, voided: true), bill('bilal', 900)],
      rule: const PayRule(monthlySalary: 25000, commissionPercent: 30),
      advances: 5000,
    );
    expect((p.cuts, p.sales, p.commission, p.tips), (2, 1800, 540, 100));
    expect(p.net, 25000 + 540 + 100 - 5000);
  });

  test('stock low flag', () {
    const s = StockItem(id: 'b', name: 'Blades', quantity: 20, reorderAt: 20);
    expect(s.isLow, isTrue);
    expect(s.withQuantity(-3).quantity, 0);
  });
}
