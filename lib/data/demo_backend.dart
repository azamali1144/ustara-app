import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:uuid/uuid.dart';

import '../domain/app_config.dart';
import '../domain/billing.dart';
import '../domain/control_room.dart';
import '../domain/growth.dart';
import '../domain/insights.dart';
import '../domain/models.dart';
import '../domain/permissions.dart';
import '../domain/scale.dart';
import '../domain/scheduling.dart';
import '../domain/team.dart';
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

  /// When and how each customer registered (for the owner's Insights).
  final Map<String, (DateTime, String)> _registered = {};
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
  final List<ActivityEvent> _activity = [];
  final Map<String, AttendanceRecord> _attendance = {};
  final List<Review> _reviews = [];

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

  /// A believable morning for the owner's Team screen: who came when, who
  /// served whom, breaks, and two reviews.
  void _seedTeamDay(DateTime now, DateTime today, DateTime doneAt) {
    final partner = _users['p1']!;
    final ali = _users['b-ali']!;
    // Barbers without a login in the demo still get a record of their day.
    const bilal = AppUser(id: 'b-bilal', name: 'Bilal', phone: '+923004444444', role: Role.barber, barberId: 'bilal');
    const usman = AppUser(id: 'b-usman', name: 'Usman', phone: '+923005555555', role: Role.barber, barberId: 'usman');
    _users[bilal.id] = bilal;
    _users[usman.id] = usman;
    DateTime at(int h, int m) {
      final t = today.add(Duration(hours: h, minutes: m));
      return t.isAfter(now) ? now.subtract(const Duration(minutes: 1)) : t;
    }

    _log(ActivityKind.checkIn, actor: partner, at: at(9, 48));
    _log(ActivityKind.cashOpen, actor: partner, amount: 5000, at: at(9, 55));
    _log(ActivityKind.checkIn, actor: ali, at: at(10, 4));
    _seenAt(usman, at(10, 9));
    _seenAt(bilal, at(10, 41)); // came in late, did not tap "I'm in"
    for (final b in _bookings.values.where((x) => x.status == BookingStatus.done && x.start == doneAt).toList()) {
      final who = _users.values.firstWhere((u) => u.barberId == b.barberId);
      final started = doneAt.subtract(Duration(minutes: b.minutes + 2));
      _log(ActivityKind.clientStart, actor: who, booking: b, waitedMinutes: 6, at: started);
      _log(ActivityKind.clientDone, actor: who, booking: b, minutes: b.minutes + 2, at: doneAt);
      final bill = _bills.values.firstWhere((x) => x.bookingId == b.id);
      _log(
        ActivityKind.payment,
        actor: partner,
        booking: b,
        forBarberId: b.barberId,
        amount: bill.total,
        method: bill.method,
        at: bill.createdAt,
      );
    }
    _log(ActivityKind.breakStart, actor: usman, at: at(13, 15));
    _log(ActivityKind.breakEnd, actor: usman, at: at(13, 50));
    for (final b in _bookings.values.where((x) => x.status == BookingStatus.inChair).toList()) {
      final who = _users.values.firstWhere((u) => u.barberId == b.barberId);
      _log(ActivityKind.clientStart, actor: who, booking: b, waitedMinutes: 4, at: b.startedAt);
    }
    _log(ActivityKind.stock, actor: partner, note: 'Blades -2', at: at(12, 10));
    _reviews.addAll([
      Review(
        id: 'rv1',
        stars: 5,
        comment: 'Ali bhai ne bohat acha fade banaya, shop bhi saaf thi.',
        customerName: 'Saad',
        createdAt: now.subtract(const Duration(hours: 1)),
        barberId: 'ali',
      ),
      Review(
        id: 'rv2',
        stars: 2,
        comment: 'Waited 25 minutes past my booking',
        customerName: 'Kamran',
        createdAt: now.subtract(const Duration(minutes: 30)),
        barberId: 'usman',
      ),
    ]);
  }

  /// Four weeks of past visits, new customers, no-shows and cancellations,
  /// so the owner's Insights have something real-looking to show.
  void _seedHistory(DateTime now, DateTime today) {
    final rnd = Random(7);
    const names = [
      'Talha',
      'Hassan',
      'Umar',
      'Fahad',
      'Asad',
      'Shoaib',
      'Waqas',
      'Noman',
      'Arsalan',
      'Salman',
      'Rizwan',
      'Atif',
      'Yasir',
      'Junaid',
      'Shahzad',
      'Nadeem',
      'Tariq',
      'Adil',
      'Ibrahim',
      'Zubair',
    ];
    const sources = ['app', 'counter', 'app', 'whatsapp', 'counter'];
    _registered['c1'] = (today.subtract(const Duration(days: 150)), 'app');
    _registered['c2'] = (today.subtract(const Duration(days: 90)), 'counter');
    final ids = <String>[];
    for (var i = 0; i < names.length; i++) {
      final id = 'h$i';
      ids.add(id);
      // Two joined today, the rest spread over the last four weeks.
      final at = i < 2
          ? now.subtract(Duration(minutes: 40 + 70 * i))
          : today.subtract(Duration(days: 1 + (i * 3) % 28, hours: -(11 + i % 9)));
      _users[id] = AppUser(
        id: id,
        name: names[i],
        phone: '+92300${(7000000 + i * 13579).toString()}',
        role: Role.customer,
      );
      _registered[id] = (at, sources[i % sources.length]);
    }
    const combos = [
      ['haircut'],
      ['haircut'],
      ['fade'],
      ['fade', 'beard'],
      ['beard'],
      ['shave'],
      ['haircut', 'beard'],
      ['kids'],
      ['facial'],
      ['fade', 'hot_towel'],
      ['haircut', 'facial'],
      ['shave', 'hot_towel'],
    ];
    const methods = [
      PaymentMethod.cash,
      PaymentMethod.cash,
      PaymentMethod.cash,
      PaymentMethod.jazzCash,
      PaymentMethod.easypaisa,
      PaymentMethod.raast,
      PaymentMethod.card,
    ];
    const barberIds = ['ali', 'bilal', 'usman'];
    var n = 0;
    for (var d = 1; d <= 28; d++) {
      final day = today.subtract(Duration(days: d));
      final busy = day.weekday == DateTime.friday || day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
      final count = (busy ? 11 : 6) + rnd.nextInt(5);
      for (var k = 0; k < count; k++) {
        final services = combos[rnd.nextInt(combos.length)];
        final hour = 11 + [0, 1, 2, 3, 5, 6, 7, 7, 8, 8, 9, 10][rnd.nextInt(12)];
        final at = day.add(Duration(hours: hour, minutes: rnd.nextInt(60)));
        // Only customers who had registered by then can visit by name.
        final known = ids.where((id) => _registered[id]!.$1.isBefore(at)).toList();
        final named = known.isNotEmpty && rnd.nextInt(10) < 6;
        final customerId = named ? known[rnd.nextInt(known.length)] : 'walk-h${n++}';
        final customerName = named ? _users[customerId]!.name : names[rnd.nextInt(names.length)];
        final barber = barberIds[rnd.nextInt(3)];
        final id = 'hb${n++}';
        final status = rnd.nextInt(20) == 0
            ? BookingStatus.noShow
            : rnd.nextInt(20) == 0
            ? BookingStatus.cancelled
            : BookingStatus.done;
        final walkIn = !named || rnd.nextBool();
        final queuedAt = walkIn ? at.subtract(Duration(minutes: 5 + rnd.nextInt(25))) : null;
        _bookings[id] = Booking(
          id: id,
          customerId: customerId,
          customerName: customerName,
          serviceIds: services,
          start: walkIn ? queuedAt! : at,
          minutes: totalMinutes(services, _serviceMap),
          barberId: barber,
          status: status,
          source: walkIn ? BookingSource.walkIn : BookingSource.app,
          queuedAt: queuedAt,
          startedAt: status == BookingStatus.done ? at : null,
        );
        if (status != BookingStatus.done) continue;
        final lines = [
          for (final sId in services)
            BillLine(serviceId: sId, name: _serviceMap[sId]!.nameEn, price: _serviceMap[sId]!.price),
        ];
        _bills['b$id'] = Bill(
          id: 'b$id',
          bookingId: id,
          customerId: customerId,
          customerName: customerName,
          barberId: barber,
          lines: lines,
          discount: rnd.nextInt(12) == 0 ? 100 : 0,
          method: methods[rnd.nextInt(methods.length)],
          createdAt: at.add(Duration(minutes: totalMinutes(services, _serviceMap))),
          createdBy: 'p1',
          tip: rnd.nextInt(4) == 0 ? 100 : 0,
        );
      }
    }
  }

  void _seed() {
    _settings = const ShopSettings(
      accountTitle: 'USTARA Barber Co. (sample)',
      jazzCashNumber: '0300 0000001',
      easypaisaNumber: '0345 0000002',
      raastId: '0300 0000001',
      bankName: 'Meezan Bank (sample)',
      iban: 'PK00 MEZN 0000 0000 0000 0001',
      cardMachine: 'HBL card machine (sample)',
    );
    _services.addAll(const [
      Service(id: 'haircut', nameEn: 'Haircut', nameUr: 'ہیئر کٹ', price: 800, minutes: 30),
      Service(id: 'fade', nameEn: 'Fade', nameUr: 'فیڈ', price: 1000, minutes: 40),
      Service(id: 'beard', nameEn: 'Beard trim', nameUr: 'داڑھی', price: 400, minutes: 15),
      Service(id: 'shave', nameEn: 'Straight-razor shave', nameUr: 'شیو', price: 500, minutes: 20),
      Service(id: 'kids', nameEn: 'Kids cut', nameUr: 'بچوں کا کٹ', price: 600, minutes: 25),
      Service(id: 'hot_towel', nameEn: 'Hot towel', nameUr: 'گرم تولیہ', price: 200, minutes: 10),
      Service(id: 'facial', nameEn: 'Facial', nameUr: 'فیشل', price: 1500, minutes: 30),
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
    book(
      'Zain',
      'bilal',
      ['haircut'],
      now.subtract(const Duration(minutes: 10)),
      BookingStatus.inChair,
      customerId: 'c2',
    );
    // Zain has earned a free cut, so the counter shows how it is used.
    _loyalty['c2'] = const LoyaltyCard(customerId: 'c2', stamps: 0, freeCuts: 1, visits: 10);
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
    _footfall[dayKey(now)] = 13;
    _seedTeamDay(now, today, doneAt);
    _seedHistory(now, today);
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

  AppUser get _me => _acting ?? _session ?? (throw BackendException('Please sign in'));

  /// Set while the owner works as someone else.
  AppUser? _acting;
  AppConfig _config = const AppConfig();

  void _require(bool ok) {
    if (!ok) throw BackendException('Your role cannot do this');
  }

  /// Mirrors the server: every staff action becomes an activity, and the
  /// first and last one of the day are the person's arrival and leaving.
  void _log(
    ActivityKind kind, {
    AppUser? actor,
    Booking? booking,
    String? forBarberId,
    String customerName = '',
    List<String> serviceIds = const [],
    int amount = 0,
    PaymentMethod? method,
    String note = '',
    int? minutes,
    int? waitedMinutes,
    DateTime? at,
  }) {
    final who = actor ?? _acting ?? _session;
    if (who == null || who.role == Role.customer) return;
    final byOwner = actor == null && _acting != null;
    final when = at ?? _now();
    _activity.add(
      ActivityEvent(
        id: _uuid.v4(),
        at: when,
        kind: kind,
        actorId: who.id,
        actorName: who.name,
        actorRole: who.role,
        barberId: who.barberId,
        forBarberId: forBarberId ?? booking?.barberId,
        customerName: booking?.customerName ?? customerName,
        bookingId: booking?.id,
        serviceIds: booking?.serviceIds ?? serviceIds,
        amount: amount,
        method: method,
        note: note,
        minutes: minutes,
        waitedMinutes: waitedMinutes,
        byOwner: byOwner,
      ),
    );
    // The owner acting for someone does not make them "seen at the shop",
    // unless the owner marks them in or out on purpose.
    if (!byOwner || kind == ActivityKind.checkIn || kind == ActivityKind.checkOut) {
      _seenAt(who, when, checkIn: kind == ActivityKind.checkIn, checkOut: kind == ActivityKind.checkOut);
    }
  }

  void _seenAt(AppUser who, DateTime when, {bool checkIn = false, bool checkOut = false}) {
    if (who.role != Role.barber && who.role != Role.partner) return;
    final key = '${dayKey(when)}_${who.id}';
    final a = _attendance[key];
    _attendance[key] = AttendanceRecord(
      uid: who.id,
      name: who.name,
      role: who.role,
      barberId: who.barberId,
      firstSeen: a?.firstSeen ?? when,
      lastSeen: when,
      checkedIn: a?.checkedIn ?? (checkIn ? when : null),
      checkedOut: checkOut ? when : null,
    );
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  // Session ------------------------------------------------------------------
  @override
  Stream<AppUser?> watchSession() => _watch(() => _acting ?? _session);

  @override
  Future<String?> requestOtp(String phone, {bool byEmail = false}) async => byEmail ? 'o***@gmail.com' : null;

  @override
  Future<void> verifyOtp(String code, {String? name}) async => demoSignIn(Role.customer);

  @override
  Future<void> demoSignIn(Role role) async {
    _session = _users.values.firstWhere((u) => u.role == role);
    _seenAt(_session!, _now());
    _emit();
  }

  @override
  Future<void> signOut() async {
    _acting = null;
    _session = null;
    _emit();
  }

  @override
  Future<void> updateProfile({
    String? name,
    String? language,
    bool? promotionsOptIn,
    String? email,
    bool? dailyReport,
    String? about,
  }) async {
    final isOwner = _me.role == Role.admin;
    final u = _me.copyWith(
      name: name,
      language: language,
      promotionsOptIn: promotionsOptIn,
      email: isOwner ? email?.trim() : null,
      dailyReport: isOwner ? dailyReport : null,
      about: isOwner ? about?.trim() : null,
    );
    _users[u.id] = u;
    if (_acting != null) {
      _acting = u;
    } else {
      _session = u;
    }
    _emit();
  }

  // Catalogue ----------------------------------------------------------------
  @override
  Stream<List<Service>> watchServices() => _watch(() => List.unmodifiable(_services.where((s) => s.active)));

  @override
  Stream<List<Barber>> watchBarbers() => _watch(() => List.unmodifiable(_barbers));

  @override
  Stream<ShopSettings> watchSettings() => _watch(() => _settings);

  @override
  Future<void> setBarberBreak(String barberId, bool onBreak) async {
    final i = _barbers.indexWhere((b) => b.id == barberId);
    _barbers[i] = _barbers[i].copyWith(onBreak: onBreak);
    final who = _users.values.where((u) => u.barberId == barberId).firstOrNull;
    if (who != null && (who.id == _session?.id || _session?.role != Role.customer)) {
      _log(onBreak ? ActivityKind.breakStart : ActivityKind.breakEnd, actor: who);
    }
    _emit();
  }

  @override
  Future<void> updatePaymentAccounts(Map<String, String> accounts) async {
    _require(_me.role == Role.admin);
    _settings = _settings.withPaymentAccounts(accounts);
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
    String? offerCode,
  }) async {
    final me = _me;
    _require(me.role == Role.customer || can(me.role, Permission.manageAllBookings));
    if (offerCode != null && offerCode.isNotEmpty) await checkOffer(offerCode);
    if (_settings.closedOn(start)) throw BackendException('The shop is closed that day');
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
      final existing = (customerPhone ?? '').isEmpty
          ? null
          : _users.values.where((u) => u.phone == customerPhone).firstOrNull;
      customerId = existing?.id ?? _uuid.v4();
      if (existing == null) {
        _users[customerId] = AppUser(
          id: customerId,
          name: customerName,
          phone: customerPhone ?? '',
          role: Role.customer,
        );
        _registered[customerId] = (now, 'counter');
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
    if (atCounter) _log(ActivityKind.walkIn, booking: b);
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
    final updated = b.copyWith(
      status: status,
      startedAt: status == BookingStatus.inChair ? _now() : null,
      barberId: status == BookingStatus.inChair && b.barberId == null ? me.barberId : null,
    );
    _bookings[bookingId] = updated;
    switch (status) {
      case BookingStatus.inChair:
        _log(
          ActivityKind.clientStart,
          booking: updated,
          waitedMinutes: _now().difference(b.queuedAt ?? b.start).inMinutes.clamp(0, 600),
        );
      case BookingStatus.done:
        _log(
          ActivityKind.clientDone,
          booking: updated,
          minutes: b.startedAt == null ? null : _now().difference(b.startedAt!).inMinutes,
        );
      case BookingStatus.noShow:
        _log(ActivityKind.noShow, booking: updated);
      case BookingStatus.cancelled:
        _log(ActivityKind.cancel, booking: updated);
      default:
        break;
    }
    _emit();
  }

  @override
  Future<void> moveBooking(String bookingId, String barberId) async {
    _require(can(_me.role, Permission.manageAllBookings));
    _bookings[bookingId] = _bookings[bookingId]!.copyWith(barberId: barberId);
    _log(ActivityKind.move, booking: _bookings[bookingId]);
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
    String paymentRef = '',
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
    final membership = _memberships[booking.customerId];
    final br = billBreakdown(
      lines: lines,
      now: _now(),
      discount: discount,
      useFreeCut: useFreeCut,
      card: card,
      membership: membership,
      depositPaid: booking.depositPaid ? booking.deposit : 0,
      useCredit: useCredit,
    );
    final redeem = br.freeCut > 0;
    final creditUsed = br.credit;
    if (br.membershipCutsUsed > 0) {
      _memberships[booking.customerId] = membership!.copyWith(cutsLeft: membership.cutsLeft - br.membershipCutsUsed);
    }
    final bill = Bill(
      id: _uuid.v4(),
      bookingId: bookingId,
      customerId: booking.customerId,
      customerName: booking.customerName,
      barberId: booking.barberId ?? me.barberId ?? '',
      lines: lines,
      discount: br.totalOff,
      method: method,
      membershipCovered: br.membership,
      paymentRef: paymentRef.trim(),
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
    _log(ActivityKind.payment, booking: booking, forBarberId: bill.barberId, amount: bill.total, method: method);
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
    _log(ActivityKind.voidBill, customerName: bill.customerName, amount: bill.total, note: reason);
    _emit();
  }

  @override
  Stream<LoyaltyCard> watchLoyalty(String customerId) =>
      _watch(() => _loyalty[customerId] ?? LoyaltyCard(customerId: customerId));

  @override
  Future<void> rateVisit(String bookingId, int stars, String comment) async {
    final b = _bookings[bookingId];
    _reviews.insert(
      0,
      Review(
        id: _uuid.v4(),
        stars: stars,
        comment: comment,
        customerName: _me.name,
        createdAt: _now(),
        barberId: b?.barberId,
      ),
    );
    _emit();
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
    _log(ActivityKind.cashOpen, amount: openingCash);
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
    _log(ActivityKind.cashClose, amount: countedCash, note: 'expected ${formatRs(expected)}');
    _emit();
    return closed;
  }

  // Approvals and alerts -----------------------------------------------------
  @override
  Stream<List<ApprovalRequest>> watchApprovals() =>
      _watch(() => _approvals.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Future<void> decideApproval(String id, bool approve, {String note = ''}) async {
    _require(can(_me.role, Permission.approveRequests));
    if (!approve && note.trim().isEmpty) throw BackendException('Please give a reason');
    final a = _approvals[id]!;
    _approvals[id] = a.copyWith(
      status: approve ? ApprovalStatus.approved : ApprovalStatus.rejected,
      decisionNote: note.trim(),
    );
    if (approve && a.type == ApprovalType.deleteBill && a.refId != null && _bills[a.refId] != null) {
      _bills[a.refId!] = Bill.fromMap(a.refId!, {..._bills[a.refId]!.toMap(), 'voided': true}, (o) => o as DateTime?);
    }
    _log(
      ActivityKind.approval,
      note: '${approve ? 'Approved' : 'Rejected'}: ${a.summary}${note.isEmpty ? '' : ' ($note)'}',
    );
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
    _log(ActivityKind.lowStock, note: item);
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
    _log(ActivityKind.leaveRequest, note: when);
    _emit();
  }

  @override
  Future<void> recordExpense(int amount, String note) async {
    final me = _me;
    _require(me.role == Role.partner || me.role == Role.admin);
    final needs = me.role == Role.partner && amount > _settings.partnerPurchaseLimit;
    _expenses.add(Expense(id: _uuid.v4(), amount: amount, note: note, createdAt: _now(), pending: needs));
    _log(ActivityKind.expense, amount: amount, note: note);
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
    if (!RegExp(r'^\+92\d{10}$').hasMatch(phone)) throw BackendException('Phone must look like 0300 1234567');
    if (name.trim().isEmpty) throw BackendException('Name is required');
    String? barberId;
    if (role == Role.barber || role == Role.partner) {
      // The partner also cuts hair, so both get a chair: the next free number.
      barberId = _uuid.v4();
      _barbers.add(Barber(id: barberId, name: name, chair: chair > 0 ? chair : nextChair(_barbers)));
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
    _log(ActivityKind.stock, note: '${_stock[itemId]?.name ?? itemId} ${delta > 0 ? '+' : ''}$delta');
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
    _log(ActivityKind.advanceRequest, amount: amount, note: reason);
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
    return answerFromStats(question, stats, rs: formatRs, lang: language);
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

  // Round 2: attendance, activity, reviews, photos ---------------------------
  @override
  Future<void> presence(String kind) async {
    final me = _me;
    _require(me.role == Role.barber || me.role == Role.partner);
    switch (kind) {
      case 'checkIn':
        _log(ActivityKind.checkIn);
      case 'checkOut':
        _log(ActivityKind.checkOut);
      case 'breakStart' || 'breakEnd':
        if (me.barberId != null) {
          await setBarberBreak(me.barberId!, kind == 'breakStart');
          return;
        }
        _log(kind == 'breakStart' ? ActivityKind.breakStart : ActivityKind.breakEnd);
      case 'seen':
        if (_acting == null) _seenAt(me, _now());
      default:
        throw BackendException('Unknown');
    }
    _emit();
  }

  @override
  Stream<List<AttendanceRecord>> watchAttendance(DateTime day, {String? uid}) {
    _require(_me.role == Role.admin || (uid != null && uid == _me.id));
    return _watch(
      () => _attendance.values.where((a) => _sameDay(a.firstSeen, day) && (uid == null || a.uid == uid)).toList(),
    );
  }

  @override
  Stream<List<ActivityEvent>> watchActivity(DateTime day) {
    _require(_me.role == Role.admin);
    return _watch(() => _activity.where((e) => _sameDay(e.at, day)).toList()..sort((a, b) => b.at.compareTo(a.at)));
  }

  @override
  Stream<List<Review>> watchReviews() {
    _require(_me.role == Role.admin);
    return _watch(() => List.unmodifiable(_reviews));
  }

  @override
  Future<void> setPhoto(List<int>? bytes) async {
    final me = _me;
    final url = bytes == null ? null : 'data:image/jpeg;base64,${base64Encode(bytes)}';
    _users[me.id] = me.copyWith(photoUrl: url, clearPhoto: url == null);
    if (_acting != null) {
      _acting = _users[me.id];
    } else {
      _session = _users[me.id];
    }
    if (me.barberId != null) {
      final i = _barbers.indexWhere((b) => b.id == me.barberId);
      if (i >= 0) _barbers[i] = _barbers[i].copyWith(photoUrl: url, clearPhoto: url == null);
    }
    _emit();
  }

  // Voice --------------------------------------------------------------------
  @override
  Future<VoiceAction> interpretVoice({
    String? audioPath,
    String? text,
    required String language,
    String screen = '',
  }) async {
    final action = parseVoiceText(
      text ?? '',
      services: _services,
      barbers: _barbers,
      context: VoiceContext(role: _me.role, screen: screen),
    );
    if (!roleMayUse(_me.role, action.intent)) {
      return VoiceAction(intent: VoiceIntent.unknown, transcript: action.transcript);
    }
    return action;
  }

  @override
  Stream<List<CustomerRecord>> watchCustomers() {
    _require(_me.role == Role.admin);
    return _watch(
      () => [
        for (final u in _users.values.where((u) => u.role == Role.customer))
          CustomerRecord(
            id: u.id,
            name: u.name,
            phone: u.phone,
            registeredAt: _registered[u.id]?.$1,
            source: _registered[u.id]?.$2 ?? 'app',
          ),
      ],
    );
  }

  @override
  Stream<List<Booking>> watchBookingsBetween(DateTime from, DateTime to) {
    _require(can(_me.role, Permission.manageAllBookings));
    return _watch(() => _bookings.values.where((b) => !b.start.isBefore(from) && b.start.isBefore(to)).toList());
  }

  // Backoffice ---------------------------------------------------------------
  @override
  Stream<AppConfig> watchConfig() => _watch(() => _config);

  @override
  Future<void> saveConfig(AppConfig config) async {
    _require(_session?.role == Role.admin);
    _audit('backoffice', ['settings']);
    _config = config;
    _emit();
  }

  // Owner control room ------------------------------------------------------
  final Map<String, Offer> _offers = {
    'LAUNCH20': const Offer(code: 'LAUNCH20', title: 'Launch offer', value: 20, maxUses: 100, uses: 12),
  };
  final List<AuditEntry> _auditLog = [];

  void _audit(String what, List<String> fields) {
    _auditLog.insert(0, AuditEntry(what: what, fields: fields, byName: _session?.name ?? '', at: _now()));
  }

  @override
  Stream<List<Service>> watchAllServices() => _watch(() => List<Service>.unmodifiable(_services));

  @override
  Future<void> saveService(Service service) async {
    _require(_session?.role == Role.admin);
    if (service.nameEn.trim().isEmpty) throw BackendException('Service name is required');
    final id = service.id.isNotEmpty ? service.id : service.nameEn.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');
    final saved = Service(
      id: id,
      nameEn: service.nameEn,
      nameUr: service.nameUr.isEmpty ? service.nameEn : service.nameUr,
      price: service.price,
      minutes: service.minutes,
      active: service.active,
    );
    final i = _services.indexWhere((s) => s.id == id);
    i >= 0 ? _services[i] = saved : _services.add(saved);
    _audit('service $id', ['nameEn', 'price', 'minutes', 'active']);
    _emit();
  }

  @override
  Future<void> saveShopSettings(Map<String, int> changes) async {
    _require(_session?.role == Role.admin);
    final next = {..._settings.toMap(), ...changes};
    if ((next['closeHour']! as int) <= (next['openHour']! as int)) {
      throw BackendException('Closing time must be after opening time');
    }
    _settings = ShopSettings.fromMap(next);
    _audit('shop settings', changes.keys.toList());
    _emit();
  }

  @override
  Future<void> saveHolidays(List<String> dates) async {
    _require(_session?.role == Role.admin);
    _settings = ShopSettings.fromMap({
      ..._settings.toMap(),
      'holidays': ([...dates]..sort()),
    });
    _audit('holidays', ['holidays']);
    _emit();
  }

  @override
  Stream<List<Offer>> watchOffers() => _watch(() => _offers.values.toList()..sort((a, b) => a.code.compareTo(b.code)));

  @override
  Future<void> saveOffer(Offer offer) async {
    _require(_session?.role == Role.admin);
    final code = cleanOfferCode(offer.code);
    if (code.length < 3) throw BackendException('Code needs 3 to 20 letters or numbers');
    _offers[code] = Offer(
      code: code,
      title: offer.title.isEmpty ? code : offer.title,
      kind: offer.kind,
      value: offer.value,
      endsAt: offer.endsAt,
      maxUses: offer.maxUses,
      uses: _offers[code]?.uses ?? 0,
      active: offer.active,
    );
    _audit('offer $code', ['value', 'active']);
    _emit();
  }

  @override
  Future<String> checkOffer(String code) async {
    final o = _offers[cleanOfferCode(code)];
    if (o == null) throw BackendException('That code was not found');
    if (!o.usableAt(_now())) throw BackendException("That code can't be used now");
    return '${o.title}: ${o.kind == OfferKind.percent ? '${o.value}% off' : 'Rs ${o.value} off'}';
  }

  @override
  Future<CampaignResult> sendCampaign({
    required Audience audience,
    required int days,
    required String title,
    required String body,
    bool sms = false,
  }) async {
    _require(_session?.role == Role.admin);
    if (title.trim().isEmpty || body.trim().isEmpty) throw BackendException('Write a title and a message');
    final customers = _users.values.where((u) => u.role == Role.customer).length;
    return CampaignResult(
      matched: customers,
      sent: (customers * 0.6).round(),
      skipped: customers - (customers * 0.6).round(),
      noChannel: 0,
    );
  }

  @override
  Future<({String name, String csv})> exportCsv(ExportKind kind, DateTime from, DateTime to) async {
    _require(_session?.role == Role.admin);
    String cell(Object? v) {
      final t = '${v ?? ''}';
      return t.contains(RegExp('[",\n]')) ? '"${t.replaceAll('"', '""')}"' : t;
    }

    final rows = <List<Object?>>[];
    if (kind == ExportKind.sales) {
      rows.add(['Date', 'Customer', 'Barber', 'Services', 'Paid', 'Payment']);
      for (final b in _bills.values.where((b) => !b.createdAt.isBefore(from) && b.createdAt.isBefore(to))) {
        rows.add([
          b.createdAt.toIso8601String().substring(0, 16),
          b.customerName,
          _barbers.where((x) => x.id == b.barberId).firstOrNull?.name,
          b.lines.map((l) => l.name).join(' + '),
          b.total,
          b.method.name,
        ]);
      }
    } else {
      rows.add(['Name', 'Phone', 'Role']);
      for (final u in _users.values) {
        rows.add([u.name, u.phone, u.role.name]);
      }
    }
    return (name: 'ustara-${kind.name}.csv', csv: '\ufeff${rows.map((r) => r.map(cell).join(',')).join('\r\n')}\r\n');
  }

  @override
  Stream<List<AuditEntry>> watchAudit() => _watch(() => List<AuditEntry>.unmodifiable(_auditLog));

  @override
  Future<String> uploadLogo(List<int> bytes) async {
    _require(_session?.role == Role.admin);
    return 'data:image/png;base64,${base64Encode(bytes)}';
  }

  @override
  Future<String> uploadSitePhoto(List<int> bytes) async {
    _require(_session?.role == Role.admin);
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  /// Reports "sent" in demo mode; tests read this.
  int reportsSent = 0;

  @override
  Future<void> sendReportNow() async {
    _require(_session?.role == Role.admin);
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_session!.email)) {
      throw BackendException('Add your email in My profile first');
    }
    reportsSent++;
  }

  @override
  Stream<List<AppUser>> watchStaff() {
    _require(_session?.role == Role.admin);
    return _watch(
      () =>
          _users.values.where((u) => u.role == Role.barber || u.role == Role.partner).toList()
            ..sort((a, b) => a.name.compareTo(b.name)),
    );
  }

  @override
  Future<AppUser?> userById(String id) async => _users[id];

  @override
  AppUser? get actingAs => _acting;

  @override
  Future<void> actAs(AppUser? user) async {
    _require(_session?.role == Role.admin);
    if (user != null) _require(user.role != Role.admin);
    _acting = user == null ? null : (_users[user.id] ?? user);
    _emit();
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
