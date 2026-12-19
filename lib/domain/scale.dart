import 'models.dart';
import 'billing.dart';

/// Stage 3 rules: memberships, deposits, packages, people counting and
/// "Ask the shop" statistics. Pure functions, mirrored in functions/src/scale.ts.

class MembershipPlan {
  const MembershipPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.cutsPerMonth,
    this.unlimitedBeard = true,
  });

  final String id;
  final String name;

  /// Rupees per month.
  final int price;
  final int cutsPerMonth;
  final bool unlimitedBeard;

  factory MembershipPlan.fromMap(String id, Map<String, Object?> m) => MembershipPlan(
    id: id,
    name: (m['name'] as String?) ?? '',
    price: (m['price'] as num?)?.toInt() ?? 0,
    cutsPerMonth: (m['cutsPerMonth'] as num?)?.toInt() ?? 0,
    unlimitedBeard: (m['unlimitedBeard'] as bool?) ?? true,
  );
}

enum MembershipStatus { requested, active, expired }

class Membership {
  const Membership({
    required this.customerId,
    required this.planId,
    required this.status,
    this.cutsLeft = 0,
    this.validUntil,
    this.unlimitedBeard = true,
    this.customerName = '',
  });

  final String customerId;
  final String customerName;
  final String planId;
  final MembershipStatus status;
  final int cutsLeft;
  final DateTime? validUntil;
  final bool unlimitedBeard;

  bool isActiveAt(DateTime now) => status == MembershipStatus.active && validUntil != null && now.isBefore(validUntil!);

  Membership copyWith({MembershipStatus? status, int? cutsLeft, DateTime? validUntil}) => Membership(
    customerId: customerId,
    planId: planId,
    status: status ?? this.status,
    cutsLeft: cutsLeft ?? this.cutsLeft,
    validUntil: validUntil ?? this.validUntil,
    unlimitedBeard: unlimitedBeard,
    customerName: customerName,
  );

  factory Membership.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => Membership(
    customerId: id,
    planId: (m['planId'] as String?) ?? '',
    status: MembershipStatus.values.firstWhere((s) => s.name == m['status'], orElse: () => MembershipStatus.requested),
    cutsLeft: (m['cutsLeft'] as num?)?.toInt() ?? 0,
    validUntil: toDate(m['validUntil']),
    unlimitedBeard: (m['unlimitedBeard'] as bool?) ?? true,
    customerName: (m['customerName'] as String?) ?? '',
  );
}

const haircutServiceIds = {'haircut', 'fade', 'kids'};
const beardServiceIds = {'beard'};

/// What an active membership pays for on a bill: one haircut line per cut
/// left (dearest first) and every beard line when beard is unlimited.
({int covered, int cutsUsed}) membershipCover(List<BillLine> lines, Membership? m, DateTime now) {
  if (m == null || !m.isActiveAt(now)) return (covered: 0, cutsUsed: 0);
  var covered = 0;
  var cutsUsed = 0;
  final cuts = lines.where((l) => haircutServiceIds.contains(l.serviceId)).map((l) => l.price).toList()
    ..sort((a, b) => b.compareTo(a));
  for (final p in cuts) {
    if (cutsUsed >= m.cutsLeft) break;
    covered += p;
    cutsUsed++;
  }
  if (m.unlimitedBeard) {
    covered += lines.where((l) => beardServiceIds.contains(l.serviceId)).fold(0, (s, l) => s + l.price);
  }
  return (covered: covered, cutsUsed: cutsUsed);
}

/// Repeat no-shows pay a small deposit with their next booking.
bool depositRequired(int noShows, {int threshold = 2}) => noShows >= threshold;

enum PackageRequestStatus { requested, quoted, confirmed, declined }

class ServicePackage {
  const ServicePackage({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerPerson,
    required this.minutesPerPerson,
  });

  final String id;
  final String name;
  final String description;
  final int pricePerPerson;
  final int minutesPerPerson;

  factory ServicePackage.fromMap(String id, Map<String, Object?> m) => ServicePackage(
    id: id,
    name: (m['name'] as String?) ?? '',
    description: (m['description'] as String?) ?? '',
    pricePerPerson: (m['pricePerPerson'] as num?)?.toInt() ?? 0,
    minutesPerPerson: (m['minutesPerPerson'] as num?)?.toInt() ?? 60,
  );
}

class PackageRequest {
  const PackageRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.packageId,
    required this.date,
    required this.people,
    this.notes = '',
    this.status = PackageRequestStatus.requested,
    this.quote,
  });

  final String id;
  final String customerId;
  final String customerName;
  final String packageId;
  final DateTime date;
  final int people;
  final String notes;
  final PackageRequestStatus status;
  final int? quote;

  PackageRequest copyWith({PackageRequestStatus? status, int? quote}) => PackageRequest(
    id: id,
    customerId: customerId,
    customerName: customerName,
    packageId: packageId,
    date: date,
    people: people,
    notes: notes,
    status: status ?? this.status,
    quote: quote ?? this.quote,
  );

  factory PackageRequest.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) =>
      PackageRequest(
        id: id,
        customerId: (m['customerId'] as String?) ?? '',
        customerName: (m['customerName'] as String?) ?? '',
        packageId: (m['packageId'] as String?) ?? '',
        date: toDate(m['date']) ?? DateTime.now(),
        people: (m['people'] as num?)?.toInt() ?? 1,
        notes: (m['notes'] as String?) ?? '',
        status: PackageRequestStatus.values.firstWhere(
          (s) => s.name == m['status'],
          orElse: () => PackageRequestStatus.requested,
        ),
        quote: (m['quote'] as num?)?.toInt(),
      );
}

/// Suggested quote: price per person, 10% off for 4 or more people.
int suggestedQuote(ServicePackage p, int people) {
  final base = p.pricePerPerson * people;
  return people >= 4 ? (base * 0.9).round() : base;
}

/// People who came in (door camera) against bills made. A big gap means
/// walk-outs or cuts that were not billed.
class FootfallCheck {
  const FootfallCheck({required this.visitors, required this.bills, required this.expectedCompanions, this.inShop = 0});
  final int visitors;
  final int bills;

  /// Allowance for friends and family who come along but are not served.
  final int expectedCompanions;

  /// Customers in a chair or waiting right now: in, but not billed yet.
  final int inShop;

  int get gap => (visitors - bills - inShop - expectedCompanions).clamp(0, visitors);
  bool get worthChecking => gap >= 5;
}

FootfallCheck footfall({required int visitors, required int bills, int inShop = 0, double companionRate = 0.15}) =>
    FootfallCheck(
      visitors: visitors,
      bills: bills,
      inShop: inShop,
      expectedCompanions: (visitors * companionRate).round(),
    );

class Branch {
  const Branch({required this.id, required this.name, this.address = ''});
  final String id;
  final String name;
  final String address;

  factory Branch.fromMap(String id, Map<String, Object?> m) =>
      Branch(id: id, name: (m['name'] as String?) ?? id, address: (m['address'] as String?) ?? '');
}

const mainBranchId = 'main';

/// Numbers "Ask the shop" answers from. Built from bills, so it works the
/// same in demo mode and on the server.
class ShopStats {
  ShopStats({
    required this.sales,
    required this.cuts,
    required this.byBarber,
    required this.repeatCustomersByBarber,
    required this.salesByWeekday,
    required this.salesByHour,
    required this.newCustomers,
    required this.returningCustomers,
  });

  final int sales;
  final int cuts;
  final Map<String, int> byBarber;
  final Map<String, int> repeatCustomersByBarber;
  final Map<int, int> salesByWeekday;
  final Map<int, int> salesByHour;
  final int newCustomers;
  final int returningCustomers;

  Map<String, Object> toJson() => {
    'sales': sales,
    'cuts': cuts,
    'cutsByBarber': byBarber,
    'repeatCustomersByBarber': repeatCustomersByBarber,
    'salesByWeekday': {for (final e in salesByWeekday.entries) _weekdays[e.key - 1]: e.value},
    'salesByHour': {for (final e in salesByHour.entries) '${e.key}:00': e.value},
    'newCustomers': newCustomers,
    'returningCustomers': returningCustomers,
  };
}

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
String weekdayName(int weekday) => _weekdays[weekday - 1];

/// [bills] in the period; [earlierCustomerIds] who visited before it.
ShopStats shopStats(
  Iterable<Bill> bills, {
  Set<String> earlierCustomerIds = const {},
  Map<String, String> barberNames = const {},
}) {
  final live = bills.where((b) => !b.voided).toList();
  final byBarber = <String, int>{};
  final visitsByBarberCustomer = <String, Map<String, int>>{};
  final byWeekday = <int, int>{};
  final byHour = <int, int>{};
  final seen = <String, int>{};
  for (final b in live) {
    final name = barberNames[b.barberId] ?? b.barberId;
    byBarber[name] = (byBarber[name] ?? 0) + 1;
    visitsByBarberCustomer.putIfAbsent(name, () => {})[b.customerId] =
        (visitsByBarberCustomer[name]![b.customerId] ?? 0) + 1;
    byWeekday[b.createdAt.weekday] = (byWeekday[b.createdAt.weekday] ?? 0) + b.total;
    byHour[b.createdAt.hour] = (byHour[b.createdAt.hour] ?? 0) + b.total;
    seen[b.customerId] = (seen[b.customerId] ?? 0) + 1;
  }
  return ShopStats(
    sales: live.fold(0, (s, b) => s + b.total),
    cuts: live.length,
    byBarber: byBarber,
    repeatCustomersByBarber: {
      for (final e in visitsByBarberCustomer.entries)
        e.key: e.value.entries.where((v) => v.value > 1 || earlierCustomerIds.contains(v.key)).length,
    },
    salesByWeekday: byWeekday,
    salesByHour: byHour,
    newCustomers: seen.keys.where((id) => !earlierCustomerIds.contains(id)).length,
    returningCustomers: seen.keys.where(earlierCustomerIds.contains).length,
  );
}

const _weekdaysUr = ['پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ', 'اتوار'];

/// Offline answers for demo mode and when the AI cannot be reached; the
/// live app asks the AI with the same stats. Understands English, Roman Urdu
/// and Urdu script, and answers in [lang].
String answerFromStats(String question, ShopStats s, {String Function(int)? rs, String lang = 'en'}) {
  final money = rs ?? (int v) => 'Rs $v';
  final ur = lang == 'ur';
  final q = question.toLowerCase();
  bool has(List<String> words) => words.any(q.contains);
  MapEntry<K, int>? top<K>(Map<K, int> m) => m.isEmpty ? null : m.entries.reduce((a, b) => a.value >= b.value ? a : b);
  String day(int d) => ur ? _weekdaysUr[d - 1] : weekdayName(d);
  final none = ur ? 'ابھی کوئی ریکارڈ نہیں۔' : 'No sales yet.';

  String repeat() {
    final t = top(s.repeatCustomersByBarber);
    if (t == null) return ur ? 'ابھی کوئی واپس آنے والا گاہک نہیں۔' : 'No repeat customers yet.';
    return ur
        ? 'سب سے زیادہ واپس آنے والے گاہک ${t.key} کے ہیں: ${t.value}۔'
        : '${t.key} has the most repeat customers: ${t.value}.';
  }

  String busiestDay() {
    final t = top(s.salesByWeekday);
    if (t == null) return none;
    return ur
        ? 'سب سے مصروف دن ${day(t.key)} ہے، ${money(t.value)}۔'
        : 'The busiest day is ${day(t.key)} with ${money(t.value)}.';
  }

  String busiestHour() {
    final t = top(s.salesByHour);
    if (t == null) return none;
    return ur ? 'سب سے زیادہ رش ${t.key} بجے شروع ہوتا ہے۔' : 'The busiest hour starts at ${t.key}:00.';
  }

  String customers() => ur
      ? '${s.newCustomers} نئے اور ${s.returningCustomers} پرانے گاہک۔'
      : '${s.newCustomers} new and ${s.returningCustomers} returning customers.';

  String bestBarber() {
    final t = top(s.byBarber);
    if (t == null) return none;
    return ur ? 'سب سے زیادہ کٹنگ ${t.key} نے کی: ${t.value}۔' : '${t.key} did the most cuts: ${t.value}.';
  }

  if (has(['repeat', 'regular', 'wapas', 'purane', 'واپس', 'پرانے', 'ریگولر', 'کس کے'])) return repeat();
  if (has(['busiest day', 'busy din', 'day', 'din', 'دن'])) return busiestDay();
  if (has(['hour', 'time', 'waqt', 'baje', 'rush', 'وقت', 'بجے', 'رش'])) return busiestHour();
  if (has(['new', 'naye', 'naya', 'نئے', 'نیا'])) return customers();
  if (has(['barber', 'best', 'most cuts', 'sab se', 'zyada', 'حجام', 'باربر', 'سب سے', 'زیادہ'])) return bestBarber();
  if (has(['average', 'avg', 'ausat', 'اوسط'])) {
    final avg = s.cuts == 0 ? 0 : s.sales ~/ s.cuts;
    return ur ? 'ایک گاہک سے اوسطاً ${money(avg)}۔' : 'Average bill: ${money(avg)}.';
  }
  final head = ur
      ? 'پچھلے 30 دن: ${money(s.sales)}، ${s.cuts} کٹنگ۔'
      : 'Last 30 days: ${money(s.sales)} from ${s.cuts} cuts.';
  return [
    head,
    customers(),
    if (s.byBarber.isNotEmpty) bestBarber(),
    if (s.salesByWeekday.isNotEmpty) busiestDay(),
  ].join('\n');
}

/// Everything taken off a bill, in the order the server applies it: discount,
/// free cut, membership, paid deposit, then referral credit.
class BillBreakdown {
  const BillBreakdown({
    required this.subtotal,
    required this.discount,
    required this.freeCut,
    required this.membership,
    required this.membershipCutsUsed,
    required this.deposit,
    required this.credit,
  });
  final int subtotal;
  final int discount;
  final int freeCut;
  final int membership;
  final int membershipCutsUsed;
  final int deposit;
  final int credit;

  int get totalOff => (discount + freeCut + membership + deposit + credit).clamp(0, subtotal);
  int get total => subtotal - totalOff;
}

BillBreakdown billBreakdown({
  required List<BillLine> lines,
  required DateTime now,
  int discount = 0,
  bool useFreeCut = false,
  LoyaltyCard? card,
  Membership? membership,
  int depositPaid = 0,
  bool useCredit = true,
}) {
  final subtotal = lines.fold<int>(0, (s, l) => s + l.price);
  final cover = membershipCover(lines, membership, now);
  // A free cut is not needed when the membership already covers the haircut.
  final redeem = useFreeCut && (card?.freeCuts ?? 0) > 0 && cover.cutsUsed == 0;
  final free = redeem ? freeCutValue(lines, haircutServiceIds) : 0;
  final before = discount + free + cover.covered + depositPaid;
  final left = (subtotal - before).clamp(0, subtotal);
  final credit = useCredit ? (card?.credit ?? 0).clamp(0, left) : 0;
  return BillBreakdown(
    subtotal: subtotal,
    discount: discount,
    freeCut: free,
    membership: cover.covered,
    membershipCutsUsed: cover.cutsUsed,
    deposit: depositPaid,
    credit: credit,
  );
}
