import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/team.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

/// Owner's view of the people: who is in, who is working, who is waiting,
/// and everything each person did today.
class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final team = ref.watch(teamTodayProvider);
    final activity = ref.watch(todayActivityProvider).value ?? const <ActivityEvent>[];
    final present = team.where((t) => t.$2.stillHere).length;
    final waiting = team.fold<int>(0, (s, t) => s + (t.$2.stillHere ? t.$2.waitingMinutes : 0));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        StatGrid(
          children: [
            StatTile(label: l.teamInNow, value: '$present / ${team.length}', icon: Icons.how_to_reg_outlined),
            StatTile(label: l.teamWaitingTime, value: hoursMinutes(context, waiting), icon: Icons.hourglass_empty),
          ],
        ),
        const SizedBox(height: 4),
        Text(l.teamExplain, style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13)),
        for (final (person, day) in team)
          StaffDayCard(
            person: person,
            day: day,
            onTap: () => showPersonActivity(context, person, activityFor(person, activity)),
          ),
        SectionTitle(l.allActivity),
        if (activity.isEmpty) EmptyNote(l.noActivityYet),
        for (final e in activity.take(60)) ActivityTile(event: e, showActor: true),
      ],
    );
  }
}

String hoursMinutes(BuildContext context, int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return h == 0 ? context.l10n.minutesShort(m) : context.l10n.hoursMinutes(h, m);
}

class StaffDayCard extends ConsumerWidget {
  const StaffDayCard({super.key, required this.person, required this.day, required this.onTap});
  final AppUserLite person;
  final StaffDay day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final bookings = ref.watch(todayBookingsProvider).value ?? const <Booking>[];
    final barber = ref.watch(barberMapProvider)[person.barberId];
    final client = bookings
        .where((b) => b.barberId == person.barberId && person.barberId != null && b.status == BookingStatus.inChair)
        .firstOrNull;
    final (status, color) = day.arrived == null
        ? (l.statusNotIn, UstaraColors.danger)
        : !day.stillHere
        ? (l.statusLeft(formatTime(context, day.left!)), UstaraColors.ivoryMuted)
        : barber?.onBreak == true
        ? (l.onBreak, UstaraColors.warn)
        : client != null
        ? (l.statusWithClient(client.customerName), UstaraColors.brass)
        : (l.statusWaiting, UstaraColors.ok);
    Widget stat(String label, String value) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 16, top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Card(
        child: InkWell(
          key: Key('staff-${person.id}'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Avatar(person.name, radius: 22, photoUrl: person.photoUrl),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          Text(
                            person.role == Role.partner ? l.rolePartner : l.roleBarber,
                            style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: color),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                if (day.arrived != null)
                  Wrap(
                    children: [
                      stat(l.arrived, '${formatTime(context, day.arrived!)}${day.late ? ' · ${l.late}' : ''}'),
                      stat(l.atShop, hoursMinutes(context, day.presentMinutes)),
                      stat(l.withClients, hoursMinutes(context, day.servingMinutes)),
                      stat(l.waitingForCustomers, hoursMinutes(context, day.waitingMinutes)),
                      if (day.breakMinutes > 0) stat(l.onBreak, hoursMinutes(context, day.breakMinutes)),
                      if (person.barberId != null) stat(l.clients, '${day.clients}'),
                      if (person.barberId != null) stat(l.sales, formatRs(day.sales)),
                      if (day.averageServiceMinutes > 0)
                        stat(l.avgPerClient, l.minutesShort(day.averageServiceMinutes)),
                    ],
                  ),
                if (day.late)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(l.lateNote, style: const TextStyle(color: UstaraColors.warn, fontSize: 12)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showPersonActivity(BuildContext context, AppUserLite person, List<ActivityEvent> events) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: UstaraColors.charcoalRaised,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (c, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                IconButton(icon: const BackButtonIcon(), onPressed: () => Navigator.pop(c)),
                Avatar(person.name, photoUrl: person.photoUrl),
                const SizedBox(width: 10),
                Expanded(child: Text(person.name, style: Theme.of(context).textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: 8),
            if (events.isEmpty) EmptyNote(context.l10n.noActivityYet),
            for (final e in [...events]..sort((a, b) => b.at.compareTo(a.at))) ActivityTile(event: e),
          ],
        ),
      ),
    );

class ActivityTile extends ConsumerWidget {
  const ActivityTile({super.key, required this.event, this.showActor = false});
  final ActivityEvent event;
  final bool showActor;

  static const _icons = {
    ActivityKind.checkIn: Icons.login,
    ActivityKind.checkOut: Icons.logout,
    ActivityKind.breakStart: Icons.free_breakfast_outlined,
    ActivityKind.breakEnd: Icons.play_arrow,
    ActivityKind.clientStart: Icons.chair_alt,
    ActivityKind.clientDone: Icons.check_circle_outline,
    ActivityKind.payment: Icons.payments_outlined,
    ActivityKind.walkIn: Icons.person_add_alt,
    ActivityKind.noShow: Icons.person_off_outlined,
    ActivityKind.cancel: Icons.cancel_outlined,
    ActivityKind.move: Icons.swap_horiz,
    ActivityKind.voidBill: Icons.delete_outline,
    ActivityKind.lowStock: Icons.inventory_2_outlined,
    ActivityKind.leaveRequest: Icons.event_busy,
    ActivityKind.advanceRequest: Icons.request_quote_outlined,
    ActivityKind.expense: Icons.receipt_long_outlined,
    ActivityKind.approval: Icons.gavel,
    ActivityKind.cashOpen: Icons.lock_open,
    ActivityKind.cashClose: Icons.lock_outline,
    ActivityKind.stock: Icons.inventory_outlined,
    ActivityKind.voice: Icons.mic_none,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(serviceMapProvider);
    final barbers = ref.watch(barberMapProvider);
    final text = describeActivity(event, context.l10n, context.lang, services, barbers);
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(_icons[event.kind] ?? Icons.circle_outlined, color: UstaraColors.brass),
      title: Text(
        '${showActor ? '${event.actorName}: $text' : text}${event.byOwner ? ' (${context.l10n.boByOwner})' : ''}',
      ),
      subtitle: Text(formatTime(context, event.at), style: TextStyle(color: UstaraColors.ivoryMuted)),
    );
  }
}

/// One plain sentence per activity, in the reader's language.
String describeActivity(
  ActivityEvent e,
  L10n l,
  String lang,
  Map<String, Service> services,
  Map<String, Barber> barbers,
) {
  final work = e.serviceIds.map((s) => services[s]?.name(lang) ?? s).join(' + ');
  final forOther = e.forBarberId != null && e.forBarberId != e.barberId ? barbers[e.forBarberId]?.name : null;
  final who = e.customerName;
  final base = switch (e.kind) {
    ActivityKind.checkIn => l.actCheckIn,
    ActivityKind.checkOut => l.actCheckOut,
    ActivityKind.breakStart => l.actBreakStart,
    ActivityKind.breakEnd => l.actBreakEnd,
    ActivityKind.clientStart =>
      '${l.actClientStart(who, work)}${e.waitedMinutes != null ? ' · ${l.actWaited(e.waitedMinutes!)}' : ''}',
    ActivityKind.clientDone =>
      '${l.actClientDone(who, work)}${e.minutes != null ? ' · ${l.minutesShort(e.minutes!)}' : ''}',
    ActivityKind.payment => l.actPayment(formatRs(e.amount), who, e.method == null ? '' : e.method!.name),
    ActivityKind.walkIn => l.actWalkIn(who),
    ActivityKind.noShow => l.actNoShow(who),
    ActivityKind.cancel => l.actCancel(who),
    ActivityKind.move => l.actMove(who, barbers[e.forBarberId]?.name ?? ''),
    ActivityKind.voidBill => l.actVoid(who, formatRs(e.amount), e.note),
    ActivityKind.lowStock => l.actLowStock(e.note),
    ActivityKind.leaveRequest => l.actLeave(e.note),
    ActivityKind.advanceRequest => l.actAdvance(formatRs(e.amount)),
    ActivityKind.expense => l.actExpense(formatRs(e.amount), e.note),
    ActivityKind.cashOpen => l.actCashOpen(formatRs(e.amount)),
    ActivityKind.cashClose => l.actCashClose(formatRs(e.amount)),
    _ => e.note,
  };
  return forOther != null && e.kind != ActivityKind.move ? '$base (${l.forBarber(forOther)})' : base;
}
