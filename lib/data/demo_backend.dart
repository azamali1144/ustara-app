import 'dart:async';

import 'package:uuid/uuid.dart';

import '../domain/billing.dart';
import '../domain/growth.dart';
import '../domain/models.dart';
import '../domain/permissions.dart';
import '../domain/scale.dart';
import '../domain/scheduling.dart';
import '../domain/voice_action.dart';
import 'backend.dart';

/// In-memory backend with sample data so the whole app can be tried on a
/// phone before the Firebase project exists. Nothing leaves the device.
class DemoBackend implements Backend {
  DemoBackend({DateTime Function()? clock}) : _now = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _now;
  final _uuid = const Uuid();
  final _changes = StreamController<void>.broadcast();

  AppUser? _session;
  final Map<String, AppUser> _users = {};
  final List<Service> _services = [];
  final List<Barber> _barbers = [];
  final Map<String, Booking> _bookings = {};
  final Map<String, Bill> _bills = {};
  final Map<String, LoyaltyCard> _loyalty = {};
  final Map<String, CashSession> _cash = {};
  final Map<String, ApprovalRequest> _approvals = {};
  final List<ShopAlert> _alerts = [];
  ShopSettings _settings = const ShopSettings();
  final Map<String, StockItem> _stock = {};
  final List<Expense> _expenses = [];
  final Map<String, PayRule> _payRules = {};
  final Set<String> _paid = {};
  final Map<String, ChatHandover> _handovers = {};
  final List<MembershipPlan> _plans = [];
  final Map<String, Membership> _memberships = {};
  final List<ServicePackage> _packages = [];
  final Map<String, PackageRequest> _packageRequests = {};
  final Map<String, int> _footfall = {};
  final List<Branch> _branches = [const Branch(id: mainBranchId, name: 'USTARA B1')];

  @override
  bool get isDemo => true;

  void _emit() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  Map<String, Service> get _serviceMap => {for (final s in _services) s.id: s};

  void _seed() {
    _services.addAll(const [
      Service(id: 'haircut', nameEn: 'Haircut', nameUr: 'ہیئر کٹ', price: 800, minutes: 30),
      Service(id: 'fade', nameEn: 'Fade', nameUr: 'فیڈ', price: 1000, minutes: 40),
      Service(id: 'beard', nameEn: 'Beard trim', nameUr: 'داڑھی', price: 400, minutes: 15),
      Service(id: 'shave', nameEn: 'Straight-razor shave', nameUr: 'شیو', price: 500, minutes: 20),
      Service(id: 'kids', nameEn: 'Kids cut', nameUr: 'بچوں کا کٹ', price: 600, minutes: 25),
      Service(id: 'hot_towel', nameEn: 'Hot towel', nameUr: 'گرم تولیہ', price: 200, minutes: 10),
    ]);
    _barbers.addAll(const [
      Barber(id: 'ali', name: 'Ali', chair: 1, rating: 4.9),
      Barber(id: 'bilal', name: 'Bilal', chair: 2, rating: 4.7),
      Barber(id: 'usman', name: 'Usman', chair: 3, rating: 4.8),
    ]);
    const users = [
      AppUser(id: 'c1', name: 'Hamza', phone: '+923001234567', role: Role.customer),
      AppUser(id: 'b-ali', name: 'Ali', phone: '+923001111111', role: Role.barber, barberId: 'ali', language: 'ur'),
      AppUser(id: 'p1', name: 'Partner', phone: '+923002222222', role: Role.partner),
      AppUser(id: 'a1', name: 'Muhammad Azam', phone: '+923003333333', role: Role.admin),
    ];
    for (final u in users) {
      _users[u.id] = u;
    }

    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    var n = 0;
    void book(
      String customer,
      String barber,
      List<String> services,
      DateTime start,
      BookingStatus status, {
      String customerId = '',
      BookingSource source = BookingSource.app,
    }) {
      final id = 'bk${n++}';
      _bookings[id] = Booking(
        id: id,
        customerId: customerId.isEmpty ? 'walk-$id' : customerId,
        customerName: customer,
        serviceIds: services,
        start: start,
        minutes: totalMinutes(services, _serviceMap),
        barberId: barber,
        status: status,
        source: source,
        queuedAt: status == BookingStatus.queued ? start : null,
        startedAt: status == BookingStatus.inChair ? now.subtract(const Duration(minutes: 10)) : null,
      );
    }

    // Past visits for the demo customer so "Book again" and stamps have data.
    for (var i = 1; i <= 6; i++) {
      final d = today.subtract(Duration(days: 24 * i));
      final id = 'past$i';
      _bookings[id] = Booking(
        id: id,
        customerId: 'c1',
        customerName: 'Hamza',
        serviceIds: const ['fade', 'beard'],
        start: d.add(const Duration(hours: 18)),
        minutes: 55,
        barberId: 'ali',
        status: BookingStatus.done,
      );
      _bills['pb$i'] = Bill(
        id: 'pb$i',
        bookingId: id,
        customerId: 'c1',
        customerName: 'Hamza',
        barberId: 'ali',
        lines: const [
          BillLine(serviceId: 'fade', name: 'Fade', price: 1000),
          BillLine(serviceId: 'beard', name: 'Beard trim', price: 400),
        ],
        discount: 0,
        method: PaymentMethod.cash,
        createdAt: d.add(const Duration(hours: 19)),
        createdBy: 'b-ali',
      );
    }
    _loyalty['c1'] = const LoyaltyCard(customerId: 'c1', stamps: 6, visits: 6);

    // Today's floor: a few done, one in each chair, bookings and a queue.
    final doneAt = now.subtract(const Duration(hours: 2));
    book('Saad', 'ali', ['haircut'], doneAt, BookingStatus.done);
    book('Faisal', 'bilal', ['fade', 'beard'], doneAt, BookingStatus.done);
    book('Kamran', 'usman', ['shave'], doneAt, BookingStatus.done);
    var b = 0;
    for (final e in _bookings.values.where((x) => x.status == BookingStatus.done && x.start == doneAt).toList()) {
      final lines = e.serviceIds
          .map((s) => BillLine(serviceId: s, name: _serviceMap[s]!.nameEn, price: _serviceMap[s]!.price))
          .toList();
      final billId = 'tb${b++}';
      _bills[billId] = Bill(
        id: billId,
        bookingId: e.id,
        customerId: e.customerId,
        customerName: e.customerName,
        barberId: e.barberId!,
        lines: lines,
        discount: 0,
        method: b == 2 ? PaymentMethod.jazzCash : PaymentMethod.cash,
        createdAt: doneAt.add(const Duration(minutes: 40)),
        createdBy: 'p1',
      );
    }
    book('Bilal Ahmed', 'ali', ['fade', 'beard'], now.subtract(const Duration(minutes: 10)), BookingStatus.inChair);
    book('Zain', 'bilal', ['haircut'], now.subtract(const Duration(minutes: 10)), BookingStatus.inChair);
    book('Hamza', 'ali', ['fade'], _roundUp(now.add(const Duration(hours: 2))), BookingStatus.booked, customerId: 'c1');
    book(
      'Usama',
      'usman',
      ['haircut', 'hot_towel'],
      _roundUp(now.add(const Duration(minutes: 45))),
      BookingStatus.booked,
    );
    book(
      'Ahmed',
      'ali',
      ['beard'],
      now.subtract(const Duration(minutes: 5)),
      BookingStatus.queued,
      source: BookingSource.walkIn,
    );
    _bookings.values
        .where((x) => x.status == BookingStatus.queued)
        .forEach(
          (x) => _bookings[x.id] = Booking(
            id: x.id,
            customerId: x.customerId,
            customerName: x.customerName,
            serviceIds: x.serviceIds,
            start: x.start,
            minutes: x.minutes,
            status: x.status,
            source: x.source,
            queuedAt: x.queuedAt,
          ),
        );

    _cash[dayKey(now)] = const CashSession(day: '', openingCash: 5000);
    _approvals['ap1'] = ApprovalRequest(
      id: 'ap1',
      type: ApprovalType.advance,
      summary: 'Bilal: advance Rs 8,000',
      requestedBy: 'Partner',
      createdAt: now.subtract(const Duration(hours: 1)),
      amount: 8000,
      reason: 'Family wedding',
    );
    for (final (id, name, q, r, unit) in [
      ('blades', 'Blades', 18, 20, 'pcs'),
      ('foam', 'Shaving foam', 6, 3, 'cans'),
      ('neck', 'Neck strips', 300, 100, 'pcs'),
      ('towels', 'Towels', 30, 20, 'pcs'),
    ]) {
      _stock[id] = StockItem(id: id, name: name, quantity: q, reorderAt: r, unit: unit);
    }
    _plans.addAll(const [
      MembershipPlan(id: 'monthly', name: 'USTARA Monthly', price: 2500, cutsPerMonth: 2),
      MembershipPlan(id: 'monthly_plus', name: 'USTARA Monthly Plus', price: 4500, cutsPerMonth: 4),
    ]);
    _packages.addAll(const [
      ServicePackage(
        id: 'groom',
        name: 'Groom package',
        description: 'Haircut, straight-razor shave, facial, hot towel, styling',
        pricePerPerson: 6000,
        minutesPerPerson: 90,
      ),
      ServicePackage(
        id: 'groom_squad',
        name: 'Groom squad',
        description: 'Haircut and beard styling for the groom\'s brothers and friends',
        pricePerPerson: 2000,
        minutesPerPerson: 45,
      ),
    ]);
    _packageRequests['pr1'] = PackageRequest(
      id: 'pr1',
      customerId: 'c9',
      customerName: 'Rizwan',
      packageId: 'groom_squad',
      date: today.add(const Duration(days: 20)),
      people: 4,
      notes: 'Mehndi evening, need to finish by 6 pm',
    );
    _footfall[dayKey(now)] = 9;
    _payRules['ali'] = const PayRule(monthlySalary: 25000, commissionPercent: 30);
    _payRules['bilal'] = const PayRule(monthlySalary: 22000, commissionPercent: 30);
    _payRules['usman'] = const PayRule(monthlySalary: 20000, commissionPercent: 25);
    _expenses.add(
      Expense(id: 'e1', amount: 500, note: 'Tea and cleaning', createdAt: now.subtract(const Duration(hours: 3))),
    );
    _handovers['h1'] = ChatHandover(
      id: 'h1',
      customerName: 'Rizwan',
      lastMessage: 'Groom package for 12 March, 4 people. Price kya hogi?',
      createdAt: now.subtract(const Duration(minutes: 20)),
    );
    _alerts.add(
      ShopAlert(
        id: 'al1',
        kind: AlertKind.lowRating,
        message: '2 stars from Kamran: "Waited 25 minutes past my booking"',
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
    );
  }

  static DateTime _roundUp(DateTime t) {
    final m = (t.minute ~/ 15 + 1) * 15;
    return DateTime(t.year, t.month, t.day, t.hour).add(Duration(minutes: m));
  }

  AppUser get _me => _session ?? (throw BackendException('Please sign in'));

  void _require(bool ok) {
    if (!ok) throw BackendException('Your role cannot do this');
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  // Session ------------------------------------------------------------------
  @override
  Stream<AppUser?> watchSession() => _watch(() => _session);

  @override
  Future<void> requestOtp(String phone) async {}

  @override
  Future<void> verifyOtp(String code, {String? name}) async => demoSignIn(Role.customer);

  @override
  Future<void> demoSignIn(Role role) async {
    _session = _users.values.firstWhere((u) => u.role == role);
    _emit();
  }

  @override
  Future<void> signOut() async {
    _session = null;
    _emit();
  }

  @override
  Future<void> updateProfile({String? name, String? language, bool? promotionsOptIn}) async {
    final u = _me.copyWith(name: name, language: language, promotionsOptIn: promotionsOptIn);
    _users[u.id] = u;
    _session = u;
    _emit();
  }

  // Catalogue ----------------------------------------------------------------
  @override
  Stream<List<Service>> watchServices() => _watch(() => List.unmodifiable(_services));

  @override
  Stream<List<Barber>> watchBarbers() => _watch(() => List.unmodifiable(_barbers));

  @override
  Stream<ShopSettings> watchSettings() => _watch(() => _settings);

  @override
  Future<void> setBarberBreak(String barberId, bool onBreak) async {
    final i = _barbers.indexWhere((b) => b.id == barberId);
    _barbers[i] = _barbers[i].copyWith(onBreak: onBreak);
    _emit();
  }

  // Bookings -----------------------------------------------------------------
  @override
  Stream<List<Booking>> watchBookingsForDay(DateTime day) => _watch(
    () => _bookings.values.where((b) => _sameDay(b.start, day)).toList()..sort((a, b) => a.start.compareTo(b.start)),
  );

  @override
  Stream<List<Booking>> watchCustomerBookings(String customerId) => _watch(
    () =>
        _bookings.values.where((b) => b.customerId == customerId).toList()..sort((a, b) => b.start.compareTo(a.start)),
  );

  @override
  Future<Booking> createBooking({
    required List<String> serviceIds,
    required DateTime start,
    String? barberId,
    String? forFamilyMember,
    String notes = '',
  }) async {
    final me = _me;
    _require(me.role == Role.customer || can(me.role, Permission.manageAllBookings));
    final minutes = totalMinutes(serviceIds, _serviceMap);
    final dayBookings = _bookings.values.where((b) => _sameDay(b.start, start)).toList();
    final chosen = barberId ?? fastestBarber(start: start, minutes: minutes, barbers: _barbers, bookings: dayBookings);
    if (chosen == null || !barberFreeAt(barberId: chosen, start: start, minutes: minutes, bookings: dayBookings)) {
      throw BackendException('That time was just taken. Please pick another slot.');
    }
    final b = Booking(
      id: _uuid.v4(),
      customerId: me.id,
      customerName: forFamilyMember == null ? me.name : '$forFamilyMember (${me.name})',
      serviceIds: serviceIds,
      start: start,
      minutes: minutes,
      barberId: chosen,
      notes: notes,
      forFamilyMember: forFamilyMember,
      deposit: depositRequired(me.noShows, threshold: _settings.noShowsForDeposit) ? _settings.depositAmount : 0,
    );
    _bookings[b.id] = b;
    _emit();
    return b;
  }

  @override
  Future<Booking> joinQueue({
    required List<String> serviceIds,
    String? barberId,
    String? customerName,
    String? customerPhone,
  }) async {
    final me = _me;
    final atCounter = customerName != null;
    if (atCounter) _require(can(me.role, Permission.manageAllBookings) || me.role == Role.barber);
    final now = _now();
    var customerId = me.id;
    if (atCounter) {
      final existing = _users.values.where((u) => u.phone == customerPhone).firstOrNull;
      customerId = existing?.id ?? _uuid.v4();
      if (existing == null) {
        _users[customerId] = AppUser(
          id: customerId,
          name: customerName,
          phone: customerPhone ?? '',
          role: Role.customer,
        );
      }
    }
    final b = Booking(
      id: _uuid.v4(),
      customerId: customerId,
      customerName: customerName ?? me.name,
      serviceIds: serviceIds,
      start: now,
      minutes: totalMinutes(serviceIds, _serviceMap),
      barberId: barberId,
      status: BookingStatus.queued,
      source: atCounter ? BookingSource.counter : BookingSource.walkIn,
      queuedAt: now,
    );
    _bookings[b.id] = b;
    _emit();
    return b;
  }

  @override
  Future<void> setBookingStatus(String bookingId, BookingStatus status) async {
    final me = _me;
    final b = _bookings[bookingId] ?? (throw BackendException('Booking not found'));
    if (me.role == Role.customer) {
      _require(b.customerId == me.id && status == BookingStatus.cancelled);
      if (b.start.difference(_now()).inHours < _settings.cancelCutoffHours && b.status == BookingStatus.booked) {
        throw BackendException('Bookings can be cancelled up to ${_settings.cancelCutoffHours} hours before.');
      }
    } else if (me.role == Role.barber) {
      _require(b.barberId == me.barberId || b.barberId == null);
    }
    if (status == BookingStatus.noShow && _users[b.customerId] != null) {
      final u = _users[b.customerId]!;
      _users[u.id] = AppUser.fromMap(u.id, {...u.toMap(), 'noShows': u.noShows + 1, 'referralCode': u.referralCode});
    }
    _bookings[bookingId] = b.copyWith(
      status: status,
      startedAt: status == BookingStatus.inChair ? _now() : null,
      barberId: status == BookingStatus.inChair && b.barberId == null ? me.barberId : null,
    );
    _emit();
  }

  @override
  Future<void> moveBooking(String bookingId, String barberId) async {
    _require(can(_me.role, Permission.manageAllBookings));
    _bookings[bookingId] = _bookings[bookingId]!.copyWith(barberId: barberId);
    _emit();
  }

  // Billing ------------------------------------------------------------------
  @override
  Stream<List<Bill>> watchBillsForDay(DateTime day) => _watch(
    () =>
        _bills.values.where((b) => _sameDay(b.createdAt, day)).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Stream<List<Bill>> watchCustomerBills(String customerId) => _watch(
    () =>
        _bills.values.where((b) => b.customerId == customerId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Stream<List<Bill>> watchBills(DateTime from, DateTime to, {String? barberId}) => _watch(
    () =>
        _bills.values
            .where(
              (b) =>
                  !b.createdAt.isBefore(from) &&
                  b.createdAt.isBefore(to) &&
                  (barberId == null || b.barberId == barberId),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Future<Bill> completeService({
    required String bookingId,
    required List<String> serviceIds,
    required PaymentMethod method,
    int discount = 0,
    int tip = 0,
    bool useFreeCut = false,
    bool useCredit = true,
    String discountReason = '',
  }) async {
    final me = _me;
    _require(can(me.role, Permission.completeService));
    final booking = _bookings[bookingId] ?? (throw BackendException('Booking not found'));
    if (me.role == Role.barber) _require(booking.barberId == me.barberId || booking.barberId == null);
    final decision = checkDiscount(me.role, discount, _settings);
    if (decision == DiscountDecision.notAllowed) {
      throw BackendException('Only the partner or owner can give a discount');
    }
    final lines = serviceIds
        .map((s) => _serviceMap[s])
        .whereType<Service>()
        .map((s) => BillLine(serviceId: s.id, name: s.nameEn, price: s.price))
        .toList();
    var card = _loyalty[booking.customerId] ?? LoyaltyCard(customerId: booking.customerId);
    final redeem = useFreeCut && card.freeCuts > 0;
    final freeValue = redeem ? freeCutValue(lines, {'haircut', 'fade', 'kids'}) : 0;
    final subtotal = lines.fold<int>(0, (s, l) => s + l.price);
    final membership = _memberships[booking.customerId];
    final cover = membershipCover(lines, membership, _now());
    final depositCredit = booking.depositPaid ? booking.deposit : 0;
    final before = discount + freeValue + cover.covered + depositCredit;
    final int creditUsed = useCredit ? card.credit.clamp(0, (subtotal - before).clamp(0, subtotal)).toInt() : 0;
    if (cover.cutsUsed > 0) {
      _memberships[booking.customerId] = membership!.copyWith(cutsLeft: membership.cutsLeft - cover.cutsUsed);
    }
    final bill = Bill(
      id: _uuid.v4(),
      bookingId: bookingId,
      customerId: booking.customerId,
      customerName: booking.customerName,
      barberId: booking.barberId ?? me.barberId ?? '',
      lines: lines,
      discount: before + creditUsed,
      method: method,
      membershipCovered: cover.covered,
      createdAt: _now(),
      createdBy: me.id,
      tip: tip,
      freeCutRedeemed: redeem,
    );
    _bills[bill.id] = bill;
    _bookings[bookingId] = booking.copyWith(status: BookingStatus.done);
    card = addVisit(
      card.copyWith(credit: card.credit - creditUsed),
      stampsForFreeCut: _settings.stampsForFreeCut,
      usedFreeCut: redeem,
    );
    _loyalty[booking.customerId] = card;
    if (decision == DiscountDecision.needsApproval) {
      _addApproval(
        ApprovalRequest(
          id: _uuid.v4(),
          type: ApprovalType.discount,
          summary: '${me.name}: ${formatRs(discount)} discount for ${booking.customerName}',
          requestedBy: me.name,
          createdAt: _now(),
          amount: discount,
          reason: discountReason,
          refId: bill.id,
        ),
      );
      _alert(
        AlertKind.discountOverLimit,
        '${me.name} gave ${formatRs(discount)} off (limit ${formatRs(_settings.partnerDiscountLimit)})',
      );
    }
    _emit();
    return bill;
  }

  @override
  Future<void> voidBill(String billId, String reason) async {
    final me = _me;
    final bill = _bills[billId] ?? (throw BackendException('Bill not found'));
    if (me.role == Role.admin) {
      _bills[billId] = Bill.fromMap(billId, {...bill.toMap(), 'voided': true}, (o) => o as DateTime?);
      _alert(
        AlertKind.billDeleted,
        'Bill for ${bill.customerName} (${formatRs(bill.total)}) deleted by ${me.name}: $reason',
      );
    } else if (me.role == Role.barber &&
        barberCanEditBill(bill: bill, barberId: me.barberId ?? '', now: _now(), s: _settings)) {
      _bills[billId] = Bill.fromMap(billId, {...bill.toMap(), 'voided': true}, (o) => o as DateTime?);
      _alert(AlertKind.billDeleted, '${me.name} cancelled own bill for ${bill.customerName}: $reason');
    } else {
      _require(me.role != Role.customer);
      _addApproval(
        ApprovalRequest(
          id: _uuid.v4(),
          type: ApprovalType.deleteBill,
          summary: '${me.name} asks to delete bill for ${bill.customerName} (${formatRs(bill.total)})',
          requestedBy: me.name,
          createdAt: _now(),
          amount: bill.total,
          reason: reason,
          refId: billId,
        ),
      );
    }
    _emit();
  }

  @override
  Stream<LoyaltyCard> watchLoyalty(String customerId) =>
      _watch(() => _loyalty[customerId] ?? LoyaltyCard(customerId: customerId));

  @override
  Future<void> rateVisit(String bookingId, int stars, String comment) async {
    if (stars <= 2) {
      _alert(AlertKind.lowRating, '$stars stars from ${_me.name}${comment.isEmpty ? '' : ': "$comment"'}');
      _emit();
    }
  }

  // Cash drawer --------------------------------------------------------------
  @override
  Stream<CashSession?> watchCashSession(DateTime day) => _watch(() {
    final s = _cash[dayKey(day)];
    return s == null
        ? null
        : CashSession(
            day: dayKey(day),
            openingCash: s.openingCash,
            countedCash: s.countedCash,
            expectedCash:
                s.expectedCash ??
                expectedCash(openingCash: s.openingCash, bills: _bills.values.where((b) => _sameDay(b.createdAt, day))),
            closedAt: s.closedAt,
            closedBy: s.closedBy,
            photoPath: s.photoPath,
          );
  });

  @override
  Future<void> openDrawer(int openingCash) async {
    _require(can(_me.role, Permission.cashDrawer) || _me.role == Role.admin);
    _cash[dayKey(_now())] = CashSession(day: dayKey(_now()), openingCash: openingCash);
    _emit();
  }

  @override
  Future<CashSession> closeDrawer(int countedCash, {String? photoPath}) async {
    _require(can(_me.role, Permission.cashDrawer) || _me.role == Role.admin);
    final now = _now();
    final open = _cash[dayKey(now)] ?? (throw BackendException('Open the drawer first'));
    final expected = expectedCash(
      openingCash: open.openingCash,
      bills: _bills.values.where((b) => _sameDay(b.createdAt, now)),
    );
    final closed = CashSession(
      day: dayKey(now),
      openingCash: open.openingCash,
      countedCash: countedCash,
      expectedCash: expected,
      closedAt: now,
      closedBy: _me.name,
      photoPath: photoPath,
    );
    _cash[dayKey(now)] = closed;
    if ((closed.difference ?? 0).abs() > _settings.cashDifferenceAlert) {
      _alert(
        AlertKind.cashDifference,
        'Cash ${closed.difference! < 0 ? 'short' : 'over'} by ${formatRs(closed.difference!.abs())} at closing',
      );
    }
    _emit();
    return closed;
  }

  // Approvals and alerts -----------------------------------------------------
  @override
  Stream<List<ApprovalRequest>> watchApprovals() =>
      _watch(() => _approvals.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Future<void> decideApproval(String id, bool approve) async {
    _require(can(_me.role, Permission.approveRequests));
    final a = _approvals[id]!;
    _approvals[id] = a.copyWith(status: approve ? ApprovalStatus.approved : ApprovalStatus.rejected);
    if (approve && a.type == ApprovalType.deleteBill && a.refId != null && _bills[a.refId] != null) {
      _bills[a.refId!] = Bill.fromMap(a.refId!, {..._bills[a.refId]!.toMap(), 'voided': true}, (o) => o as DateTime?);
    }
    _emit();
  }

  @override
  Stream<List<ShopAlert>> watchAlerts() => _watch(() => _alerts.reversed.toList());

  void _addApproval(ApprovalRequest a) => _approvals[a.id] = a;

  void _alert(AlertKind kind, String message) =>
      _alerts.add(ShopAlert(id: _uuid.v4(), kind: kind, message: message, createdAt: _now()));

  // Staff requests -----------------------------------------------------------
  @override
  Future<void> reportLowStock(String item) async {
    _require(_me.role != Role.customer);
    _alert(AlertKind.lowStock, '${_me.name}: $item running low');
    _emit();
  }

  @override
  Future<void> requestLeave(String when) async {
    _require(_me.role == Role.barber);
    _addApproval(
      ApprovalRequest(
        id: _uuid.v4(),
        type: ApprovalType.leave,
        summary: '${_me.name}: leave $when',
        requestedBy: _me.name,
        createdAt: _now(),
      ),
    );
    _emit();
  }

  @override
  Future<void> recordExpense(int amount, String note) async {
    final me = _me;
    _require(me.role == Role.partner || me.role == Role.admin);
    final needs = me.role == Role.partner && amount > _settings.partnerPurchaseLimit;
    _expenses.add(Expense(id: _uuid.v4(), amount: amount, note: note, createdAt: _now(), pending: needs));
    _emit();
    if (needs) {
      _addApproval(
        ApprovalRequest(
          id: _uuid.v4(),
          type: ApprovalType.purchase,
          summary: '${me.name}: expense ${formatRs(amount)}',
          requestedBy: me.name,
          createdAt: _now(),
          amount: amount,
          reason: note,
        ),
      );
      _emit();
    }
  }

  @override
  Future<void> inviteStaff({required String name, required String phone, required Role role, int chair = 0}) async {
    final me = _me;
    _require(me.role == Role.admin || (me.role == Role.partner && role == Role.barber));
    if (!RegExp(r'^\+92\d{10}$').hasMatch(phone)) throw BackendException('Phone must look like +923001234567');
    String? barberId;
    if (role == Role.barber) {
      barberId = _uuid.v4();
      _barbers.add(Barber(id: barberId, name: name, chair: chair));
    }
    final id = _uuid.v4();
    _users[id] = AppUser(id: id, name: name, phone: phone, role: role, barberId: barberId);
    _emit();
  }

  // Stage 2 -------------------------------------------------------------------
  @override
  Future<void> applyReferral(String code) async {
    final me = _me;
    _require(me.role == Role.customer);
    final c = code.trim().toUpperCase();
    final referrer = _users.values.where((u) => u.role == Role.customer && referralCode(u.name, u.id) == c).firstOrNull;
    if (referrer == null || referrer.id == me.id) throw BackendException('Code not found');
    final mine = _loyalty[me.id] ?? LoyaltyCard(customerId: me.id);
    if (mine.referredBy != null || mine.visits > 1) throw BackendException('Referral codes are for new customers');
    final theirs = _loyalty[referrer.id] ?? LoyaltyCard(customerId: referrer.id);
    _loyalty[me.id] = mine.copyWith(credit: mine.credit + _settings.referralReward, referredBy: c);
    _loyalty[referrer.id] = theirs.copyWith(credit: theirs.credit + _settings.referralReward);
    _emit();
  }

  @override
  Stream<List<StockItem>> watchStock() =>
      _watch(() => _stock.values.toList()..sort((a, b) => a.name.compareTo(b.name)));

  @override
  Future<void> addStockItem(String name, int quantity, int reorderAt, {String unit = ''}) async {
    _require(can(_me.role, Permission.cashDrawer) || _me.role == Role.admin);
    final id = _uuid.v4();
    _stock[id] = StockItem(id: id, name: name, quantity: quantity, reorderAt: reorderAt, unit: unit);
    _emit();
  }

  @override
  Future<void> adjustStock(String itemId, int delta) async {
    _require(_me.role == Role.partner || _me.role == Role.admin);
    final item = _stock[itemId]!;
    final updated = item.withQuantity(item.quantity + delta);
    _stock[itemId] = updated;
    if (updated.isLow && !item.isLow) {
      _alert(AlertKind.lowStock, '${item.name} is low: ${updated.quantity} ${item.unit} left');
    }
    _emit();
  }

  @override
  Stream<List<Expense>> watchExpenses(DateTime from, DateTime to) => _watch(
    () =>
        _expenses.where((e) => !e.createdAt.isBefore(from) && e.createdAt.isBefore(to)).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Stream<Map<String, PayRule>> watchPayRules() => _watch(() => Map.unmodifiable(_payRules));

  @override
  Future<void> setPayRule(String barberId, PayRule rule) async {
    _require(_me.role == Role.admin);
    _payRules[barberId] = rule;
    _emit();
  }

  @override
  Future<void> requestAdvance(int amount, String reason) async {
    final me = _me;
    _require(me.role == Role.barber);
    _addApproval(
      ApprovalRequest(
        id: _uuid.v4(),
        type: ApprovalType.advance,
        summary: '${me.name}: advance ${formatRs(amount)}',
        requestedBy: me.name,
        createdAt: _now(),
        amount: amount,
        reason: reason,
        refId: me.barberId,
      ),
    );
    _emit();
  }

  @override
  Stream<Set<String>> watchPaidPayslips(String month) =>
      _watch(() => _paid.where((k) => k.startsWith('$month/')).map((k) => k.split('/').last).toSet());

  @override
  Future<void> markPayslipPaid(String month, Payslip slip) async {
    _require(_me.role == Role.admin);
    _paid.add('$month/${slip.barberId}');
    _emit();
  }

  @override
  Future<String> draftReviewReply(String review, {required String language}) async {
    _require(_me.role == Role.admin || _me.role == Role.partner);
    final negative = RegExp(
      r'(wait|late|rude|bad|kharab|bura|dirty|expensive|mehnga)',
      caseSensitive: false,
    ).hasMatch(review);
    return negative
        ? 'Thank you for telling us, and we are sorry about this. It is not the USTARA standard. '
              'Please message us on WhatsApp so we can make it right on your next visit.'
        : 'Thank you for visiting USTARA! We are glad you liked it and look forward to seeing you again.';
  }

  @override
  Stream<List<ChatHandover>> watchHandovers() => _watch(() => _handovers.values.toList());

  @override
  Future<void> resolveHandover(String id) async {
    _require(_me.role == Role.partner || _me.role == Role.admin);
    _handovers.remove(id);
    _emit();
  }

  // Stage 3 -------------------------------------------------------------------
  @override
  Stream<List<MembershipPlan>> watchMembershipPlans() => _watch(() => List.unmodifiable(_plans));

  @override
  Stream<Membership?> watchMembership(String customerId) => _watch(() => _memberships[customerId]);

  @override
  Future<void> requestMembership(String planId) async {
    final me = _me;
    _require(me.role == Role.customer);
    final plan = _plans.firstWhere((p) => p.id == planId);
    _memberships[me.id] = Membership(
      customerId: me.id,
      planId: plan.id,
      status: MembershipStatus.requested,
      unlimitedBeard: plan.unlimitedBeard,
      customerName: me.name,
    );
    _emit();
  }

  @override
  Stream<List<Membership>> watchMembershipRequests() =>
      _watch(() => _memberships.values.where((m) => m.status == MembershipStatus.requested).toList());

  @override
  Future<void> activateMembership(String customerId, {required PaymentMethod method}) async {
    final me = _me;
    _require(me.role == Role.partner || me.role == Role.admin);
    final m = _memberships[customerId] ?? (throw BackendException('No membership request'));
    final plan = _plans.firstWhere((p) => p.id == m.planId);
    final now = _now();
    _memberships[customerId] = m.copyWith(
      status: MembershipStatus.active,
      cutsLeft: plan.cutsPerMonth,
      validUntil: DateTime(now.year, now.month + 1, now.day),
    );
    final id = _uuid.v4();
    _bills[id] = Bill(
      id: id,
      customerId: customerId,
      customerName: _users[customerId]?.name ?? '',
      barberId: '',
      lines: [BillLine(serviceId: 'membership', name: plan.name, price: plan.price)],
      discount: 0,
      method: method,
      createdAt: now,
      createdBy: me.id,
    );
    _emit();
  }

  @override
  Future<void> markDepositPaid(String bookingId, {PaymentMethod method = PaymentMethod.jazzCash}) async {
    final me = _me;
    _require(me.role == Role.partner || me.role == Role.admin);
    final b = _bookings[bookingId] ?? (throw BackendException('Booking not found'));
    if (b.deposit <= 0 || b.depositPaid) return;
    _bookings[bookingId] = b.copyWith(depositPaid: true);
    final id = _uuid.v4();
    _bills[id] = Bill(
      id: id,
      bookingId: null,
      customerId: b.customerId,
      customerName: b.customerName,
      barberId: '',
      lines: [BillLine(serviceId: 'deposit', name: 'Booking deposit', price: b.deposit)],
      discount: 0,
      method: method,
      createdAt: _now(),
      createdBy: me.id,
    );
    _emit();
  }

  @override
  Future<String> askShop(String question, {required String language}) async {
    _require(_me.role == Role.admin);
    final now = _now();
    final from = now.subtract(const Duration(days: 30));
    final bills = _bills.values.where((b) => b.createdAt.isAfter(from) && b.barberId.isNotEmpty);
    final earlier = _bills.values.where((b) => !b.createdAt.isAfter(from)).map((b) => b.customerId).toSet();
    final stats = shopStats(bills, earlierCustomerIds: earlier, barberNames: {for (final b in _barbers) b.id: b.name});
    return answerFromStats(question, stats, rs: formatRs);
  }

  @override
  Stream<List<ServicePackage>> watchPackages() => _watch(() => List.unmodifiable(_packages));

  @override
  Future<void> requestPackage({
    required String packageId,
    required DateTime date,
    required int people,
    String notes = '',
  }) async {
    final me = _me;
    _require(me.role == Role.customer);
    if (people < 1 || people > 20) throw BackendException('1 to 20 people');
    final id = _uuid.v4();
    _packageRequests[id] = PackageRequest(
      id: id,
      customerId: me.id,
      customerName: me.name,
      packageId: packageId,
      date: date,
      people: people,
      notes: notes,
    );
    _emit();
  }

  @override
  Stream<List<PackageRequest>> watchPackageRequests() => _watch(() {
    final me = _session;
    final all = _packageRequests.values.toList()..sort((a, b) => a.date.compareTo(b.date));
    return me == null || me.role == Role.customer ? all.where((r) => r.customerId == me?.id).toList() : all;
  });

  @override
  Future<void> quotePackage(String requestId, int quote) async {
    _require(_me.role == Role.partner || _me.role == Role.admin);
    final r = _packageRequests[requestId] ?? (throw BackendException('Request not found'));
    _packageRequests[requestId] = r.copyWith(status: PackageRequestStatus.quoted, quote: quote);
    _emit();
  }

  @override
  Future<void> answerPackageQuote(String requestId, {required bool accept}) async {
    final me = _me;
    final r = _packageRequests[requestId] ?? (throw BackendException('Request not found'));
    _require(r.customerId == me.id && r.status == PackageRequestStatus.quoted);
    _packageRequests[requestId] = r.copyWith(
      status: accept ? PackageRequestStatus.confirmed : PackageRequestStatus.declined,
    );
    _emit();
  }

  @override
  Stream<int?> watchFootfall(DateTime day) => _watch(() => _footfall[dayKey(day)]);

  @override
  Stream<List<Branch>> watchBranches() => _watch(() => List.unmodifiable(_branches));

  @override
  Future<void> addBranch(String name, {String address = ''}) async {
    _require(_me.role == Role.admin);
    _branches.add(Branch(id: _uuid.v4(), name: name, address: address));
    _emit();
  }

  /// Test hook: door camera count for today.
  void debugSetFootfall(int count) {
    _footfall[dayKey(_now())] = count;
    _emit();
  }

  // Voice --------------------------------------------------------------------
  @override
  Future<VoiceAction> interpretVoice({String? audioPath, String? text, required String language}) async {
    final action = parseVoiceText(text ?? '', services: _services, barbers: _barbers);
    if (!roleMayUse(_me.role, action.intent)) {
      return VoiceAction(intent: VoiceIntent.unknown, transcript: action.transcript);
    }
    return action;
  }

  /// Test hook: sign in as any stored user.
  void debugSignInAs(String userId) {
    _session = _users[userId];
    _emit();
  }

  /// Test hook to change limits.
  void debugSetSettings(ShopSettings s) {
    _settings = s;
    _emit();
  }
}
