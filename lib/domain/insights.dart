import 'models.dart';
import 'team.dart';

/// A customer as the owner sees them in Insights: who, how to reach them,
/// and when and where they first registered.
class CustomerRecord {
  const CustomerRecord({
    required this.id,
    required this.name,
    required this.phone,
    this.registeredAt,
    this.source = 'app',
  });
  final String id;
  final String name;
  final String phone;
  final DateTime? registeredAt;

  /// 'app' (signed up themselves), 'counter' (added by staff), 'whatsapp'.
  final String source;

  factory CustomerRecord.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) {
    final by = (m['registeredBy'] as String?) ?? 'app';
    return CustomerRecord(
      id: id,
      name: (m['name'] as String?) ?? '',
      phone: (m['phone'] as String?) ?? '',
      registeredAt: toDate(m['registeredAt']),
      source: by == 'app' || by == 'whatsapp' || by == 'web' ? by : 'counter',
    );
  }
}

/// The period the owner is looking at.
enum InsightPeriod { today, week, month, last30 }

(DateTime, DateTime) periodRange(InsightPeriod p, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final end = today.add(const Duration(days: 1));
  return switch (p) {
    InsightPeriod.today => (today, end),
    InsightPeriod.week => (today.subtract(const Duration(days: 6)), end),
    InsightPeriod.month => (DateTime(now.year, now.month), end),
    InsightPeriod.last30 => (today.subtract(const Duration(days: 29)), end),
  };
}

class CountAmount {
  CountAmount([this.count = 0, this.amount = 0]);
  int count;
  int amount;
}

class BarberInsight {
  BarberInsight(this.barberId);
  final String barberId;
  int clients = 0;
  int sales = 0;
  int tips = 0;
  final Map<String, int> services = {};
  final Set<String> customers = {};
  double stars = 0;
  int ratings = 0;

  int get average => clients == 0 ? 0 : sales ~/ clients;
  double? get rating => ratings == 0 ? null : stars / ratings;
  String? get topService => services.isEmpty ? null : services.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

class TopCustomer {
  TopCustomer(this.customerId, this.name);
  final String customerId;
  final String name;
  int visits = 0;
  int spend = 0;
  DateTime? lastVisit;
}

/// Everything on the owner's Insights screen, worked out from the raw
/// records so the demo and the live app show the same numbers.
class ShopInsights {
  ShopInsights._();

  // Money
  int sales = 0;
  int bills = 0;
  int tips = 0;
  int discounts = 0;
  int freeCuts = 0;
  int freeCutValue = 0;
  int membershipCovered = 0;
  int voided = 0;
  int voidedAmount = 0;
  int expenses = 0;
  int get profit => sales - expenses;
  int get averageBill => bills == 0 ? 0 : sales ~/ bills;

  // What was done
  final Map<String, CountAmount> services = {};
  final Map<PaymentMethod, CountAmount> methods = {};
  final Map<String, BarberInsight> barbers = {};
  final List<int> byHour = List.filled(24, 0);
  final List<int> byWeekday = List.filled(7, 0);
  final Map<DateTime, int> byDay = {};

  // People
  final List<CustomerRecord> newCustomers = [];
  int totalCustomers = 0;
  int uniqueClients = 0;
  int returningClients = 0;
  int walkInClients = 0;
  final List<TopCustomer> topCustomers = [];

  /// Regulars (2+ visits in the history window) not seen for 30+ days.
  final List<TopCustomer> missing = [];

  // Bookings
  int bookings = 0;
  int appBookings = 0;
  int webBookings = 0;
  int walkIns = 0;
  int noShows = 0;
  int cancelled = 0;
  int? averageWaitMinutes;

  // Ratings
  int ratings = 0;
  double? averageRating;

  int get serviceCount => services.values.fold(0, (s, c) => s + c.count);
}

ShopInsights buildInsights({
  required DateTime from,
  required DateTime to,
  required DateTime now,
  required Iterable<Bill> history,
  required Iterable<Booking> bookings,
  required Iterable<CustomerRecord> customers,
  Iterable<Expense> expenses = const [],
  Iterable<Review> reviews = const [],
}) {
  final x = ShopInsights._();
  bool inRange(DateTime t) => !t.isBefore(from) && t.isBefore(to);
  final live = history.where((b) => !b.voided);
  final period = history.where((b) => inRange(b.createdAt)).toList();

  // Each customer's visits before this period, to tell new from returning.
  final seenBefore = <String>{
    for (final b in live)
      if (b.createdAt.isBefore(from)) b.customerId,
  };
  final clients = <String>{};
  for (final b in period) {
    if (b.voided) {
      x.voided++;
      x.voidedAmount += b.total;
      continue;
    }
    x.bills++;
    x.sales += b.total;
    x.tips += b.tip;
    x.discounts += b.discount;
    x.membershipCovered += b.membershipCovered;
    if (b.freeCutRedeemed) {
      x.freeCuts++;
      final cut = b.lines.where((l) => const {'haircut', 'fade', 'kids'}.contains(l.serviceId)).firstOrNull;
      x.freeCutValue += cut?.price ?? 0;
    }
    for (final l in b.lines) {
      (x.services[l.serviceId] ??= CountAmount())
        ..count += 1
        ..amount += l.price;
    }
    (x.methods[b.method] ??= CountAmount())
      ..count += 1
      ..amount += b.total;
    if (b.barberId.isNotEmpty) {
      final bi = x.barbers[b.barberId] ??= BarberInsight(b.barberId);
      bi.clients++;
      bi.sales += b.total;
      bi.tips += b.tip;
      bi.customers.add(b.customerId);
      for (final l in b.lines) {
        bi.services[l.serviceId] = (bi.services[l.serviceId] ?? 0) + 1;
      }
    }
    x.byHour[b.createdAt.hour] += b.total;
    x.byWeekday[b.createdAt.weekday - 1] += b.total;
    final day = DateTime(b.createdAt.year, b.createdAt.month, b.createdAt.day);
    x.byDay[day] = (x.byDay[day] ?? 0) + b.total;
    clients.add(b.customerId);
  }
  x.uniqueClients = clients.length;
  x.returningClients = clients.where(seenBefore.contains).length;
  x.walkInClients = clients.where((c) => c.startsWith('walk')).length;

  // Top customers in the period, and regulars who stopped coming.
  final byCustomer = <String, TopCustomer>{};
  for (final b in live) {
    if (b.customerId.startsWith('walk')) continue;
    final t = byCustomer[b.customerId] ??= TopCustomer(b.customerId, b.customerName);
    t.visits++;
    if (inRange(b.createdAt)) t.spend += b.total;
    if (t.lastVisit == null || b.createdAt.isAfter(t.lastVisit!)) t.lastVisit = b.createdAt;
  }
  x.topCustomers.addAll(
    byCustomer.values.where((t) => t.spend > 0).toList()..sort((a, b) => b.spend.compareTo(a.spend)),
  );
  x.missing.addAll(
    byCustomer.values.where((t) => t.visits >= 2 && now.difference(t.lastVisit!).inDays >= 30).toList()
      ..sort((a, b) => a.lastVisit!.compareTo(b.lastVisit!)),
  );

  // Customers registered in the period, newest first.
  x.totalCustomers = customers.length;
  x.newCustomers.addAll(
    customers.where((c) => c.registeredAt != null && inRange(c.registeredAt!)).toList()
      ..sort((a, b) => b.registeredAt!.compareTo(a.registeredAt!)),
  );

  // Bookings and the walk-in queue.
  final waits = <int>[];
  for (final b in bookings.where((b) => inRange(b.start))) {
    x.bookings++;
    if (b.source == BookingSource.app) {
      x.appBookings++;
    } else if (b.source == BookingSource.web) {
      x.webBookings++;
    } else {
      x.walkIns++;
    }
    if (b.status == BookingStatus.noShow) x.noShows++;
    if (b.status == BookingStatus.cancelled) x.cancelled++;
    if (b.queuedAt != null && b.startedAt != null) waits.add(b.startedAt!.difference(b.queuedAt!).inMinutes);
  }
  if (waits.isNotEmpty) x.averageWaitMinutes = waits.reduce((a, b) => a + b) ~/ waits.length;

  x.expenses = expenses.where((e) => inRange(e.createdAt) && !e.pending).fold(0, (s, e) => s + e.amount);

  final rated = reviews.where((r) => inRange(r.createdAt)).toList();
  x.ratings = rated.length;
  if (rated.isNotEmpty) x.averageRating = rated.fold<int>(0, (s, r) => s + r.stars) / rated.length;
  for (final r in rated) {
    if (r.barberId == null) continue;
    final bi = x.barbers[r.barberId!] ??= BarberInsight(r.barberId!);
    bi.stars += r.stars;
    bi.ratings++;
  }
  return x;
}

/// Plain-text list of new customers, for copying into WhatsApp or a sheet.
String newCustomersText(List<CustomerRecord> list, String Function(DateTime) time) => list
    .map((c) => '${c.name}\t${c.phone}\t${c.registeredAt == null ? '' : time(c.registeredAt!)}\t${c.source}')
    .join('\n');
