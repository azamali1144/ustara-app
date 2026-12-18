import 'models.dart';

/// Stage 2 rules: tiers, referral codes, smart rebooking and payroll.
/// Pure functions, mirrored in functions/src/growth.ts.

enum Tier { member, regular, gold, brass }

/// Tiers by visit count; no points maths.
Tier tierFor(int visits) {
  if (visits >= 25) return Tier.brass;
  if (visits >= 10) return Tier.gold;
  if (visits >= 3) return Tier.regular;
  return Tier.member;
}

/// Visits still needed for the next tier, or null at the top.
int? visitsToNextTier(int visits) {
  for (final t in const [3, 10, 25]) {
    if (visits < t) return t - visits;
  }
  return null;
}

const Map<Tier, List<String>> tierPerksEn = {
  Tier.member: ['Stamp card: 10th cut free'],
  Tier.regular: ['Stamp card', '"Book again" priority slots'],
  Tier.gold: ['Stamp card', 'Priority slots', 'Free hot towel every visit'],
  Tier.brass: ['Stamp card', 'Priority slots', 'Free hot towel', 'Birthday shave on us'],
};

/// Short, readable referral code from the customer's name and id.
String referralCode(String name, String id) {
  final letters = name.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
  final prefix = (letters.isEmpty ? 'USTARA' : letters).padRight(4, 'X').substring(0, 4);
  final digits = id.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) % 9000) + 1000;
  return '$prefix$digits';
}

/// The customer's usual gap between visits in days (median), or null with
/// fewer than 2 visits.
int? usualGapDays(List<DateTime> visits) {
  if (visits.length < 2) return null;
  final sorted = [...visits]..sort();
  final gaps = <int>[for (var i = 1; i < sorted.length; i++) sorted[i].difference(sorted[i - 1]).inDays]..sort();
  final mid = gaps.length ~/ 2;
  return gaps.length.isOdd ? gaps[mid] : ((gaps[mid - 1] + gaps[mid]) / 2).round();
}

enum RebookNudge { none, reminder, missYou }

/// One reminder when the usual gap has passed; a "we miss you" offer only
/// once the gap has passed by 2 weeks.
RebookNudge rebookNudge({required List<DateTime> visits, required DateTime now, bool hasUpcoming = false}) {
  final gap = usualGapDays(visits);
  if (gap == null || hasUpcoming) return RebookNudge.none;
  final last = visits.reduce((a, b) => a.isAfter(b) ? a : b);
  final since = now.difference(last).inDays;
  if (since >= gap + 14) return RebookNudge.missYou;
  if (since >= gap) return RebookNudge.reminder;
  return RebookNudge.none;
}

class PayRule {
  const PayRule({this.monthlySalary = 0, this.commissionPercent = 0});
  final int monthlySalary;

  /// Percent of the barber's service sales (after discounts).
  final int commissionPercent;
}

class Payslip {
  const Payslip({
    required this.barberId,
    required this.cuts,
    required this.sales,
    required this.salary,
    required this.commission,
    required this.tips,
    required this.advances,
  });

  final String barberId;
  final int cuts;
  final int sales;
  final int salary;
  final int commission;
  final int tips;
  final int advances;

  int get net => salary + commission + tips - advances;
}

/// Monthly pay: salary + commission on own bills + all tips - advances.
/// No bill, no commission.
Payslip payslip({
  required String barberId,
  required Iterable<Bill> monthBills,
  required PayRule rule,
  int advances = 0,
}) {
  final mine = monthBills.where((b) => !b.voided && b.barberId == barberId).toList();
  final sales = mine.fold<int>(0, (s, b) => s + b.total);
  return Payslip(
    barberId: barberId,
    cuts: mine.length,
    sales: sales,
    salary: rule.monthlySalary,
    commission: (sales * rule.commissionPercent / 100).round(),
    tips: mine.fold<int>(0, (s, b) => s + b.tip),
    advances: advances,
  );
}

class StockItem {
  const StockItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.reorderAt,
    this.unit = '',
  });
  final String id;
  final String name;
  final int quantity;
  final int reorderAt;
  final String unit;

  bool get isLow => quantity <= reorderAt;

  StockItem withQuantity(int q) =>
      StockItem(id: id, name: name, quantity: q < 0 ? 0 : q, reorderAt: reorderAt, unit: unit);

  factory StockItem.fromMap(String id, Map<String, Object?> m) => StockItem(
    id: id,
    name: (m['name'] as String?) ?? '',
    quantity: (m['quantity'] as num?)?.toInt() ?? 0,
    reorderAt: (m['reorderAt'] as num?)?.toInt() ?? 0,
    unit: (m['unit'] as String?) ?? '',
  );
}
