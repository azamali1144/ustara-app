import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/voice_action.dart';
import '../../domain/scheduling.dart';
import '../../theme/ustara_theme.dart';
import '../common/voice.dart';
import '../common/attendance.dart';
import '../common/widgets.dart';
import '../customer/customer_shell.dart' show ProfileScreen;

/// Four big areas and a microphone; no typing needed.
class BarberShell extends ConsumerWidget {
  const BarberShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final config = ref.watch(appConfigProvider);
    return PresencePinger(
      child: RoleShell(
        floatingAction: config.on('barber.voice') ? const VoiceFab() : null,
        hiddenScreens: config.hiddenScreens(Role.barber),
        screens: roleScreens[Role.barber]!,
        tabs: [
          (Icons.today, l.navToday, const BarberToday()),
          (Icons.payments_outlined, l.navEarnings, const BarberEarnings()),
          (Icons.person_outline, l.navMe, const BarberMe()),
        ],
      ),
    );
  }
}

class BarberToday extends ConsumerWidget {
  const BarberToday({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final services = ref.watch(serviceMapProvider);
    return AsyncView(
      value: ref.watch(todayBookingsProvider),
      builder: (all) {
        final mine = all.where((b) => b.barberId == me.barberId && b.isOpen).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
        final inChair = mine.where((b) => b.status == BookingStatus.inChair).firstOrNull;
        final queue = queueOrder(all.where((b) => b.barberId == null || b.barberId == me.barberId));
        final next =
            inChair ??
            (queue.isNotEmpty ? queue.first : mine.where((b) => b.status == BookingStatus.booked).firstOrNull);
        final rest = [...mine.where((b) => b.status == BookingStatus.booked && b != next)];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            if (next == null) EmptyNote(l.noClients) else _ClientCard(booking: next, services: services, big: true),
            SectionTitle(l.myClients),
            for (final b in rest)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ClientCard(booking: b, services: services),
              ),
          ],
        );
      },
    );
  }
}

class _ClientCard extends ConsumerWidget {
  const _ClientCard({required this.booking, required this.services, this.big = false});
  final Booking booking;
  final Map<String, Service> services;
  final bool big;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final b = booking;
    final backend = ref.read(backendProvider);
    final names = b.serviceIds.map((s) => services[s]?.name(context.lang) ?? s).join(' + ');
    return Card(
      child: Padding(
        padding: EdgeInsets.all(big ? 20 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Avatar(b.customerName, radius: big ? 30 : 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (big) Text(l.nextClient, style: TextStyle(color: UstaraColors.brass)),
                      Text(
                        b.customerName,
                        style: TextStyle(fontSize: big ? 24 : 18, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '$names · ${formatTime(context, b.start)}',
                        style: TextStyle(color: UstaraColors.ivoryMuted),
                      ),
                      if (b.notes.isNotEmpty) Text(b.notes, style: TextStyle(color: UstaraColors.brass)),
                    ],
                  ),
                ),
              ],
            ),
            if (big) ...[
              const SizedBox(height: 16),
              if (b.status == BookingStatus.inChair)
                FilledButton.icon(
                  key: const Key('barber-done'),
                  style: FilledButton.styleFrom(
                    backgroundColor: UstaraColors.ok,
                    minimumSize: const Size.fromHeight(64),
                  ),
                  icon: const Icon(Icons.check_circle, size: 32),
                  label: Text(l.done, style: const TextStyle(fontSize: 22)),
                  onPressed: () => runAction(context, () => backend.setBookingStatus(b.id, BookingStatus.done)),
                )
              else
                FilledButton.icon(
                  key: const Key('barber-in-chair'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
                  icon: const Icon(Icons.chair, size: 32),
                  label: Text(l.inChair, style: const TextStyle(fontSize: 22)),
                  onPressed: () => runAction(context, () => backend.setBookingStatus(b.id, BookingStatus.inChair)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class BarberEarnings extends ConsumerWidget {
  const BarberEarnings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final end = today.add(const Duration(days: 1));
    final from = weekStart.isBefore(monthStart) ? weekStart : monthStart;
    return AsyncView(
      value: ref.watch(billsInRangeProvider((from: from, to: end, barberId: me.barberId))),
      builder: (bills) {
        final live = bills.where((b) => !b.voided);
        Widget block(String title, DateTime since) {
          final p = live.where((b) => !b.createdAt.isBefore(since));
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _Big(label: l.cuts, value: '${p.length}'),
                        ),
                        Expanded(
                          child: _Big(label: l.sales, value: formatRs(p.fold(0, (s, b) => s + b.total))),
                        ),
                        Expanded(
                          child: _Big(label: l.tips, value: formatRs(p.fold(0, (s, b) => s + b.tip))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            block(l.todayEarnings, today),
            block(l.weekEarnings, weekStart),
            block(l.monthEarnings, monthStart),
          ],
        );
      },
    );
  }
}

class _Big extends StatelessWidget {
  const _Big({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(color: UstaraColors.ivoryMuted)),
      FittedBox(
        child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ),
    ],
  );
}

class BarberMe extends ConsumerWidget {
  const BarberMe({super.key});

  Future<void> _requestAdvance(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final amount = TextEditingController();
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.requestAdvance),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.amount),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reason,
              decoration: InputDecoration(labelText: l.reason),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.send)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runAction(
        context,
        () => ref.read(backendProvider).requestAdvance(int.tryParse(amount.text) ?? 0, reason.text.trim()),
        success: l.requestSent,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final barber = ref.watch(barberMapProvider)[me.barberId];
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 96),
      children: [
        if (barber != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AttendanceCard(),
                const SizedBox(height: 12),
                StatGrid(
                  children: [
                    StatTile(label: l.rating, value: '★ ${barber.rating.toStringAsFixed(1)}'),
                    StatTile(label: l.chair(barber.chair), value: barber.onBreak ? l.onBreak : l.statusWaiting),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                  icon: Icon(barber.onBreak ? Icons.play_arrow : Icons.free_breakfast),
                  label: Text(barber.onBreak ? l.backToWork : l.onBreak),
                  onPressed: () =>
                      runAction(context, () => ref.read(backendProvider).setBarberBreak(barber.id, !barber.onBreak)),
                ),
                if (ref.watch(appConfigProvider).on('barber.advance')) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.request_quote_outlined),
                    label: Text(l.requestAdvance),
                    onPressed: () => _requestAdvance(context, ref),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 400, child: ProfileScreen()),
      ],
    );
  }
}
