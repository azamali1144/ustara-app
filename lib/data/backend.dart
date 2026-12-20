import '../domain/app_config.dart';
import '../domain/control_room.dart';
import '../domain/growth.dart';
import '../domain/insights.dart';
import '../domain/models.dart';
import '../domain/scale.dart';
import '../domain/team.dart';
import '../domain/voice_action.dart';

/// Everything the screens need from the server. Two implementations:
/// [DemoBackend] (in memory, used until Firebase is configured) and
/// [FirebaseBackend] (Firestore and Auth on the free plan, plus the USTARA server).
abstract class Backend {
  bool get isDemo;

  // Session
  Stream<AppUser?> watchSession();
  /// Sends a sign-in code by SMS (or by email when [byEmail], for people who
  /// saved one). Returns the masked email if it went by email, else null.
  Future<String?> requestOtp(String phone, {bool byEmail = false});
  Future<void> verifyOtp(String code, {String? name});
  Future<void> demoSignIn(Role role);
  Future<void> signOut();
  Future<void> updateProfile({
    String? name,
    String? language,
    bool? promotionsOptIn,
    String? email,
    bool? dailyReport,
    String? about,
  });

  /// Owner: emails today's report (with week and month) right now.
  Future<void> sendReportNow();

  // Catalogue and settings
  Stream<List<Service>> watchServices();
  Stream<List<Barber>> watchBarbers();
  Stream<ShopSettings> watchSettings();
  Future<void> setBarberBreak(String barberId, bool onBreak);

  /// Owner only: JazzCash, Easypaisa, Raast and card details shown at the counter.
  Future<void> updatePaymentAccounts(Map<String, String> accounts);

  // Bookings and queue
  Stream<List<Booking>> watchBookingsForDay(DateTime day);
  Stream<List<Booking>> watchCustomerBookings(String customerId);

  /// Creates a booking at [start]. When [barberId] is null the server picks
  /// the fastest free barber.
  Future<Booking> createBooking({
    required List<String> serviceIds,
    required DateTime start,
    String? barberId,
    String? forFamilyMember,
    String notes = '',
    String? offerCode,
  });

  /// Joins today's walk-in queue (customer) or registers a walk-in at the
  /// counter (partner, with [customerName] and [customerPhone]).
  Future<Booking> joinQueue({
    required List<String> serviceIds,
    String? barberId,
    String? customerName,
    String? customerPhone,
  });

  Future<void> setBookingStatus(String bookingId, BookingStatus status);
  Future<void> moveBooking(String bookingId, String barberId);

  // Billing (server-checked: discounts, stamps, receipts)
  Stream<List<Bill>> watchBillsForDay(DateTime day);
  Stream<List<Bill>> watchCustomerBills(String customerId);

  /// Bills in [from, to). Barbers must pass their own [barberId].
  Stream<List<Bill>> watchBills(DateTime from, DateTime to, {String? barberId});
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
  });
  Future<void> voidBill(String billId, String reason);

  Stream<LoyaltyCard> watchLoyalty(String customerId);
  Future<void> rateVisit(String bookingId, int stars, String comment);

  // Cash drawer
  Stream<CashSession?> watchCashSession(DateTime day);
  Future<void> openDrawer(int openingCash);
  Future<CashSession> closeDrawer(int countedCash, {String? photoPath});

  // Approvals and alerts
  Stream<List<ApprovalRequest>> watchApprovals();

  /// A rejection needs a [note] saying why; the requester sees it.
  Future<void> decideApproval(String id, bool approve, {String note = ''});
  Stream<List<ShopAlert>> watchAlerts();

  // Requests from staff
  Future<void> reportLowStock(String item);
  Future<void> requestLeave(String when);
  Future<void> recordExpense(int amount, String note);

  /// Owner adds any staff; partner adds barbers. They sign in with that phone.
  Future<void> inviteStaff({required String name, required String phone, required Role role, int chair = 0});

  // Stage 2: growth and running the shop
  /// Both people get the referral reward (Rs 200 each by default).
  Future<void> applyReferral(String code);
  Stream<List<StockItem>> watchStock();
  Future<void> addStockItem(String name, int quantity, int reorderAt, {String unit = ''});
  Future<void> adjustStock(String itemId, int delta);
  Stream<List<Expense>> watchExpenses(DateTime from, DateTime to);
  Stream<Map<String, PayRule>> watchPayRules();
  Future<void> setPayRule(String barberId, PayRule rule);
  Future<void> requestAdvance(int amount, String reason);
  Stream<Set<String>> watchPaidPayslips(String month);
  Future<void> markPayslipPaid(String month, Payslip slip);
  Future<String> draftReviewReply(String review, {required String language});
  Stream<List<ChatHandover>> watchHandovers();
  Future<void> resolveHandover(String id);

  // Stage 3: scale
  Stream<List<MembershipPlan>> watchMembershipPlans();
  Stream<Membership?> watchMembership(String customerId);

  /// Customer asks to join; the partner activates it when paid at the counter.
  Future<void> requestMembership(String planId);
  Future<void> activateMembership(String customerId, {required PaymentMethod method});
  Stream<List<Membership>> watchMembershipRequests();

  /// Partner confirms a no-show deposit was received (JazzCash, Easypaisa or cash).
  /// Recorded as a small bill of its own and taken off the final bill.
  Future<void> markDepositPaid(String bookingId, {PaymentMethod method = PaymentMethod.jazzCash});

  /// Owner's free question; answered from the shop's own numbers.
  Future<String> askShop(String question, {required String language});

  Stream<List<ServicePackage>> watchPackages();
  Future<void> requestPackage({
    required String packageId,
    required DateTime date,
    required int people,
    String notes = '',
  });

  /// The customer's own requests, or all of them for the partner and owner.
  Stream<List<PackageRequest>> watchPackageRequests();
  Future<void> quotePackage(String requestId, int quote);
  Future<void> answerPackageQuote(String requestId, {required bool accept});

  /// People counted by the door camera on [day].
  Stream<int?> watchFootfall(DateTime day);

  Stream<List<Branch>> watchBranches();
  Future<void> addBranch(String name, {String address = ''});

  // Round 2: attendance and the owner's activity log
  /// Barber or partner: checkIn, checkOut, breakStart, breakEnd, or seen (sent
  /// quietly when the app opens, so arrival is recorded without a tap).
  Future<void> presence(String kind);

  /// Everyone's attendance (owner), or one person's with [uid].
  Stream<List<AttendanceRecord>> watchAttendance(DateTime day, {String? uid});
  Stream<List<ActivityEvent>> watchActivity(DateTime day);

  /// Customer ratings with comments, newest first (owner).
  Stream<List<Review>> watchReviews();

  /// Profile picture: [bytes] is a small JPEG. Null removes it.
  Future<void> setPhoto(List<int>? bytes);

  // Backoffice: the owner's app settings (switches, phrases, brand, theme,
  // texts). Everyone reads them; only the owner saves.
  Stream<AppConfig> watchConfig();
  Future<void> saveConfig(AppConfig config);

  /// Stores a logo picture and returns its address.
  Future<String> uploadLogo(List<int> bytes);

  /// Owner: a photo for the website gallery. Returns its address.
  Future<String> uploadSitePhoto(List<int> bytes);

  // Owner control room (shop setup, offers, campaigns, exports, audit).
  /// Every service, hidden ones too.
  Stream<List<Service>> watchAllServices();

  /// Adds (empty id) or changes a service; also updates the website.
  Future<void> saveService(Service service);
  Future<void> saveShopSettings(Map<String, int> changes);
  Future<void> saveHolidays(List<String> dates);
  Stream<List<Offer>> watchOffers();
  Future<void> saveOffer(Offer offer);

  /// Customer: checks a code before booking; returns what it gives, e.g. "20% off".
  Future<String> checkOffer(String code);
  Future<CampaignResult> sendCampaign({
    required Audience audience,
    required int days,
    required String title,
    required String body,
    bool sms = false,
  });

  /// A spreadsheet (CSV, opens in Excel) for the range: file name and text.
  Future<({String name, String csv})> exportCsv(ExportKind kind, DateTime from, DateTime to);
  Stream<List<AuditEntry>> watchAudit();

  /// Barbers and partners with their logins, for "Act as".
  Stream<List<AppUser>> watchStaff();
  Future<AppUser?> userById(String id);

  /// The owner works as [user]: the app shows their screens and every action
  /// is saved for them, marked as done by the owner. Null goes back.
  AppUser? get actingAs;
  Future<void> actAs(AppUser? user);

  // Owner insights: every customer with when they registered, and bookings
  // over a period (no-shows, cancellations, walk-ins, waits).
  Stream<List<CustomerRecord>> watchCustomers();
  Stream<List<Booking>> watchBookingsBetween(DateTime from, DateTime to);

  // Voice. [screen] is the tab on show, so short phrases make sense.
  Future<VoiceAction> interpretVoice({String? audioPath, String? text, required String language, String screen = ''});
}

class BackendException implements Exception {
  BackendException(this.message);
  final String message;
  @override
  String toString() => message;
}
