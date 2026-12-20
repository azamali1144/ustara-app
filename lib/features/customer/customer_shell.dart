import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/control_room.dart';
import '../../domain/models.dart';
import '../../domain/voice_action.dart';
import '../../domain/scheduling.dart';
import '../../theme/ustara_theme.dart';
import '../../domain/phone.dart';
import '../common/photo.dart';
import '../common/voice.dart';
import '../common/widgets.dart';
import '../growth/rewards_extras.dart';
import '../scale/customer_scale.dart';
import 'book_screen.dart';

class CustomerShell extends ConsumerWidget {
  const CustomerShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final config = ref.watch(appConfigProvider);
    return RoleShell(
      floatingAction: config.on('customer.voice') ? const VoiceFab() : null,
      hiddenScreens: config.hiddenScreens(Role.customer),
      screens: roleScreens[Role.customer]!,
      tabs: [
        (Icons.home_outlined, l.navHome, const CustomerHome()),
        (Icons.event_available, l.navBook, const BookScreen()),
        (Icons.groups_outlined, l.navQueue, const QueueScreen()),
        (Icons.workspace_premium_outlined, l.navRewards, const RewardsScreen()),
        (Icons.person_outline, l.navProfile, const ProfileScreen()),
      ],
    );
  }
}

/// Live queue numbers used by Home and Queue.
class QueueInfo {
  QueueInfo({required this.queue, required this.waitMinutes, this.myPosition});
  final List<Booking> queue;
  final int waitMinutes;
  final int? myPosition;
}

final queueInfoProvider = Provider<QueueInfo?>((ref) {
  final bookings = ref.watch(todayBookingsProvider).value;
  final barbers = ref.watch(barbersProvider).value;
  final me = ref.watch(sessionProvider).value;
  if (bookings == null || barbers == null) return null;
  final now = ref.watch(clockProvider)();
  final queue = queueOrder(bookings);
  final inChair = bookings.where((b) => b.status == BookingStatus.inChair).toList();
  final active = barbers.where((b) => b.active && !b.onBreak).length;
  final mine = queue.indexWhere((b) => b.customerId == me?.id);
  return QueueInfo(
    queue: queue,
    myPosition: mine < 0 ? null : mine,
    waitMinutes: estimateWaitMinutes(
      position: mine < 0 ? queue.length : mine,
      queue: queue,
      inChair: inChair,
      activeChairs: active,
      now: now,
    ),
  );
});

class CustomerHome extends ConsumerWidget {
  const CustomerHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final mine = ref.watch(myBookingsProvider).value ?? const <Booking>[];
    final now = ref.watch(clockProvider)();
    final upcoming = mine.where((b) => b.isOpen && b.end.isAfter(now)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final lastDone = mine.where((b) => b.status == BookingStatus.done).firstOrNull;
    final queue = ref.watch(queueInfoProvider);
    final rated = ref.watch(ratedVisitsProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.hello(me.name), style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        BookAgainCard(last: lastDone),
        const SizedBox(height: 12),
        if (queue != null) StatTile(label: l.liveWait, value: l.minutes(queue.waitMinutes), icon: Icons.timer_outlined),
        if (upcoming.isNotEmpty) ...[SectionTitle(l.upcoming), for (final b in upcoming) UpcomingTile(booking: b)],
        if (lastDone != null && !rated.contains(lastDone.id) && now.difference(lastDone.end).inDays < 3) ...[
          SectionTitle(l.rateVisit),
          RateVisitCard(booking: lastDone),
        ],
        SectionTitle(l.stampCard),
        StampCard(customerId: me.id),
        const SizedBox(height: 12),
        const PackagesCard(),
      ],
    );
  }
}

class BookAgainCard extends ConsumerWidget {
  const BookAgainCard({super.key, required this.last});
  final Booking? last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final services = ref.watch(serviceMapProvider);
    final barbers = ref.watch(barberMapProvider);
    final settings = ref.watch(settingsProvider).value ?? const ShopSettings();
    final today = ref.watch(todayBookingsProvider).value ?? const <Booking>[];
    final now = ref.watch(clockProvider)();
    if (last == null) {
      return Card(
        child: ListTile(leading: const Icon(Icons.event), title: Text(l.noPastVisits)),
      );
    }
    final b = last!;
    final barber = barbers[b.barberId];
    final minutes = totalMinutes(b.serviceIds, services);
    final slot = freeSlots(
      day: now,
      minutes: minutes,
      barbers: barbers.values.toList(),
      bookings: today,
      settings: settings,
      now: now,
      barberId: barber?.id,
    ).firstOrNull;
    final names = b.serviceIds.map((s) => services[s]?.name(context.lang) ?? s).join(' + ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.bookAgain, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            const SizedBox(height: 6),
            Text(l.bookAgainHint(names, barber?.name ?? l.anyBarber)),
            if (slot != null)
              Text(l.nextFreeSlot(formatTime(context, slot)), style: TextStyle(color: UstaraColors.ivoryMuted)),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('book-again'),
              icon: const Icon(Icons.bolt),
              label: Text(l.bookAgain),
              onPressed: slot == null
                  ? null
                  : () => runAction(
                      context,
                      () => ref
                          .read(backendProvider)
                          .createBooking(serviceIds: b.serviceIds, start: slot, barberId: barber?.id),
                      success: l.bookingConfirmed(formatTime(context, slot)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class UpcomingTile extends ConsumerWidget {
  const UpcomingTile({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(serviceMapProvider);
    final barbers = ref.watch(barberMapProvider);
    final b = booking;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: Icon(Icons.event_available, color: UstaraColors.brass),
          title: Text('${DateFormat.MMMEd(context.lang).format(b.start)} · ${formatTime(context, b.start)}'),
          subtitle: Text(
            [
              b.serviceIds.map((s) => services[s]?.name(context.lang) ?? s).join(' + '),
              if (barbers[b.barberId] != null) barbers[b.barberId]!.name,
              if (b.deposit > 0 && !b.depositPaid)
                '\n${context.l10n.depositDue(formatRs(b.deposit))}. ${context.l10n.depositNote}',
              if (b.depositPaid) '\n${context.l10n.depositPaidLabel}',
            ].join(' · '),
          ),
          trailing: b.status == BookingStatus.booked || b.status == BookingStatus.queued
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (b.status == BookingStatus.booked)
                      IconButton(
                        tooltip: context.l10n.addToCalendar,
                        icon: const Icon(Icons.edit_calendar_outlined),
                        onPressed: () => launchUrl(
                          googleCalendarLink(
                            title: 'USTARA: ${b.serviceIds.map((s) => services[s]?.nameEn ?? s).join(' + ')}',
                            start: b.start,
                            end: b.end,
                            details: barbers[b.barberId]?.name ?? '',
                            location: 'USTARA Barber Co.',
                          ),
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    TextButton(
                      onPressed: () => runAction(
                        context,
                        () => ref.read(backendProvider).setBookingStatus(b.id, BookingStatus.cancelled),
                      ),
                      child: Text(context.l10n.cancel),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}

class _RatedVisits extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  void add(String id) => state = {...state, id};
}

final ratedVisitsProvider = NotifierProvider<_RatedVisits, Set<String>>(_RatedVisits.new);

/// 4 or 5 stars invites a Google review; 1 to 3 opens a private box that
/// goes to the owner.
class RateVisitCard extends ConsumerStatefulWidget {
  const RateVisitCard({super.key, required this.booking});
  final Booking booking;

  @override
  ConsumerState<RateVisitCard> createState() => _RateVisitCardState();
}

class _RateVisitCardState extends ConsumerState<RateVisitCard> {
  int _stars = 0;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await runAction(
      context,
      () => ref.read(backendProvider).rateVisit(widget.booking.id, _stars, _comment.text),
    );
    if (ok) ref.read(ratedVisitsProvider.notifier).add(widget.booking.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 36,
                    onPressed: () => setState(() => _stars = i),
                    icon: Icon(i <= _stars ? Icons.star : Icons.star_border, color: UstaraColors.brass),
                  ),
              ],
            ),
            if (_stars > 0 && _stars <= 3) ...[
              Text(l.rateLowPrompt),
              const SizedBox(height: 8),
              TextField(controller: _comment, maxLines: 3),
              const SizedBox(height: 8),
              FilledButton(onPressed: _submit, child: Text(l.send)),
            ],
            if (_stars >= 4) ...[
              Text(l.rateHighPrompt, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              FilledButton(onPressed: _submit, child: Text(l.send)),
            ],
          ],
        ),
      ),
    );
  }
}

class StampCard extends ConsumerWidget {
  const StampCard({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final target = (ref.watch(settingsProvider).value ?? const ShopSettings()).stampsForFreeCut;
    return AsyncView(
      value: ref.watch(loyaltyProvider(customerId)),
      builder: (card) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < target; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < card.stamps ? UstaraColors.brass : Colors.transparent,
                        border: Border.all(color: UstaraColors.brass),
                      ),
                      child: i == target - 1
                          ? Icon(
                              Icons.card_giftcard,
                              size: 20,
                              color: i < card.stamps ? UstaraColors.charcoal : UstaraColors.brass,
                            )
                          : (i < card.stamps ? Icon(Icons.content_cut, size: 18, color: UstaraColors.charcoal) : null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                card.freeCuts > 0 ? l.freeCutsReady(card.freeCuts) : l.stampsLeft(target - card.stamps),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final info = ref.watch(queueInfoProvider);
    final services = ref.watch(servicesProvider).value ?? const <Service>[];
    if (info == null) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StatTile(label: l.liveWait, value: l.minutes(info.waitMinutes), icon: Icons.timer_outlined),
        const SizedBox(height: 16),
        if (info.myPosition != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                l.inQueue(info.myPosition! + 1),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
          )
        else ...[
          SectionTitle(l.joinQueue),
          for (final s in services.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () => runAction(context, () => ref.read(backendProvider).joinQueue(serviceIds: [s.id])),
                child: Row(
                  children: [
                    Expanded(child: Text(s.name(context.lang))),
                    Text(formatRs(s.price)),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final bills = ref.watch(myBillsProvider).value ?? const <Bill>[];
    final card = ref.watch(loyaltyProvider(me.id)).value;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StampCard(customerId: me.id),
        const SizedBox(height: 12),
        MembershipCard(customerId: me.id),
        const SizedBox(height: 12),
        if (card != null) ...[
          TierCard(card: card),
          const SizedBox(height: 12),
          ReferralCard(card: card),
          const SizedBox(height: 12),
        ],
        StatGrid(
          children: [
            StatTile(label: l.visits, value: '${card?.visits ?? 0}', icon: Icons.repeat),
            StatTile(label: l.freeCutsLabel, value: '${card?.freeCuts ?? 0}', icon: Icons.card_giftcard),
          ],
        ),
        SectionTitle(l.history),
        for (final b in bills)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                title: Text(b.lines.map((x) => x.name).join(' + ')),
                subtitle: Text(DateFormat.yMMMd(context.lang).format(b.createdAt)),
                trailing: Text(formatRs(b.total), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
      ],
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final backend = ref.watch(backendProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            ProfilePhoto(user: me),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(me.name, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    displayPkPhone(me.phone),
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: UstaraColors.ivoryMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        SectionTitle(l.language),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'en', label: Text('English')),
            ButtonSegment(value: 'ur', label: Text('اردو')),
          ],
          selected: {me.language},
          onSelectionChanged: (s) => backend.updateProfile(language: s.first),
        ),
        const SizedBox(height: 16),
        if (me.role == Role.customer) ...[
          SwitchListTile(
            value: me.promotionsOptIn,
            title: Text(l.promotions),
            subtitle: Text(l.bookingMessages),
            onChanged: (v) => backend.updateProfile(promotionsOptIn: v),
          ),
          ListTile(leading: const Icon(Icons.chat_outlined), title: Text(l.helpWhatsApp)),
        ],
        const SizedBox(height: 24),
        OutlinedButton.icon(onPressed: backend.signOut, icon: const Icon(Icons.logout), label: Text(l.signOut)),
      ],
    );
  }
}
