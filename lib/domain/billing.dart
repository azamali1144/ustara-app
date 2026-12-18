import 'models.dart';

/// Stamp card: every paid visit adds a stamp; reaching the target turns the
/// stamps into one free cut. A visit paid with a free cut earns no stamp.
LoyaltyCard addVisit(LoyaltyCard card, {required int stampsForFreeCut, required bool usedFreeCut}) {
  var stamps = card.stamps;
  var free = card.freeCuts;
  if (usedFreeCut) {
    free = free > 0 ? free - 1 : 0;
  } else {
    stamps += 1;
    if (stamps >= stampsForFreeCut) {
      stamps -= stampsForFreeCut;
      free += 1;
    }
  }
  return card.copyWith(stamps: stamps, freeCuts: free, visits: card.visits + 1);
}

/// A free cut covers the most expensive haircut line on the bill.
int freeCutValue(List<BillLine> lines, Set<String> haircutServiceIds) {
  final cuts = lines.where((l) => haircutServiceIds.contains(l.serviceId)).map((l) => l.price);
  return cuts.isEmpty ? 0 : cuts.reduce((a, b) => a > b ? a : b);
}

/// Cash expected in the drawer at closing: opening float plus every cash bill
/// (and cash tips) that was not voided.
int expectedCash({required int openingCash, required Iterable<Bill> bills}) =>
    openingCash +
    bills.where((b) => !b.voided && b.method == PaymentMethod.cash).fold<int>(0, (sum, b) => sum + b.total + b.tip);

class DaySummary {
  const DaySummary({
    required this.sales,
    required this.cuts,
    required this.byMethod,
    required this.byBarber,
    required this.newCustomers,
    required this.discounts,
  });

  final int sales;
  final int cuts;
  final Map<PaymentMethod, int> byMethod;
  final Map<String, int> byBarber;
  final int newCustomers;
  final int discounts;
}

DaySummary summarizeDay(Iterable<Bill> bills, {Set<String> firstVisitCustomerIds = const {}}) {
  final live = bills.where((b) => !b.voided).toList();
  // Deposits and memberships are money in, but not cuts.
  final services = live.where((b) => b.barberId.isNotEmpty).toList();
  final byMethod = <PaymentMethod, int>{};
  final byBarber = <String, int>{};
  for (final b in live) {
    byMethod[b.method] = (byMethod[b.method] ?? 0) + b.total;
  }
  for (final b in services) {
    byBarber[b.barberId] = (byBarber[b.barberId] ?? 0) + 1;
  }
  return DaySummary(
    sales: live.fold(0, (s, b) => s + b.total),
    cuts: services.length,
    byMethod: byMethod,
    byBarber: byBarber,
    newCustomers: services.map((b) => b.customerId).toSet().intersection(firstVisitCustomerIds).length,
    discounts: services.fold(0, (s, b) => s + b.discount - b.membershipCovered),
  );
}

/// Formats rupees the Pakistani way: 1,20,000.
String formatRs(int amount) {
  final neg = amount < 0;
  var s = amount.abs().toString();
  if (s.length > 3) {
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    s = '${parts.join(',')},$last3';
  }
  return '${neg ? '-' : ''}Rs $s';
}
