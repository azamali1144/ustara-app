import 'models.dart';

/// Pure scheduling helpers: free slots across chairs, fastest barber,
/// queue position and wait time. Used by both backends and unit tested.

int totalMinutes(Iterable<String> serviceIds, Map<String, Service> services) {
  final m = serviceIds.fold<int>(0, (sum, id) => sum + (services[id]?.minutes ?? 0));
  return m == 0 ? 30 : m;
}

int totalPrice(Iterable<String> serviceIds, Map<String, Service> services) =>
    serviceIds.fold<int>(0, (sum, id) => sum + (services[id]?.price ?? 0));

bool _overlaps(DateTime aStart, DateTime aEnd, DateTime bStart, DateTime bEnd) =>
    aStart.isBefore(bEnd) && bStart.isBefore(aEnd);

/// Bookings that hold a barber's time (queued walk-ins are placed separately).
Iterable<Booking> _blocking(Iterable<Booking> bookings) =>
    bookings.where((b) => b.status == BookingStatus.booked || b.status == BookingStatus.inChair);

bool barberFreeAt({
  required String barberId,
  required DateTime start,
  required int minutes,
  required Iterable<Booking> bookings,
}) {
  final end = start.add(Duration(minutes: minutes));
  return !_blocking(bookings).any((b) => b.barberId == barberId && _overlaps(start, end, b.start, b.end));
}

/// Slot start times on [day] where the chosen barber (or, when [barberId] is
/// null, at least one active barber) is free for [minutes].
List<DateTime> freeSlots({
  required DateTime day,
  required int minutes,
  required List<Barber> barbers,
  required List<Booking> bookings,
  required ShopSettings settings,
  required DateTime now,
  String? barberId,
}) {
  final candidates = barbers.where((b) => b.active && (barberId == null || b.id == barberId)).toList();
  final open = DateTime(day.year, day.month, day.day, settings.openHour);
  final close = DateTime(day.year, day.month, day.day, settings.closeHour);
  final slots = <DateTime>[];
  for (
    var t = open;
    !t.add(Duration(minutes: minutes)).isAfter(close);
    t = t.add(Duration(minutes: settings.slotMinutes))
  ) {
    if (t.isBefore(now)) continue;
    if (candidates.any((b) => barberFreeAt(barberId: b.id, start: t, minutes: minutes, bookings: bookings))) {
      slots.add(t);
    }
  }
  return slots;
}

/// Picks the active barber with the fewest booked minutes on that day among
/// those free at [start]. Returns null if nobody is free.
String? fastestBarber({
  required DateTime start,
  required int minutes,
  required List<Barber> barbers,
  required List<Booking> bookings,
}) {
  final free = barbers
      .where((b) => b.active && !b.onBreak)
      .where((b) => barberFreeAt(barberId: b.id, start: start, minutes: minutes, bookings: bookings))
      .toList();
  if (free.isEmpty) return null;
  int load(String id) => _blocking(bookings).where((b) => b.barberId == id).fold(0, (s, b) => s + b.minutes);
  free.sort((a, b) => load(a.id).compareTo(load(b.id)));
  return free.first.id;
}

/// The walk-in queue for today, oldest first.
List<Booking> queueOrder(Iterable<Booking> bookings) {
  final q = bookings.where((b) => b.status == BookingStatus.queued).toList()
    ..sort((a, b) => (a.queuedAt ?? a.start).compareTo(b.queuedAt ?? b.start));
  return q;
}

/// Estimated wait in minutes before the person at [position] (0-based) in the
/// queue gets a chair. Each chair frees up when its current client finishes;
/// queued clients take the next free chair in order.
int estimateWaitMinutes({
  required int position,
  required List<Booking> queue,
  required List<Booking> inChair,
  required int activeChairs,
  required DateTime now,
}) {
  if (activeChairs <= 0) return 0;
  // Minutes until each chair is free.
  final chairs = List<int>.filled(activeChairs, 0);
  for (var i = 0; i < inChair.length && i < activeChairs; i++) {
    final b = inChair[i];
    final started = b.startedAt ?? b.start;
    final left = b.minutes - now.difference(started).inMinutes;
    chairs[i] = left < 0 ? 0 : left;
  }
  for (var i = 0; i < position && i < queue.length; i++) {
    chairs.sort();
    chairs[0] += queue[i].minutes;
  }
  chairs.sort();
  return chairs.first;
}

/// Chair for a newly added barber: one after the highest chair in use.
int nextChair(Iterable<Barber> barbers) =>
    barbers.where((b) => b.active).fold<int>(0, (m, b) => b.chair > m ? b.chair : m) + 1;
