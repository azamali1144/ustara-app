import 'models.dart';

/// What a staff member did, in the order it happened. Written by the server
/// for every action, so the owner sees the whole day without anyone typing.
enum ActivityKind {
  checkIn,
  checkOut,
  breakStart,
  breakEnd,
  clientStart,
  clientDone,
  payment,
  walkIn,
  booking,
  noShow,
  cancel,
  move,
  voidBill,
  lowStock,
  leaveRequest,
  advanceRequest,
  expense,
  approval,
  cashOpen,
  cashClose,
  stock,
  voice,
  membership,
  deposit,
  package,
  other,
}

class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.at,
    required this.kind,
    required this.actorId,
    required this.actorName,
    required this.actorRole,
    this.barberId,
    this.forBarberId,
    this.customerName = '',
    this.bookingId,
    this.serviceIds = const [],
    this.amount = 0,
    this.method,
    this.note = '',
    this.minutes,
    this.waitedMinutes,
    this.byOwner = false,
  });

  final String id;
  final DateTime at;
  final ActivityKind kind;
  final String actorId;
  final String actorName;
  final Role actorRole;

  /// The actor's own barber profile, if they cut hair.
  final String? barberId;

  /// The barber the action was about (a partner can start a client for Ali).
  final String? forBarberId;
  final String customerName;
  final String? bookingId;
  final List<String> serviceIds;
  final int amount;
  final PaymentMethod? method;
  final String note;

  /// How long the service took (on clientDone) and how long the customer
  /// had waited (on clientStart).
  final int? minutes;
  final int? waitedMinutes;

  /// Done by the owner on this person's behalf (Backoffice > Act as).
  final bool byOwner;

  /// Whose work this was: the barber served, else the person who acted.
  String get workerKey => forBarberId ?? barberId ?? actorId;

  factory ActivityEvent.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => ActivityEvent(
    id: id,
    at: toDate(m['at']) ?? DateTime.now(),
    kind: ActivityKind.values.firstWhere((k) => k.name == m['kind'], orElse: () => ActivityKind.other),
    actorId: (m['actorId'] as String?) ?? '',
    actorName: (m['actorName'] as String?) ?? '',
    actorRole: roleFromName(m['actorRole'] as String?),
    barberId: m['barberId'] as String?,
    forBarberId: m['forBarberId'] as String?,
    customerName: (m['customerName'] as String?) ?? '',
    bookingId: m['bookingId'] as String?,
    serviceIds: ((m['serviceIds'] as List?) ?? const []).cast<String>(),
    amount: (m['amount'] as num?)?.toInt() ?? 0,
    method: PaymentMethod.values.where((p) => p.name == m['method']).firstOrNull,
    note: (m['note'] as String?) ?? '',
    minutes: (m['minutes'] as num?)?.toInt(),
    waitedMinutes: (m['waitedMinutes'] as num?)?.toInt(),
    byOwner: m['byOwner'] != null,
  );
}

/// Arrival and leaving as the server saw them: the first and last time the
/// person's phone did anything at the shop, plus taps on "I'm in"/"I'm leaving".
class AttendanceRecord {
  const AttendanceRecord({
    required this.uid,
    required this.name,
    required this.role,
    required this.firstSeen,
    required this.lastSeen,
    this.barberId,
    this.checkedIn,
    this.checkedOut,
  });
  final String uid;
  final String name;
  final Role role;
  final String? barberId;
  final DateTime firstSeen;
  final DateTime lastSeen;
  final DateTime? checkedIn;
  final DateTime? checkedOut;

  factory AttendanceRecord.fromMap(Map<String, Object?> m, DateTime? Function(Object?) toDate) => AttendanceRecord(
    uid: (m['uid'] as String?) ?? '',
    name: (m['name'] as String?) ?? '',
    role: roleFromName(m['role'] as String?),
    barberId: m['barberId'] as String?,
    firstSeen: toDate(m['firstSeen']) ?? DateTime.now(),
    lastSeen: toDate(m['lastSeen']) ?? DateTime.now(),
    checkedIn: toDate(m['checkedIn']),
    checkedOut: toDate(m['checkedOut']),
  );
}

/// One person's day, worked out from their attendance and activity.
class StaffDay {
  const StaffDay({
    required this.name,
    required this.role,
    required this.arrived,
    required this.left,
    required this.stillHere,
    required this.presentMinutes,
    required this.servingMinutes,
    required this.breakMinutes,
    required this.clients,
    required this.sales,
    required this.averageServiceMinutes,
    required this.longestCustomerWait,
    required this.late,
  });
  final String name;
  final Role role;
  final DateTime? arrived;
  final DateTime? left;
  final bool stillHere;
  final int presentMinutes;
  final int servingMinutes;
  final int breakMinutes;
  final int clients;
  final int sales;
  final int averageServiceMinutes;
  final int longestCustomerWait;

  /// Arrived more than 15 minutes after opening.
  final bool late;

  /// At the shop, not with a client and not on a break: free for walk-ins.
  int get waitingMinutes => (presentMinutes - servingMinutes - breakMinutes).clamp(0, presentMinutes);
}

/// Minutes until the person counts as gone if their phone goes quiet and they
/// did not tap "I'm leaving".
const quietMinutesToLeave = 90;

StaffDay staffDay({
  required String name,
  required Role role,
  required AttendanceRecord? attendance,
  required List<ActivityEvent> events,
  required DateTime now,
  required int openHour,
}) {
  final sorted = [...events]..sort((a, b) => a.at.compareTo(b.at));
  final arrived = attendance?.checkedIn ?? attendance?.firstSeen ?? sorted.firstOrNull?.at;
  final lastSeen = attendance?.lastSeen ?? sorted.lastOrNull?.at;
  final out = attendance?.checkedOut;
  final quiet = lastSeen != null && now.difference(lastSeen).inMinutes > quietMinutesToLeave;
  final stillHere = arrived != null && out == null && !quiet;
  final left = arrived == null ? null : (out ?? (quiet ? lastSeen : null));
  final end = left ?? now;
  final present = arrived == null ? 0 : end.difference(arrived).inMinutes.clamp(0, 24 * 60);

  var serving = 0;
  var breaks = 0;
  var clients = 0;
  var sales = 0;
  var longestWait = 0;
  final durations = <int>[];
  final started = <String, DateTime>{};
  DateTime? breakFrom;
  for (final e in sorted) {
    switch (e.kind) {
      case ActivityKind.clientStart:
        started[e.bookingId ?? e.customerName] = e.at;
        if ((e.waitedMinutes ?? 0) > longestWait) longestWait = e.waitedMinutes!;
      case ActivityKind.clientDone:
        final from = started.remove(e.bookingId ?? e.customerName);
        final m = e.minutes ?? (from == null ? null : e.at.difference(from).inMinutes);
        if (m != null) {
          serving += m;
          durations.add(m);
        }
        clients++;
      case ActivityKind.payment:
        sales += e.amount;
        // A bill without "Done" first still means a client was served.
        if (!sorted.any(
          (x) => x.kind == ActivityKind.clientDone && x.bookingId == e.bookingId && e.bookingId != null,
        )) {
          clients++;
          final from = started.remove(e.bookingId ?? e.customerName);
          if (from != null) {
            final m = e.at.difference(from).inMinutes;
            serving += m;
            durations.add(m);
          }
        }
      case ActivityKind.breakStart:
        breakFrom = e.at;
      case ActivityKind.breakEnd:
        if (breakFrom != null) breaks += e.at.difference(breakFrom).inMinutes;
        breakFrom = null;
      default:
        break;
    }
  }
  for (final from in started.values) {
    serving += end.difference(from).inMinutes.clamp(0, 240);
  }
  if (breakFrom != null) breaks += end.difference(breakFrom).inMinutes.clamp(0, 240);
  final opening = arrived == null ? null : DateTime(arrived.year, arrived.month, arrived.day, openHour);
  return StaffDay(
    name: name,
    role: role,
    arrived: arrived,
    left: left,
    stillHere: stillHere,
    presentMinutes: present,
    servingMinutes: serving.clamp(0, present == 0 ? serving : present),
    breakMinutes: breaks,
    clients: clients,
    sales: sales,
    averageServiceMinutes: durations.isEmpty ? 0 : durations.reduce((a, b) => a + b) ~/ durations.length,
    longestCustomerWait: longestWait,
    late: opening != null && arrived!.difference(opening).inMinutes > 15,
  );
}

/// A customer's rating and comment, for the owner's review helper.
class Review {
  const Review({
    required this.id,
    required this.stars,
    required this.comment,
    required this.customerName,
    required this.createdAt,
    this.barberId,
    this.reply = '',
  });
  final String id;
  final int stars;
  final String comment;
  final String customerName;
  final DateTime createdAt;
  final String? barberId;
  final String reply;

  factory Review.fromMap(String id, Map<String, Object?> m, DateTime? Function(Object?) toDate) => Review(
    id: id,
    stars: (m['stars'] as num?)?.toInt() ?? 0,
    comment: (m['comment'] as String?) ?? '',
    customerName: (m['customerName'] as String?) ?? '',
    createdAt: toDate(m['createdAt']) ?? DateTime.now(),
    barberId: m['barberId'] as String?,
    reply: (m['reply'] as String?) ?? '',
  );
}

/// Just enough about a staff member to list them.
class AppUserLite {
  const AppUserLite({required this.id, required this.name, required this.role, this.barberId, this.photoUrl});
  final String id;
  final String name;
  final Role role;
  final String? barberId;
  final String? photoUrl;

  AppUserLite withPhoto(String? url) =>
      AppUserLite(id: id, name: name, role: role, barberId: barberId, photoUrl: url ?? photoUrl);
}

/// The events that belong to [p]'s day: what they did themselves, and work
/// done for their chair by someone else (the partner starting their client).
List<ActivityEvent> activityFor(AppUserLite p, List<ActivityEvent> all) => all
    .where(
      (e) =>
          (p.barberId != null && e.forBarberId == p.barberId) ||
          (e.actorId == p.id &&
              (e.forBarberId == null ||
                  e.forBarberId == p.barberId ||
                  const {
                    ActivityKind.checkIn,
                    ActivityKind.checkOut,
                    ActivityKind.breakStart,
                    ActivityKind.breakEnd,
                  }.contains(e.kind))),
    )
    .toList();
