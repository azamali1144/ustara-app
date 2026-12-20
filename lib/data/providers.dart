import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_config.dart';
import '../domain/control_room.dart';
import '../domain/insights.dart';
import '../domain/models.dart';
import '../domain/team.dart';
import 'backend.dart';

/// Overridden in main() with the demo or Firebase backend.
final backendProvider = Provider<Backend>((ref) => throw UnimplementedError('backendProvider not set'));

/// The clock, so tests can freeze time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final sessionProvider = StreamProvider<AppUser?>((ref) => ref.watch(backendProvider).watchSession());

final servicesProvider = StreamProvider<List<Service>>((ref) => ref.watch(backendProvider).watchServices());

/// Barbers at the current branch.
final barbersProvider = StreamProvider<List<Barber>>((ref) {
  final branch = ref.watch(currentBranchProvider);
  return ref.watch(backendProvider).watchBarbers().map((l) => l.where((b) => b.branchId == branch).toList());
});
final settingsProvider = StreamProvider<ShopSettings>((ref) => ref.watch(backendProvider).watchSettings());

/// Owner control room.
final allServicesProvider = StreamProvider<List<Service>>((ref) => ref.watch(backendProvider).watchAllServices());
final offersProvider = StreamProvider<List<Offer>>((ref) => ref.watch(backendProvider).watchOffers());
final auditProvider = StreamProvider<List<AuditEntry>>((ref) => ref.watch(backendProvider).watchAudit());

DateTime _today(Ref ref) {
  final n = ref.watch(clockProvider)();
  return DateTime(n.year, n.month, n.day);
}

final bookingsForDayProvider = StreamProvider.family<List<Booking>, DateTime>(
  (ref, day) => ref.watch(backendProvider).watchBookingsForDay(day),
);

final todayBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final branch = ref.watch(currentBranchProvider);
  return ref
      .watch(backendProvider)
      .watchBookingsForDay(_today(ref))
      .map((l) => l.where((b) => b.branchId == branch).toList());
});

final todayBillsProvider = StreamProvider<List<Bill>>((ref) {
  final branch = ref.watch(currentBranchProvider);
  return ref
      .watch(backendProvider)
      .watchBillsForDay(_today(ref))
      .map((l) => l.where((b) => b.branchId == branch).toList());
});

/// Every branch's bills today, for the owner's comparison.
final allBranchBillsTodayProvider = StreamProvider<List<Bill>>(
  (ref) => ref.watch(backendProvider).watchBillsForDay(_today(ref)),
);

final todayCashProvider = StreamProvider<CashSession?>(
  (ref) => ref.watch(backendProvider).watchCashSession(_today(ref)),
);

final myBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final user = ref.watch(sessionProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(backendProvider).watchCustomerBookings(user.id);
});

final myBillsProvider = StreamProvider<List<Bill>>((ref) {
  final user = ref.watch(sessionProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(backendProvider).watchCustomerBills(user.id);
});

typedef BillRange = ({DateTime from, DateTime to, String? barberId});

final billsInRangeProvider = StreamProvider.family<List<Bill>, BillRange>(
  (ref, r) => ref.watch(backendProvider).watchBills(r.from, r.to, barberId: r.barberId),
);

final loyaltyProvider = StreamProvider.family<LoyaltyCard, String>(
  (ref, customerId) => ref.watch(backendProvider).watchLoyalty(customerId),
);

final approvalsProvider = StreamProvider<List<ApprovalRequest>>((ref) => ref.watch(backendProvider).watchApprovals());
final alertsProvider = StreamProvider<List<ShopAlert>>((ref) => ref.watch(backendProvider).watchAlerts());

/// Lookup helpers.
final serviceMapProvider = Provider<Map<String, Service>>(
  (ref) => {for (final s in ref.watch(servicesProvider).value ?? const <Service>[]) s.id: s},
);
final barberMapProvider = Provider<Map<String, Barber>>(
  (ref) => {for (final b in ref.watch(barbersProvider).value ?? const <Barber>[]) b.id: b},
);

/// The language chosen before sign-in (the profile's language wins after).
class LocaleController extends Notifier<String> {
  @override
  String build() => 'en';
  void set(String lang) => state = lang;
}

final localeProvider = NotifierProvider<LocaleController, String>(LocaleController.new);

// Stage 2
final stockProvider = StreamProvider((ref) => ref.watch(backendProvider).watchStock());
final payRulesProvider = StreamProvider((ref) => ref.watch(backendProvider).watchPayRules());
final handoversProvider = StreamProvider((ref) => ref.watch(backendProvider).watchHandovers());

typedef DayRange = ({DateTime from, DateTime to});
final expensesProvider = StreamProvider.family(
  (ref, DayRange r) => ref.watch(backendProvider).watchExpenses(r.from, r.to),
);
final paidPayslipsProvider = StreamProvider.family(
  (ref, String month) => ref.watch(backendProvider).watchPaidPayslips(month),
);

// Stage 3
final membershipPlansProvider = StreamProvider((ref) => ref.watch(backendProvider).watchMembershipPlans());
final membershipProvider = StreamProvider.family(
  (ref, String customerId) => ref.watch(backendProvider).watchMembership(customerId),
);
final membershipRequestsProvider = StreamProvider((ref) => ref.watch(backendProvider).watchMembershipRequests());
final packagesProvider = StreamProvider((ref) => ref.watch(backendProvider).watchPackages());
final packageRequestsProvider = StreamProvider((ref) => ref.watch(backendProvider).watchPackageRequests());
final branchesProvider = StreamProvider((ref) => ref.watch(backendProvider).watchBranches());
final todayFootfallProvider = StreamProvider<int?>((ref) => ref.watch(backendProvider).watchFootfall(_today(ref)));

/// Branch the screens show. Staff see their own; the owner can switch.
class BranchController extends Notifier<String?> {
  @override
  String? build() => null;
  void select(String? id) => state = id;
}

final selectedBranchProvider = NotifierProvider<BranchController, String?>(BranchController.new);

final currentBranchProvider = Provider<String>((ref) {
  final user = ref.watch(sessionProvider).value;
  if (user?.role == Role.admin) return ref.watch(selectedBranchProvider) ?? 'main';
  return user?.branchId ?? 'main';
});

// Round 2: team, attendance and reviews ---------------------------------------
final todayAttendanceProvider = StreamProvider<List<AttendanceRecord>>(
  (ref) => ref.watch(backendProvider).watchAttendance(_today(ref)),
);

final todayActivityProvider = StreamProvider<List<ActivityEvent>>(
  (ref) => ref.watch(backendProvider).watchActivity(_today(ref)),
);

final reviewsProvider = StreamProvider<List<Review>>((ref) => ref.watch(backendProvider).watchReviews());

/// Every barber and partner with today's numbers, for the owner's Team tab.
final teamTodayProvider = Provider<List<(AppUserLite, StaffDay)>>((ref) {
  final attendance = ref.watch(todayAttendanceProvider).value ?? const <AttendanceRecord>[];
  final activity = ref.watch(todayActivityProvider).value ?? const <ActivityEvent>[];
  final barbers = ref.watch(barbersProvider).value ?? const <Barber>[];
  final settings = ref.watch(settingsProvider).value ?? const ShopSettings();
  final now = ref.watch(clockProvider)();
  final people = <String, AppUserLite>{};
  for (final a in attendance) {
    people[a.uid] = AppUserLite(id: a.uid, name: a.name, role: a.role, barberId: a.barberId);
  }
  for (final e in activity.where((e) => e.actorRole == Role.barber || e.actorRole == Role.partner)) {
    people.putIfAbsent(
      e.actorId,
      () => AppUserLite(id: e.actorId, name: e.actorName, role: e.actorRole, barberId: e.barberId),
    );
  }
  // Barbers who have not shown up at all today still appear, as absent.
  for (final b in barbers.where((b) => b.active)) {
    if (!people.values.any((p) => p.barberId == b.id)) {
      people['barber:${b.id}'] = AppUserLite(id: 'barber:${b.id}', name: b.name, role: Role.barber, barberId: b.id);
    }
  }
  final photos = {for (final b in barbers) b.id: b.photoUrl};
  return [
    for (final p in people.values)
      (
        p.withPhoto(p.barberId == null ? null : photos[p.barberId]),
        staffDay(
          name: p.name,
          role: p.role,
          attendance: attendance.where((a) => a.uid == p.id).firstOrNull,
          events: activityFor(p, activity),
          now: now,
          openHour: settings.openHour,
        ),
      ),
  ]..sort((a, b) => (a.$2.arrived == null ? 1 : 0).compareTo(b.$2.arrived == null ? 1 : 0));
});

/// The signed-in barber's or partner's own attendance today.
final myAttendanceProvider = StreamProvider<AttendanceRecord?>((ref) {
  final me = ref.watch(sessionProvider).value;
  if (me == null || (me.role != Role.barber && me.role != Role.partner)) return Stream.value(null);
  return ref.watch(backendProvider).watchAttendance(_today(ref), uid: me.id).map((l) => l.firstOrNull);
});

// Voice agent: which tab is showing, and a way to open another one.
class ScreenController extends Notifier<String> {
  @override
  String build() => '';
  void set(String screen) => state = screen;
}

/// The tab the person is looking at, e.g. 'counter'. Sent with voice notes.
final currentScreenProvider = NotifierProvider<ScreenController, String>(ScreenController.new);

class NavRequest {
  NavRequest(this.screen);
  final String screen;
}

class NavController extends Notifier<NavRequest?> {
  @override
  NavRequest? build() => null;
  void go(String screen) => state = NavRequest(screen);
}

/// Set by the voice agent to switch tabs; the shell listens and obeys.
final navRequestProvider = NotifierProvider<NavController, NavRequest?>(NavController.new);

// Owner insights
final customersProvider = StreamProvider<List<CustomerRecord>>((ref) => ref.watch(backendProvider).watchCustomers());
final bookingsBetweenProvider = StreamProvider.family<List<Booking>, DayRange>(
  (ref, r) => ref.watch(backendProvider).watchBookingsBetween(r.from, r.to),
);

// Backoffice
final configProvider = StreamProvider<AppConfig>((ref) => ref.watch(backendProvider).watchConfig());

/// The owner's settings, or the defaults while loading.
final appConfigProvider = Provider<AppConfig>((ref) => ref.watch(configProvider).value ?? const AppConfig());
final staffProvider = StreamProvider<List<AppUser>>((ref) => ref.watch(backendProvider).watchStaff());
