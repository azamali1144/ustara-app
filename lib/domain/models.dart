// Core data types shared by the demo backend, the Firebase backend and the UI.
//
// Money is stored as whole rupees (int). Times are stored as local
// DateTime values; Firestore stores them as Timestamps.

enum Role { customer, barber, partner, admin }

Role roleFromName(String? name) => Role.values.firstWhere((r) => r.name == name, orElse: () => Role.customer);

enum BookingStatus { booked, queued, inChair, done, cancelled, noShow }

enum BookingSource { app, walkIn, counter, web }

enum PaymentMethod { cash, jazzCash, easypaisa, raast, card }

enum ApprovalType { discount, deleteBill, refund, advance, leave, purchase }

enum ApprovalStatus { pending, approved, rejected }

enum AlertKind { lowRating, cashDifference, discountOverLimit, billDeleted, lowStock, lateOpening }

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.firstWhere((v) => v.name == name, orElse: () => fallback);

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.language = 'en',
    this.barberId,
    this.promotionsOptIn = true,
    this.referralCode,
    this.noShows = 0,
    this.branchId = 'main',
    this.photoUrl,
    this.email = '',
    this.dailyReport = true,
    this.about = '',
  });

  final String id;
  final String name;
  final String phone;
  final Role role;
  final String language;

  /// Set when [role] is barber: which barber profile this login belongs to.
  final String? barberId;
  final bool promotionsOptIn;

  /// Stored on first sign-in so it does not change if the name does.
  final String? referralCode;

  /// Missed bookings; repeat no-shows pay a deposit next time.
  final int noShows;

  /// Branch a staff member works at.
  final String branchId;

  /// Profile picture: a web address, or a data: URI in demo mode.
  final String? photoUrl;

  /// Owner only: where the nightly report goes, and whether it is sent.
  final String email;
  final bool dailyReport;

  /// Owner only: a short note about themselves.
  final String about;

  AppUser copyWith({
    String? name,
    String? language,
    bool? promotionsOptIn,
    String? photoUrl,
    bool clearPhoto = false,
    String? email,
    bool? dailyReport,
    String? about,
  }) => AppUser(
    id: id,
    name: name ?? this.name,
    phone: phone,
    role: role,
    language: language ?? this.language,
    barberId: barberId,
    promotionsOptIn: promotionsOptIn ?? this.promotionsOptIn,
    referralCode: referralCode,
    noShows: noShows,
    branchId: branchId,
    photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
    email: email ?? this.email,
    dailyReport: dailyReport ?? this.dailyReport,
    about: about ?? this.about,
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'phone': phone,
    'photoUrl': photoUrl,
    'role': role.name,
    'language': language,
    'barberId': barberId,
    'promotionsOptIn': promotionsOptIn,
  };

  factory AppUser.fromMap(String id, Map<String, Object?> m) => AppUser(
    id: id,
    name: (m['name'] as String?) ?? '',
    phone: (m['phone'] as String?) ?? '',
    role: roleFromName(m['role'] as String?),
    language: (m['language'] as String?) ?? 'en',
    barberId: m['barberId'] as String?,
    promotionsOptIn: (m['promotionsOptIn'] as bool?) ?? true,
    referralCode: m['referralCode'] as String?,
    noShows: (m['noShows'] as num?)?.toInt() ?? 0,
    branchId: (m['branchId'] as String?) ?? 'main',
    photoUrl: m['photoUrl'] as String?,
    email: (m['email'] as String?) ?? '',
    dailyReport: (m['dailyReport'] as bool?) ?? true,
    about: (m['about'] as String?) ?? '',
  );
}

class Service {
  const Service({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.price,
    required this.minutes,
    this.active = true,
  });

  final String id;
  final String nameEn;
  final String nameUr;
  final int price;
  final int minutes;
  final bool active;

  String name(String lang) => lang == 'ur' ? nameUr : nameEn;

  Map<String, Object?> toMap() => {
    'nameEn': nameEn,
    'nameUr': nameUr,
    'price': price,
    'minutes': minutes,
    'active': active,
  };

  factory Service.fromMap(String id, Map<String, Object?> m) => Service(
    id: id,
    nameEn: (m['nameEn'] as String?) ?? '',
    nameUr: (m['nameUr'] as String?) ?? '',
    price: (m['price'] as num?)?.toInt() ?? 0,
    minutes: (m['minutes'] as num?)?.toInt() ?? 30,
    active: (m['active'] as bool?) ?? true,
  );
}

class Barber {
  const Barber({
    required this.id,
    required this.name,
    this.chair = 0,
    this.active = true,
    this.onBreak = false,
    this.rating = 0,
    this.branchId = 'main',
    this.photoUrl,
  });

  final String id;
  final String name;
  final String? photoUrl;

  /// Chair number 1 to 3; 0 means not assigned today.
  final int chair;
  final bool active;
  final bool onBreak;
  final double rating;
  final String branchId;

  Barber copyWith({bool? onBreak, int? chair, String? photoUrl, bool clearPhoto = false}) => Barber(
    id: id,
    name: name,
    chair: chair ?? this.chair,
    active: active,
    onBreak: onBreak ?? this.onBreak,
    rating: rating,
    branchId: branchId,
    photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'chair': chair,
    'active': active,
    'onBreak': onBreak,
    'rating': rating,
    'branchId': branchId,
    'photoUrl': photoUrl,
  };

  factory Barber.fromMap(String id, Map<String, Object?> m) => Barber(
    id: id,
    name: (m['name'] as String?) ?? '',
    chair: (m['chair'] as num?)?.toInt() ?? 0,
    active: (m['active'] as bool?) ?? true,
    onBreak: (m['onBreak'] as bool?) ?? false,
    rating: (m['rating'] as num?)?.toDouble() ?? 0,
    branchId: (m['branchId'] as String?) ?? 'main',
    photoUrl: m['photoUrl'] as String?,
  );
}

class Booking {
  const Booking({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.serviceIds,
    required this.start,
    required this.minutes,
    this.barberId,
    this.status = BookingStatus.booked,
    this.source = BookingSource.app,
    this.notes = '',
    this.forFamilyMember,
    this.queuedAt,
    this.startedAt,
    this.deposit = 0,
    this.depositPaid = false,
    this.branchId = 'main',
  });

  final String id;
  final String customerId;
  final String customerName;
  final List<String> serviceIds;

  /// Slot start for a booking, or the time the customer joined the queue.
  final DateTime start;
  final int minutes;

  /// null means "any barber, fastest".
  final String? barberId;
  final BookingStatus status;
  final BookingSource source;
  final String notes;
  final String? forFamilyMember;
  final DateTime? queuedAt;
  final DateTime? startedAt;

  /// Deposit asked from repeat no-shows (rupees), and whether it was paid.
  final int deposit;
  final bool depositPaid;
  final String branchId;

  DateTime get end => start.add(Duration(minutes: minutes));

  bool get isOpen =>
      status == BookingStatus.booked || status == BookingStatus.queued || status == BookingStatus.inChair;

  Booking copyWith({
    BookingStatus? status,
    String? barberId,
    DateTime? startedAt,
    DateTime? start,
    bool? depositPaid,
  }) => Booking(
    id: id,
    customerId: customerId,
    customerName: customerName,
    serviceIds: serviceIds,
    start: start ?? this.start,
    minutes: minutes,
    barberId: barberId ?? this.barberId,
    status: status ?? this.status,
    source: source,
    notes: notes,
    forFamilyMember: forFamilyMember,
    queuedAt: queuedAt,
    startedAt: startedAt ?? this.startedAt,
    deposit: deposit,
    depositPaid: depositPaid ?? this.depositPaid,
    branchId: branchId,
  );

  Map<String, Object?> toMap() => {
    'customerId': customerId,
    'customerName': customerName,
    'serviceIds': serviceIds,
    'start': start,
    'minutes': minutes,
    'barberId': barberId,
    'status': status.name,
    'source': source.name,
    'notes': notes,
    'forFamilyMember': forFamilyMember,
    'queuedAt': queuedAt,
    'startedAt': startedAt,
    'deposit': deposit,
    'depositPaid': depositPaid,
    'branchId': branchId,
  };

  factory Booking.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => Booking(
    id: id,
    customerId: (m['customerId'] as String?) ?? '',
    customerName: (m['customerName'] as String?) ?? '',
    serviceIds: ((m['serviceIds'] as List?) ?? const []).cast<String>(),
    start: toDate(m['start']) ?? DateTime.now(),
    minutes: (m['minutes'] as num?)?.toInt() ?? 30,
    barberId: m['barberId'] as String?,
    status: _enumByName(BookingStatus.values, m['status'], BookingStatus.booked),
    source: _enumByName(BookingSource.values, m['source'], BookingSource.app),
    notes: (m['notes'] as String?) ?? '',
    forFamilyMember: m['forFamilyMember'] as String?,
    queuedAt: toDate(m['queuedAt']),
    startedAt: toDate(m['startedAt']),
    deposit: (m['deposit'] as num?)?.toInt() ?? 0,
    depositPaid: (m['depositPaid'] as bool?) ?? false,
    branchId: (m['branchId'] as String?) ?? 'main',
  );
}

class BillLine {
  const BillLine({required this.serviceId, required this.name, required this.price});
  final String serviceId;
  final String name;
  final int price;

  Map<String, Object?> toMap() => {'serviceId': serviceId, 'name': name, 'price': price};
  factory BillLine.fromMap(Map<String, Object?> m) => BillLine(
    serviceId: (m['serviceId'] as String?) ?? '',
    name: (m['name'] as String?) ?? '',
    price: (m['price'] as num?)?.toInt() ?? 0,
  );
}

class Bill {
  const Bill({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.barberId,
    required this.lines,
    required this.discount,
    required this.method,
    required this.createdAt,
    required this.createdBy,
    this.bookingId,
    this.tip = 0,
    this.freeCutRedeemed = false,
    this.voided = false,
    this.branchId = 'main',
    this.membershipCovered = 0,
    this.paymentRef = '',
  });

  final String id;
  final String? bookingId;
  final String customerId;
  final String customerName;
  final String barberId;
  final List<BillLine> lines;
  final int discount;
  final PaymentMethod method;
  final DateTime createdAt;
  final String createdBy;
  final int tip;
  final bool freeCutRedeemed;
  final bool voided;
  final String branchId;

  /// Part of the discount paid for by the customer's membership.
  final int membershipCovered;

  /// Transaction ID or card slip number for money that is not cash.
  final String paymentRef;

  int get subtotal => lines.fold(0, (sum, l) => sum + l.price);
  int get total => (subtotal - discount).clamp(0, subtotal);

  Map<String, Object?> toMap() => {
    'bookingId': bookingId,
    'customerId': customerId,
    'customerName': customerName,
    'barberId': barberId,
    'lines': lines.map((l) => l.toMap()).toList(),
    'discount': discount,
    'method': method.name,
    'createdAt': createdAt,
    'createdBy': createdBy,
    'tip': tip,
    'freeCutRedeemed': freeCutRedeemed,
    'voided': voided,
    'branchId': branchId,
    'membershipCovered': membershipCovered,
    'paymentRef': paymentRef,
    'subtotal': subtotal,
    'total': total,
  };

  factory Bill.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => Bill(
    id: id,
    bookingId: m['bookingId'] as String?,
    customerId: (m['customerId'] as String?) ?? '',
    customerName: (m['customerName'] as String?) ?? '',
    barberId: (m['barberId'] as String?) ?? '',
    lines: ((m['lines'] as List?) ?? const [])
        .map((e) => BillLine.fromMap((e as Map).cast<String, Object?>()))
        .toList(),
    discount: (m['discount'] as num?)?.toInt() ?? 0,
    method: _enumByName(PaymentMethod.values, m['method'], PaymentMethod.cash),
    createdAt: toDate(m['createdAt']) ?? DateTime.now(),
    createdBy: (m['createdBy'] as String?) ?? '',
    tip: (m['tip'] as num?)?.toInt() ?? 0,
    freeCutRedeemed: (m['freeCutRedeemed'] as bool?) ?? false,
    voided: (m['voided'] as bool?) ?? false,
    branchId: (m['branchId'] as String?) ?? 'main',
    membershipCovered: (m['membershipCovered'] as num?)?.toInt() ?? 0,
    paymentRef: (m['paymentRef'] as String?) ?? '',
  );
}

class LoyaltyCard {
  const LoyaltyCard({
    required this.customerId,
    this.stamps = 0,
    this.freeCuts = 0,
    this.visits = 0,
    this.credit = 0,
    this.referredBy,
  });
  final String customerId;

  /// Stamps towards the next free cut (0 to 9).
  final int stamps;

  /// Free cuts earned and not yet used.
  final int freeCuts;
  final int visits;

  /// Rupees off the next bill (referral rewards).
  final int credit;

  /// Referral code this customer joined with, if any.
  final String? referredBy;

  LoyaltyCard copyWith({int? stamps, int? freeCuts, int? visits, int? credit, String? referredBy}) => LoyaltyCard(
    customerId: customerId,
    stamps: stamps ?? this.stamps,
    freeCuts: freeCuts ?? this.freeCuts,
    visits: visits ?? this.visits,
    credit: credit ?? this.credit,
    referredBy: referredBy ?? this.referredBy,
  );

  factory LoyaltyCard.fromMap(String id, Map<String, Object?> m) => LoyaltyCard(
    customerId: id,
    stamps: (m['stamps'] as num?)?.toInt() ?? 0,
    freeCuts: (m['freeCuts'] as num?)?.toInt() ?? 0,
    visits: (m['visits'] as num?)?.toInt() ?? 0,
    credit: (m['credit'] as num?)?.toInt() ?? 0,
    referredBy: m['referredBy'] as String?,
  );
}

class CashSession {
  const CashSession({
    required this.day,
    required this.openingCash,
    this.countedCash,
    this.expectedCash,
    this.closedAt,
    this.closedBy,
    this.photoPath,
  });

  /// yyyy-MM-dd
  final String day;
  final int openingCash;
  final int? countedCash;
  final int? expectedCash;
  final DateTime? closedAt;
  final String? closedBy;
  final String? photoPath;

  bool get isClosed => closedAt != null;
  int? get difference => (countedCash == null || expectedCash == null) ? null : countedCash! - expectedCash!;

  factory CashSession.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => CashSession(
    day: id,
    openingCash: (m['openingCash'] as num?)?.toInt() ?? 0,
    countedCash: (m['countedCash'] as num?)?.toInt(),
    expectedCash: (m['expectedCash'] as num?)?.toInt(),
    closedAt: toDate(m['closedAt']),
    closedBy: m['closedBy'] as String?,
    photoPath: m['photoPath'] as String?,
  );
}

class ApprovalRequest {
  const ApprovalRequest({
    required this.id,
    required this.type,
    required this.summary,
    required this.requestedBy,
    required this.createdAt,
    this.amount = 0,
    this.reason = '',
    this.status = ApprovalStatus.pending,
    this.refId,
    this.decisionNote = '',
  });

  final String id;
  final ApprovalType type;
  final String summary;
  final String requestedBy;
  final DateTime createdAt;
  final int amount;
  final String reason;
  final ApprovalStatus status;

  /// The bill, booking or staff id the request is about.
  final String? refId;

  /// Why the owner said no (shown to the person who asked).
  final String decisionNote;

  ApprovalRequest copyWith({ApprovalStatus? status, String? decisionNote}) => ApprovalRequest(
    id: id,
    type: type,
    summary: summary,
    requestedBy: requestedBy,
    createdAt: createdAt,
    amount: amount,
    reason: reason,
    status: status ?? this.status,
    refId: refId,
    decisionNote: decisionNote ?? this.decisionNote,
  );

  factory ApprovalRequest.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) =>
      ApprovalRequest(
        id: id,
        type: _enumByName(ApprovalType.values, m['type'], ApprovalType.discount),
        summary: (m['summary'] as String?) ?? '',
        requestedBy: (m['requestedBy'] as String?) ?? '',
        createdAt: toDate(m['createdAt']) ?? DateTime.now(),
        amount: (m['amount'] as num?)?.toInt() ?? 0,
        reason: (m['reason'] as String?) ?? '',
        status: _enumByName(ApprovalStatus.values, m['status'], ApprovalStatus.pending),
        refId: m['refId'] as String?,
        decisionNote: (m['decisionNote'] as String?) ?? '',
      );
}

class ShopAlert {
  const ShopAlert({required this.id, required this.kind, required this.message, required this.createdAt});
  final String id;
  final AlertKind kind;
  final String message;
  final DateTime createdAt;

  factory ShopAlert.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => ShopAlert(
    id: id,
    kind: _enumByName(AlertKind.values, m['kind'], AlertKind.lowRating),
    message: (m['message'] as String?) ?? '',
    createdAt: toDate(m['createdAt']) ?? DateTime.now(),
  );
}

/// Limits and rules the admin controls in Settings. Defaults follow the plan.
class ShopSettings {
  const ShopSettings({
    this.openHour = 10,
    this.closeHour = 22,
    this.slotMinutes = 15,
    this.chairs = 3,
    this.partnerDiscountLimit = 300,
    this.partnerAdvanceLimit = 5000,
    this.partnerPurchaseLimit = 3000,
    this.cashDifferenceAlert = 500,
    this.stampsForFreeCut = 10,
    this.cancelCutoffHours = 2,
    this.barberEditWindowMinutes = 10,
    this.referralReward = 200,
    this.depositAmount = 300,
    this.noShowsForDeposit = 2,
    this.accountTitle = '',
    this.jazzCashNumber = '',
    this.easypaisaNumber = '',
    this.raastId = '',
    this.bankName = '',
    this.iban = '',
    this.cardMachine = '',
    this.holidays = const [],
  });

  /// Days the shop is closed (Eid, holidays), as "YYYY-MM-DD". No bookings.
  final List<String> holidays;

  bool closedOn(DateTime day) {
    String two(int n) => n.toString().padLeft(2, '0');
    return holidays.contains('${day.year}-${two(day.month)}-${two(day.day)}');
  }

  final int openHour;
  final int closeHour;
  final int slotMinutes;
  final int chairs;
  final int partnerDiscountLimit;
  final int partnerAdvanceLimit;
  final int partnerPurchaseLimit;
  final int cashDifferenceAlert;
  final int stampsForFreeCut;
  final int cancelCutoffHours;
  final int barberEditWindowMinutes;
  final int referralReward;
  final int depositAmount;
  final int noShowsForDeposit;

  /// Where customers send money when they don't pay cash. Set by the owner.
  final String accountTitle;
  final String jazzCashNumber;
  final String easypaisaNumber;

  /// Raast ID: the mobile number (or IBAN) the shop's bank account is linked to.
  final String raastId;
  final String bankName;
  final String iban;

  /// Name of the card machine's bank (empty if the shop has none yet).
  final String cardMachine;

  /// The account details to show for [m], or empty when none are set.
  List<(String, String)> accountFor(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => const [],
    PaymentMethod.jazzCash => [if (jazzCashNumber.isNotEmpty) ('JazzCash', jazzCashNumber)],
    PaymentMethod.easypaisa => [if (easypaisaNumber.isNotEmpty) ('Easypaisa', easypaisaNumber)],
    PaymentMethod.raast => [
      if (raastId.isNotEmpty) ('Raast ID', raastId),
      if (bankName.isNotEmpty) ('Bank', bankName),
      if (iban.isNotEmpty) ('IBAN', iban),
    ],
    PaymentMethod.card => [if (cardMachine.isNotEmpty) ('Card machine', cardMachine)],
  };

  Map<String, Object?> paymentAccountsMap() => {
    'accountTitle': accountTitle,
    'jazzCashNumber': jazzCashNumber,
    'easypaisaNumber': easypaisaNumber,
    'raastId': raastId,
    'bankName': bankName,
    'iban': iban,
    'cardMachine': cardMachine,
  };

  ShopSettings withPaymentAccounts(Map<String, String> a) => ShopSettings.fromMap({...toMap(), ...a});

  Map<String, Object?> toMap() => {
    'openHour': openHour,
    'closeHour': closeHour,
    'slotMinutes': slotMinutes,
    'chairs': chairs,
    'partnerDiscountLimit': partnerDiscountLimit,
    'partnerAdvanceLimit': partnerAdvanceLimit,
    'partnerPurchaseLimit': partnerPurchaseLimit,
    'cashDifferenceAlert': cashDifferenceAlert,
    'stampsForFreeCut': stampsForFreeCut,
    'cancelCutoffHours': cancelCutoffHours,
    'barberEditWindowMinutes': barberEditWindowMinutes,
    'referralReward': referralReward,
    'depositAmount': depositAmount,
    'noShowsForDeposit': noShowsForDeposit,
    'holidays': holidays,
    ...paymentAccountsMap(),
  };

  factory ShopSettings.fromMap(Map<String, Object?> m) {
    int v(String k, int d) => (m[k] as num?)?.toInt() ?? d;
    const d = ShopSettings();
    return ShopSettings(
      openHour: v('openHour', d.openHour),
      closeHour: v('closeHour', d.closeHour),
      slotMinutes: v('slotMinutes', d.slotMinutes),
      chairs: v('chairs', d.chairs),
      partnerDiscountLimit: v('partnerDiscountLimit', d.partnerDiscountLimit),
      partnerAdvanceLimit: v('partnerAdvanceLimit', d.partnerAdvanceLimit),
      partnerPurchaseLimit: v('partnerPurchaseLimit', d.partnerPurchaseLimit),
      cashDifferenceAlert: v('cashDifferenceAlert', d.cashDifferenceAlert),
      stampsForFreeCut: v('stampsForFreeCut', d.stampsForFreeCut),
      cancelCutoffHours: v('cancelCutoffHours', d.cancelCutoffHours),
      barberEditWindowMinutes: v('barberEditWindowMinutes', d.barberEditWindowMinutes),
      referralReward: v('referralReward', d.referralReward),
      depositAmount: v('depositAmount', d.depositAmount),
      noShowsForDeposit: v('noShowsForDeposit', d.noShowsForDeposit),
      accountTitle: (m['accountTitle'] as String?) ?? '',
      jazzCashNumber: (m['jazzCashNumber'] as String?) ?? '',
      easypaisaNumber: (m['easypaisaNumber'] as String?) ?? '',
      raastId: (m['raastId'] as String?) ?? '',
      bankName: (m['bankName'] as String?) ?? '',
      iban: (m['iban'] as String?) ?? '',
      cardMachine: (m['cardMachine'] as String?) ?? '',
      holidays: ((m['holidays'] as List?) ?? const []).map((e) => '$e').toList(),
    );
  }
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.note,
    required this.createdAt,
    this.pending = false,
  });
  final String id;
  final int amount;
  final String note;
  final DateTime createdAt;
  final bool pending;

  factory Expense.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => Expense(
    id: id,
    amount: (m['amount'] as num?)?.toInt() ?? 0,
    note: (m['note'] as String?) ?? '',
    createdAt: toDate(m['createdAt']) ?? DateTime.now(),
    pending: m['status'] == 'pending',
  );
}

/// A WhatsApp chat the AI assistant handed over to a person.
class ChatHandover {
  const ChatHandover({
    required this.id,
    required this.customerName,
    required this.lastMessage,
    required this.createdAt,
  });
  final String id;
  final String customerName;
  final String lastMessage;
  final DateTime createdAt;

  factory ChatHandover.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => ChatHandover(
    id: id,
    customerName: (m['customerName'] as String?) ?? '',
    lastMessage: (m['lastMessage'] as String?) ?? '',
    createdAt: toDate(m['updatedAt']) ?? DateTime.now(),
  );
}
