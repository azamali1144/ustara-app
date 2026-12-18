import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import 'backend.dart';

/// Overridden in main() with the demo or Firebase backend.
final backendProvider = Provider<Backend>((ref) => throw UnimplementedError('backendProvider not set'));

/// The clock, so tests can freeze time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final sessionProvider = StreamProvider<AppUser?>((ref) => ref.watch(backendProvider).watchSession());

final servicesProvider = StreamProvider<List<Service>>((ref) => ref.watch(backendProvider).watchServices());
final barbersProvider = StreamProvider<List<Barber>>((ref) => ref.watch(backendProvider).watchBarbers());
final settingsProvider = StreamProvider<ShopSettings>((ref) => ref.watch(backendProvider).watchSettings());

DateTime _today(Ref ref) {
  final n = ref.watch(clockProvider)();
  return DateTime(n.year, n.month, n.day);
}

final bookingsForDayProvider = StreamProvider.family<List<Booking>, DateTime>(
  (ref, day) => ref.watch(backendProvider).watchBookingsForDay(day),
);

final todayBookingsProvider = StreamProvider<List<Booking>>(
  (ref) => ref.watch(backendProvider).watchBookingsForDay(_today(ref)),
);

final todayBillsProvider = StreamProvider<List<Bill>>(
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
