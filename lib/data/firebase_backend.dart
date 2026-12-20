import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../config.dart' as build;

import '../domain/app_config.dart';
import '../domain/control_room.dart';
import '../domain/growth.dart';
import '../domain/insights.dart';
import '../domain/models.dart';
import '../domain/scale.dart';
import '../domain/team.dart';
import '../domain/voice_action.dart';
import 'backend.dart';

/// Firebase implementation, on Firebase's free Spark plan only. Reads use
/// live Firestore streams; anything that moves money, stamps or limits goes
/// to the USTARA server (functions/, hosted free on Netlify) so the server
/// checks the caller's role. Sign-in codes and photos also go through that
/// server, because Firebase SMS and Storage need the paid plan.
class FirebaseBackend implements Backend {
  FirebaseBackend({FirebaseAuth? auth, FirebaseFirestore? db, FirebaseFunctions? functions})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance,
      _fn = functions ?? FirebaseFunctions.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseFunctions _fn;
  String? _otpPhone;

  @override
  bool get isDemo => false;

  static DateTime? _date(Object? o) => switch (o) {
    Timestamp t => t.toDate(),
    DateTime d => d,
    String s => DateTime.tryParse(s),
    _ => null,
  };

  Future<Map<String, Object?>> _call(String name, Map<String, Object?> data) async {
    try {
      // While the owner acts for someone, the server does the work for them.
      final body = _acting == null ? data : {...data, 'onBehalfOf': _acting!.id};
      final r = await _fn
          .httpsCallableFromUrl(
            '${build.AppConfig.apiUrl}/api/$name',
            options: HttpsCallableOptions(timeout: const Duration(seconds: 70)),
          )
          .call<Object?>(body);
      return (r.data as Map?)?.cast<String, Object?>() ?? const {};
    } on FirebaseFunctionsException catch (e) {
      throw BackendException(e.message ?? e.code);
    }
  }

  DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  // Session ------------------------------------------------------------------
  @override
  Stream<AppUser?> watchSession() {
    AppUser? real;
    StreamSubscription<AppUser?>? a;
    StreamSubscription<void>? b;
    late final StreamController<AppUser?> c;
    AppUser? effective() => real?.role == Role.admin && _acting != null ? _acting : real;
    c = StreamController<AppUser?>(
      onListen: () {
        a = _realSession().listen((u) {
          real = u;
          if (u?.role != Role.admin) _acting = null;
          c.add(effective());
        }, onError: c.addError);
        b = _actingChanges.stream.listen((_) => c.add(effective()));
      },
      onCancel: () async {
        await a?.cancel();
        await b?.cancel();
      },
    );
    return c.stream;
  }

  AppUser? _acting;
  final _actingChanges = StreamController<void>.broadcast();

  Stream<AppUser?> _realSession() => _auth.idTokenChanges().asyncExpand((user) {
    if (user == null) return Stream.value(null);
    return _db.doc('users/${user.uid}').snapshots().map((s) {
      final data = s.data();
      if (data == null) {
        return AppUser(id: user.uid, name: '', phone: user.phoneNumber ?? '', role: Role.customer);
      }
      return AppUser.fromMap(user.uid, data);
    });
  });

  @override
  Future<String?> requestOtp(String phone, {bool byEmail = false}) async {
    final r = await _call('authStart', {'phone': phone, if (byEmail) 'by': 'email'});
    _otpPhone = phone;
    return r['sentBy'] == 'email' ? (r['email'] as String? ?? '') : null;
  }

  @override
  Future<void> verifyOtp(String code, {String? name}) async {
    final phone = _otpPhone ?? (throw BackendException('Request a code first'));
    final r = await _call('authVerify', {'phone': phone, 'code': code});
    try {
      await _auth.signInWithCustomToken(r['token'] as String);
    } on FirebaseAuthException catch (e) {
      throw BackendException(e.message ?? e.code);
    }
    // Creates the profile on first sign-in and links staff invites by phone.
    await _call('onboard', {'name': name, if (kIsWeb) 'channel': 'web'});
    await _auth.currentUser?.getIdToken(true);
    await _registerPushToken();
  }

  /// Saves this phone's push token so booking and queue alerts arrive.
  Future<void> _registerPushToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      // FID registration (register/onRegistered) is off by default on mobile and the
      // Admin SDK still sends to tokens, so the token API is the right one today.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      final uid = _auth.currentUser?.uid;
      if (token == null || uid == null) return;
      await _db.doc('users/$uid').update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });
    } catch (_) {
      // Push is optional; WhatsApp still carries key messages.
    }
  }

  @override
  Future<void> demoSignIn(Role role) => throw BackendException('Demo sign-in is only available in demo mode');

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> updateProfile({
    String? name,
    String? language,
    bool? promotionsOptIn,
    String? email,
    bool? dailyReport,
    String? about,
  }) async {
    final uid = _acting?.id ?? _auth.currentUser!.uid;
    await _db.doc('users/$uid').set({
      'name': ?name,
      'language': ?language,
      'promotionsOptIn': ?promotionsOptIn,
      // Owner-only fields; the rules refuse them for anyone else.
      if (_acting == null) 'email': ?email?.trim(),
      if (_acting == null) 'dailyReport': ?dailyReport,
      if (_acting == null) 'about': ?about?.trim(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> sendReportNow() async {
    await _call('sendReportNow', const {});
  }

  // Catalogue ----------------------------------------------------------------
  @override
  Stream<List<Service>> watchServices() => _db
      .collection('services')
      .where('active', isEqualTo: true)
      .snapshots()
      .map(
        (q) => q.docs.map((d) => Service.fromMap(d.id, d.data())).toList()..sort((a, b) => a.price.compareTo(b.price)),
      );

  @override
  Stream<List<Barber>> watchBarbers() => _db
      .collection('barbers')
      .where('active', isEqualTo: true)
      .snapshots()
      .map(
        (q) => q.docs.map((d) => Barber.fromMap(d.id, d.data())).toList()..sort((a, b) => a.chair.compareTo(b.chair)),
      );

  @override
  Stream<ShopSettings> watchSettings() =>
      _db.doc('settings/shop').snapshots().map((s) => ShopSettings.fromMap(s.data() ?? const {}));

  @override
  Future<void> setBarberBreak(String barberId, bool onBreak) async {
    final me = await _db.doc('users/${_auth.currentUser!.uid}').get();
    if (me.data()?['barberId'] == barberId) {
      // Own break goes through the server so it lands in attendance.
      await _call('presence', {'kind': onBreak ? 'breakStart' : 'breakEnd'});
    } else {
      await _db.doc('barbers/$barberId').update({'onBreak': onBreak});
    }
  }

  @override
  Future<void> updatePaymentAccounts(Map<String, String> accounts) =>
      _db.doc('settings/shop').set(accounts, SetOptions(merge: true));

  // Bookings -----------------------------------------------------------------
  @override
  Stream<List<Booking>> watchBookingsForDay(DateTime day) {
    final from = _startOfDay(day);
    return _db
        .collection('bookings')
        .where('start', isGreaterThanOrEqualTo: from)
        .where('start', isLessThan: from.add(const Duration(days: 1)))
        .orderBy('start')
        .snapshots()
        .map((q) => q.docs.map((d) => Booking.fromMap(d.id, d.data(), _date)).toList());
  }

  @override
  Stream<List<Booking>> watchCustomerBookings(String customerId) => _db
      .collection('bookings')
      .where('customerId', isEqualTo: customerId)
      .orderBy('start', descending: true)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map((d) => Booking.fromMap(d.id, d.data(), _date)).toList());

  Future<Booking> _bookingById(String id) async {
    final s = await _db.doc('bookings/$id').get();
    return Booking.fromMap(s.id, s.data()!, _date);
  }

  @override
  Future<Booking> createBooking({
    required List<String> serviceIds,
    required DateTime start,
    String? barberId,
    String? forFamilyMember,
    String notes = '',
    String? offerCode,
  }) async {
    final r = await _call('createBooking', {
      if (offerCode != null && offerCode.isNotEmpty) 'offerCode': offerCode,
      if (kIsWeb) 'channel': 'web',
      'serviceIds': serviceIds,
      'start': start.toUtc().toIso8601String(),
      'barberId': barberId,
      'forFamilyMember': forFamilyMember,
      'notes': notes,
    });
    return _bookingById(r['id']! as String);
  }

  @override
  Future<Booking> joinQueue({
    required List<String> serviceIds,
    String? barberId,
    String? customerName,
    String? customerPhone,
  }) async {
    final r = await _call('joinQueue', {
      'serviceIds': serviceIds,
      'barberId': barberId,
      'customerName': customerName,
      'customerPhone': customerPhone,
    });
    return _bookingById(r['id']! as String);
  }

  @override
  Future<void> setBookingStatus(String bookingId, BookingStatus status) =>
      _call('setBookingStatus', {'bookingId': bookingId, 'status': status.name});

  @override
  Future<void> moveBooking(String bookingId, String barberId) =>
      _call('moveBooking', {'bookingId': bookingId, 'barberId': barberId});

  // Billing ------------------------------------------------------------------
  @override
  Stream<List<Bill>> watchBillsForDay(DateTime day) {
    final from = _startOfDay(day);
    return _db
        .collection('bills')
        .where('createdAt', isGreaterThanOrEqualTo: from)
        .where('createdAt', isLessThan: from.add(const Duration(days: 1)))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((q) => q.docs.map((d) => Bill.fromMap(d.id, d.data(), _date)).toList());
  }

  @override
  Stream<List<Bill>> watchCustomerBills(String customerId) => _db
      .collection('bills')
      .where('customerId', isEqualTo: customerId)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map((d) => Bill.fromMap(d.id, d.data(), _date)).toList());

  @override
  Stream<List<Bill>> watchBills(DateTime from, DateTime to, {String? barberId}) {
    Query<Map<String, dynamic>> q = _db.collection('bills');
    if (barberId != null) q = q.where('barberId', isEqualTo: barberId);
    return q
        .where('createdAt', isGreaterThanOrEqualTo: from)
        .where('createdAt', isLessThan: to)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Bill.fromMap(d.id, d.data(), _date)).toList());
  }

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
    final r = await _call('completeService', {
      'paymentRef': paymentRef,
      'bookingId': bookingId,
      'serviceIds': serviceIds,
      'method': method.name,
      'discount': discount,
      'tip': tip,
      'useFreeCut': useFreeCut,
      'useCredit': useCredit,
      'discountReason': discountReason,
    });
    final s = await _db.doc('bills/${r['id']}').get();
    return Bill.fromMap(s.id, s.data()!, _date);
  }

  @override
  Future<void> voidBill(String billId, String reason) => _call('voidBill', {'billId': billId, 'reason': reason});

  @override
  Stream<LoyaltyCard> watchLoyalty(String customerId) =>
      _db.doc('loyalty/$customerId').snapshots().map((s) => LoyaltyCard.fromMap(customerId, s.data() ?? const {}));

  @override
  Future<void> rateVisit(String bookingId, int stars, String comment) =>
      _call('rateVisit', {'bookingId': bookingId, 'stars': stars, 'comment': comment});

  // Cash drawer --------------------------------------------------------------
  @override
  Stream<CashSession?> watchCashSession(DateTime day) => _db
      .doc('cash/${dayKey(day)}')
      .snapshots()
      .map((s) => s.exists ? CashSession.fromMap(s.id, s.data()!, _date) : null);

  @override
  Future<void> openDrawer(int openingCash) => _call('openDrawer', {'openingCash': openingCash});

  @override
  Future<CashSession> closeDrawer(int countedCash, {String? photoPath}) async {
    String? photo;
    if (photoPath != null) photo = base64Encode(await File(photoPath).readAsBytes());
    await _call('closeDrawer', {'countedCash': countedCash, 'photoBase64': photo});
    final s = await _db.doc('cash/${dayKey(DateTime.now())}').get();
    return CashSession.fromMap(s.id, s.data()!, _date);
  }

  // Approvals and alerts -----------------------------------------------------
  @override
  Stream<List<ApprovalRequest>> watchApprovals() => _db
      .collection('approvals')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((q) => q.docs.map((d) => ApprovalRequest.fromMap(d.id, d.data(), _date)).toList());

  @override
  Future<void> decideApproval(String id, bool approve, {String note = ''}) =>
      _call('decideApproval', {'id': id, 'approve': approve, 'note': note});

  @override
  Stream<List<ShopAlert>> watchAlerts() => _db
      .collection('alerts')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((q) => q.docs.map((d) => ShopAlert.fromMap(d.id, d.data(), _date)).toList());

  // Staff requests -----------------------------------------------------------
  @override
  Future<void> reportLowStock(String item) => _call('staffRequest', {'kind': 'lowStock', 'item': item});

  @override
  Future<void> requestLeave(String when) => _call('staffRequest', {'kind': 'leave', 'when': when});

  @override
  Future<void> recordExpense(int amount, String note) =>
      _call('staffRequest', {'kind': 'expense', 'amount': amount, 'note': note});

  @override
  Future<void> inviteStaff({required String name, required String phone, required Role role, int chair = 0}) =>
      _call('inviteStaff', {'name': name, 'phone': phone, 'role': role.name, 'chair': chair});

  // Stage 2 -------------------------------------------------------------------
  @override
  Future<void> applyReferral(String code) => _call('applyReferral', {'code': code});

  @override
  Stream<List<StockItem>> watchStock() => _db
      .collection('stock')
      .orderBy('name')
      .snapshots()
      .map((q) => q.docs.map((d) => StockItem.fromMap(d.id, d.data())).toList());

  @override
  Future<void> addStockItem(String name, int quantity, int reorderAt, {String unit = ''}) =>
      _call('stockUpdate', {'name': name, 'quantity': quantity, 'reorderAt': reorderAt, 'unit': unit});

  @override
  Future<void> adjustStock(String itemId, int delta) => _call('stockUpdate', {'itemId': itemId, 'delta': delta});

  @override
  Stream<List<Expense>> watchExpenses(DateTime from, DateTime to) => _db
      .collection('expenses')
      .where('createdAt', isGreaterThanOrEqualTo: from)
      .where('createdAt', isLessThan: to)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((q) => q.docs.map((d) => Expense.fromMap(d.id, d.data(), _date)).toList());

  @override
  Stream<Map<String, PayRule>> watchPayRules() => _db
      .collection('payRules')
      .snapshots()
      .map(
        (q) => {
          for (final d in q.docs)
            d.id: PayRule(
              monthlySalary: (d.data()['monthlySalary'] as num?)?.toInt() ?? 0,
              commissionPercent: (d.data()['commissionPercent'] as num?)?.toInt() ?? 0,
            ),
        },
      );

  @override
  Future<void> setPayRule(String barberId, PayRule rule) => _db.doc('payRules/$barberId').set({
    'monthlySalary': rule.monthlySalary,
    'commissionPercent': rule.commissionPercent,
  });

  @override
  Future<void> requestAdvance(int amount, String reason) =>
      _call('staffRequest', {'kind': 'advance', 'amount': amount, 'note': reason});

  @override
  Stream<Set<String>> watchPaidPayslips(String month) => _db
      .collection('payslips')
      .where('month', isEqualTo: month)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()['barberId'] as String).toSet());

  @override
  Future<void> markPayslipPaid(String month, Payslip slip) => _db.doc('payslips/${month}_${slip.barberId}').set({
    'month': month,
    'barberId': slip.barberId,
    'cuts': slip.cuts,
    'sales': slip.sales,
    'salary': slip.salary,
    'commission': slip.commission,
    'tips': slip.tips,
    'advances': slip.advances,
    'net': slip.net,
    'paidAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<String> draftReviewReply(String review, {required String language}) async {
    final r = await _call('draftReviewReply', {'review': review, 'language': language});
    return (r['reply'] as String?) ?? '';
  }

  @override
  Stream<List<ChatHandover>> watchHandovers() => _db
      .collection('chats')
      .where('needsHuman', isEqualTo: true)
      .snapshots()
      .map((q) => q.docs.map((d) => ChatHandover.fromMap(d.id, d.data(), _date)).toList());

  @override
  Future<void> resolveHandover(String id) => _db.doc('chats/$id').update({'needsHuman': false});

  // Stage 3 -------------------------------------------------------------------
  @override
  Stream<List<MembershipPlan>> watchMembershipPlans() => _db
      .collection('membershipPlans')
      .where('active', isEqualTo: true)
      .snapshots()
      .map(
        (q) =>
            q.docs.map((d) => MembershipPlan.fromMap(d.id, d.data())).toList()
              ..sort((a, b) => a.price.compareTo(b.price)),
      );

  @override
  Stream<Membership?> watchMembership(String customerId) => _db
      .doc('memberships/$customerId')
      .snapshots()
      .map((s) => s.exists ? Membership.fromMap(s.id, s.data()!, _date) : null);

  @override
  Future<void> requestMembership(String planId) => _call('membership', {'action': 'request', 'planId': planId});

  @override
  Future<void> activateMembership(String customerId, {required PaymentMethod method}) =>
      _call('membership', {'action': 'activate', 'customerId': customerId, 'method': method.name});

  @override
  Stream<List<Membership>> watchMembershipRequests() => _db
      .collection('memberships')
      .where('status', isEqualTo: 'requested')
      .snapshots()
      .map((q) => q.docs.map((d) => Membership.fromMap(d.id, d.data(), _date)).toList());

  @override
  Future<void> markDepositPaid(String bookingId, {PaymentMethod method = PaymentMethod.jazzCash}) =>
      _call('markDepositPaid', {'bookingId': bookingId, 'method': method.name});

  @override
  Future<String> askShop(String question, {required String language}) async {
    final r = await _call('askShop', {'question': question, 'language': language});
    return (r['answer'] as String?) ?? '';
  }

  @override
  Stream<List<ServicePackage>> watchPackages() => _db
      .collection('packages')
      .where('active', isEqualTo: true)
      .snapshots()
      .map((q) => q.docs.map((d) => ServicePackage.fromMap(d.id, d.data())).toList());

  @override
  Future<void> requestPackage({
    required String packageId,
    required DateTime date,
    required int people,
    String notes = '',
  }) => _call('packageRequest', {
    'action': 'request',
    'packageId': packageId,
    'date': date.toUtc().toIso8601String(),
    'people': people,
    'notes': notes,
  });

  @override
  Stream<List<PackageRequest>> watchPackageRequests() => watchSession().asyncExpand((me) {
    if (me == null) return Stream.value(const <PackageRequest>[]);
    Query<Map<String, dynamic>> q = _db.collection('packageRequests');
    if (me.role == Role.customer) q = q.where('customerId', isEqualTo: me.id);
    return q.snapshots().map(
      (s) =>
          s.docs.map((d) => PackageRequest.fromMap(d.id, d.data(), _date)).toList()
            ..sort((a, b) => a.date.compareTo(b.date)),
    );
  });

  @override
  Future<void> quotePackage(String requestId, int quote) =>
      _call('packageRequest', {'action': 'quote', 'id': requestId, 'quote': quote});

  @override
  Future<void> answerPackageQuote(String requestId, {required bool accept}) =>
      _call('packageRequest', {'action': accept ? 'accept' : 'decline', 'id': requestId});

  @override
  Stream<int?> watchFootfall(DateTime day) =>
      _db.doc('footfall/${dayKey(day)}').snapshots().map((s) => (s.data()?['count'] as num?)?.toInt());

  @override
  Stream<List<Branch>> watchBranches() => _db.collection('branches').snapshots().map((q) {
    final list = q.docs.map((d) => Branch.fromMap(d.id, d.data())).toList();
    if (!list.any((b) => b.id == mainBranchId)) list.insert(0, const Branch(id: mainBranchId, name: 'USTARA'));
    return list;
  });

  @override
  Future<void> addBranch(String name, {String address = ''}) =>
      _db.collection('branches').add({'name': name, 'address': address, 'createdAt': FieldValue.serverTimestamp()});

  // Round 2: attendance, activity, reviews, photos ---------------------------
  @override
  Future<void> presence(String kind) => _call('presence', {'kind': kind});

  @override
  Stream<List<AttendanceRecord>> watchAttendance(DateTime day, {String? uid}) {
    Query<Map<String, dynamic>> q = _db.collection('attendance').where('day', isEqualTo: dayKey(day));
    if (uid != null) q = q.where('uid', isEqualTo: uid);
    return q.snapshots().map((q) => q.docs.map((d) => AttendanceRecord.fromMap(d.data(), _date)).toList());
  }

  @override
  Stream<List<ActivityEvent>> watchActivity(DateTime day) {
    final from = _startOfDay(day);
    return _db
        .collection('activity')
        .where('at', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('at', isLessThan: Timestamp.fromDate(from.add(const Duration(days: 1))))
        .orderBy('at', descending: true)
        .snapshots()
        .map((q) => q.docs.map((d) => ActivityEvent.fromMap(d.id, d.data(), _date)).toList());
  }

  @override
  Stream<List<Review>> watchReviews() => _db
      .collection('ratings')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map((d) => Review.fromMap(d.id, d.data(), _date)).toList());

  @override
  Future<void> setPhoto(List<int>? bytes) async {
    final uid = _acting?.id ?? _auth.currentUser!.uid;
    final me = await _db.doc('users/$uid').get();
    final barberId = me.data()?['barberId'] as String?;
    String? url;
    if (bytes != null) url = await _upload('avatar', bytes);
    await _db.doc('users/$uid').update({'photoUrl': url});
    if (barberId != null) {
      await _db.doc('barbers/$barberId').update({'photoUrl': url});
      await refreshWebsite();
    }
  }

  /// Saves a picture on the USTARA server (free; Firebase Storage needs the
  /// paid plan) and returns its web address.
  Future<String> _upload(String kind, List<int> bytes) async {
    final r = await _call('uploadImage', {'kind': kind, 'base64': base64Encode(bytes)});
    return r['url'] as String;
  }

  /// Copies prices, barbers and reviews to the public website now.
  Future<void> refreshWebsite() async {
    try {
      await _call('refreshSite', const {});
    } catch (_) {
      // The server also refreshes every 15 minutes.
    }
  }

  // Backoffice ---------------------------------------------------------------
  @override
  Stream<AppConfig> watchConfig() =>
      _db.doc('config/app').snapshots().map((d) => AppConfig.fromMap(d.data())).handleError((_) {});

  @override
  Future<void> saveConfig(AppConfig config) async {
    // Through the server so every change lands in the audit trail.
    await _call('saveConfig', {'config': config.toMap()});
  }

  // Owner control room ------------------------------------------------------
  @override
  Stream<List<Service>> watchAllServices() => _db
      .collection('services')
      .snapshots()
      .map(
        (q) => q.docs.map((d) => Service.fromMap(d.id, d.data())).toList()..sort((a, b) => a.price.compareTo(b.price)),
      );

  @override
  Future<void> saveService(Service service) async {
    await _call('shopSetup', {'action': 'service', if (service.id.isNotEmpty) 'id': service.id, ...service.toMap()});
  }

  @override
  Future<void> saveShopSettings(Map<String, int> changes) async {
    await _call('shopSetup', {'action': 'settings', 'changes': changes});
  }

  @override
  Future<void> saveHolidays(List<String> dates) async {
    await _call('shopSetup', {'action': 'holidays', 'dates': dates});
  }

  @override
  Stream<List<Offer>> watchOffers() => _db
      .collection('offers')
      .snapshots()
      .map(
        (q) =>
            q.docs.map((d) => Offer.fromMap(d.id, d.data(), _date)).toList()..sort((a, b) => a.code.compareTo(b.code)),
      );

  @override
  Future<void> saveOffer(Offer offer) async {
    await _call('saveOffer', {
      'code': offer.code,
      'title': offer.title,
      'kind': offer.kind.name,
      'value': offer.value,
      'endsAt': offer.endsAt?.toUtc().toIso8601String(),
      'maxUses': offer.maxUses,
      'active': offer.active,
    });
  }

  @override
  Future<String> checkOffer(String code) async {
    final r = await _call('checkOffer', {'code': code});
    return '${r['title'] ?? ''}: ${r['text'] ?? ''}';
  }

  @override
  Future<CampaignResult> sendCampaign({
    required Audience audience,
    required int days,
    required String title,
    required String body,
    bool sms = false,
  }) async => CampaignResult.fromMap(
    await _call('sendCampaign', {'audience': audience.wire, 'days': days, 'title': title, 'body': body, 'sms': sms}),
  );

  @override
  Future<({String name, String csv})> exportCsv(ExportKind kind, DateTime from, DateTime to) async {
    final r = await _call('exportCsv', {
      'kind': kind.name,
      'from': from.toUtc().toIso8601String(),
      'to': to.toUtc().toIso8601String(),
    });
    return (name: r['name'] as String? ?? 'ustara.csv', csv: r['csv'] as String? ?? '');
  }

  @override
  Stream<List<AuditEntry>> watchAudit() => _db
      .collection('audit')
      .orderBy('at', descending: true)
      .limit(200)
      .snapshots()
      .map((q) => q.docs.map((d) => AuditEntry.fromMap(d.data(), _date)).toList());

  @override
  Future<String> uploadLogo(List<int> bytes) => _upload('logo', bytes);

  @override
  Future<String> uploadSitePhoto(List<int> bytes) => _upload('gallery', bytes);

  @override
  Stream<List<AppUser>> watchStaff() => _db
      .collection('users')
      .where('role', whereIn: ['barber', 'partner'])
      .snapshots()
      .map(
        (q) => q.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList()..sort((a, b) => a.name.compareTo(b.name)),
      );

  @override
  Future<AppUser?> userById(String id) async {
    final d = await _db.doc('users/$id').get();
    return d.exists ? AppUser.fromMap(d.id, d.data()!) : null;
  }

  @override
  AppUser? get actingAs => _acting;

  @override
  Future<void> actAs(AppUser? user) async {
    _acting = user;
    _actingChanges.add(null);
  }

  // Insights ----------------------------------------------------------------
  @override
  Stream<List<CustomerRecord>> watchCustomers() => _db
      .collection('users')
      .where('role', isEqualTo: 'customer')
      .snapshots()
      .map((q) => q.docs.map((d) => CustomerRecord.fromMap(d.id, d.data(), _date)).toList());

  @override
  Stream<List<Booking>> watchBookingsBetween(DateTime from, DateTime to) => _db
      .collection('bookings')
      .where('start', isGreaterThanOrEqualTo: from)
      .where('start', isLessThan: to)
      .snapshots()
      .map((q) => q.docs.map((d) => Booking.fromMap(d.id, d.data(), _date)).toList());

  // Voice --------------------------------------------------------------------
  @override
  Future<VoiceAction> interpretVoice({
    String? audioPath,
    String? text,
    required String language,
    String screen = '',
  }) async {
    String? audio;
    if (audioPath != null) audio = base64Encode(await File(audioPath).readAsBytes());
    final r = await _call('interpretVoice', {
      'audioBase64': audio,
      'mimeType': 'audio/mp4',
      'text': text,
      'language': language,
      'screen': screen,
    });
    return VoiceAction.fromMap(r);
  }
}
