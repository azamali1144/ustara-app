import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backend.dart';
import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/permissions.dart';
import '../../domain/scheduling.dart';
import '../../theme/ustara_theme.dart';
import '../common/voice.dart';
import '../common/widgets.dart';
import '../customer/customer_shell.dart' show ProfileScreen;
import '../growth/stock_screen.dart';
import '../growth/tv_screen.dart';

class PartnerShell extends ConsumerWidget {
  const PartnerShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return RoleShell(
      floatingAction: const VoiceFab(),
      tabs: [
        (Icons.grid_view, l.navFloor, const FloorBoard()),
        (Icons.point_of_sale, l.navCounter, const CounterScreen()),
        (Icons.account_balance_wallet_outlined, l.navCash, const CashDrawerScreen()),
        (Icons.inventory_2_outlined, l.navStock, const StockScreen()),
        (Icons.person_outline, l.navMe, const PartnerMe()),
      ],
    );
  }
}

/// The 3 chairs, today's bookings and the walk-in queue.
class FloorBoard extends ConsumerWidget {
  const FloorBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final barbers = ref.watch(barbersProvider).value ?? const <Barber>[];
    final services = ref.watch(serviceMapProvider);
    final now = ref.watch(clockProvider)();
    final backend = ref.read(backendProvider);
    return AsyncView(
      value: ref.watch(todayBookingsProvider),
      builder: (all) {
        final queue = queueOrder(all);
        final upcoming = all.where((b) => b.status == BookingStatus.booked).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            StatGrid(
              children: [
                for (final b in barbers)
                  _ChairTile(
                    barber: b,
                    booking: all.where((x) => x.barberId == b.id && x.status == BookingStatus.inChair).firstOrNull,
                    now: now,
                  ),
              ],
            ),
            SectionTitle(
              '${l.navQueue} (${queue.length})',
              trailing: TextButton.icon(
                icon: const Icon(Icons.person_add_alt),
                label: Text(l.walkIn),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: UstaraColors.charcoalRaised,
                  builder: (_) => const _WalkInSheet(),
                ),
              ),
            ),
            if (queue.isEmpty) EmptyNote(l.queueEmpty),
            for (final (i, b) in queue.indexed)
              _BookingRow(booking: b, leading: '${i + 1}', services: services, barbers: barbers, backend: backend),
            SectionTitle(l.upcoming),
            for (final b in upcoming)
              _BookingRow(
                booking: b,
                leading: formatTime(context, b.start),
                services: services,
                barbers: barbers,
                backend: backend,
              ),
          ],
        );
      },
    );
  }
}

class _ChairTile extends StatelessWidget {
  const _ChairTile({required this.barber, required this.booking, required this.now});
  final Barber barber;
  final Booking? booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final busy = booking != null;
    final left = busy
        ? (booking!.minutes - now.difference(booking!.startedAt ?? booking!.start).inMinutes).clamp(0, 999)
        : 0;
    final color = barber.onBreak ? UstaraColors.warn : (busy ? UstaraColors.brass : UstaraColors.ok);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.chair(barber.chair),
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
            Text(barber.name, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(
              barber.onBreak ? l.onBreak : (busy ? '${booking!.customerName}\n${l.busyLeft(left)}' : l.free),
              style: const TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({
    required this.booking,
    required this.leading,
    required this.services,
    required this.barbers,
    required this.backend,
  });
  final Booking booking;
  final String leading;
  final Map<String, Service> services;
  final List<Barber> barbers;
  final Backend backend;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final b = booking;
    final barber = barbers.where((x) => x.id == b.barberId).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: SizedBox(
            width: 56,
            child: Center(
              child: Text(leading, style: const TextStyle(color: UstaraColors.brass)),
            ),
          ),
          title: Text(b.customerName),
          subtitle: Text(
            '${b.serviceIds.map((s) => services[s]?.name(context.lang) ?? s).join(' + ')} · ${barber?.name ?? l.anyBarber}',
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'chair') runAction(context, () => backend.setBookingStatus(b.id, BookingStatus.inChair));
              if (v == 'noshow') runAction(context, () => backend.setBookingStatus(b.id, BookingStatus.noShow));
              if (v.startsWith('move:')) runAction(context, () => backend.moveBooking(b.id, v.substring(5)));
            },
            itemBuilder: (_) => [
              if (b.barberId != null) PopupMenuItem(value: 'chair', child: Text(l.inChair)),
              PopupMenuItem(value: 'noshow', child: Text(l.noShow)),
              for (final x in barbers.where((x) => x.id != b.barberId))
                PopupMenuItem(value: 'move:${x.id}', child: Text('${l.moveTo} ${x.name}')),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalkInSheet extends ConsumerStatefulWidget {
  const _WalkInSheet();

  @override
  ConsumerState<_WalkInSheet> createState() => _WalkInSheetState();
}

class _WalkInSheetState extends ConsumerState<_WalkInSheet> {
  final _name = TextEditingController();
  final _phone = TextEditingController(text: '+92');
  final Set<String> _services = {};

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final services = ref.watch(servicesProvider).value ?? const <Service>[];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.walkIn, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.customerName),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l.phoneNumber),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in services)
                FilterChip(
                  selected: _services.contains(s.id),
                  label: Text(s.name(context.lang)),
                  onSelected: (v) => setState(() => v ? _services.add(s.id) : _services.remove(s.id)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _name.text.trim().isEmpty && _services.isEmpty
                ? null
                : () async {
                    final ok = await runAction(
                      context,
                      () => ref
                          .read(backendProvider)
                          .joinQueue(
                            serviceIds: _services.isEmpty ? ['haircut'] : _services.toList(),
                            customerName: _name.text.trim(),
                            customerPhone: _phone.text.replaceAll(' ', ''),
                          ),
                    );
                    if (ok && context.mounted) Navigator.of(context).pop();
                  },
            child: Text(l.add),
          ),
        ],
      ),
    );
  }
}

/// Finished services waiting for payment, then today's bills.
class CounterScreen extends ConsumerWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final bookings = ref.watch(todayBookingsProvider).value ?? const <Booking>[];
    final bills = ref.watch(todayBillsProvider).value ?? const <Bill>[];
    final services = ref.watch(serviceMapProvider);
    final billed = bills.map((b) => b.bookingId).toSet();
    final ready = bookings
        .where((b) => (b.status == BookingStatus.done && !billed.contains(b.id)) || b.status == BookingStatus.inChair)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        SectionTitle(l.openBills),
        if (ready.isEmpty) EmptyNote(l.nothingPending),
        for (final b in ready)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: Avatar(b.customerName),
                title: Text(b.customerName),
                subtitle: Text(b.serviceIds.map((s) => services[s]?.name(context.lang) ?? s).join(' + ')),
                trailing: FilledButton(
                  key: Key('pay-${b.id}'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: UstaraColors.charcoalRaised,
                    builder: (_) => BillSheet(booking: b),
                  ),
                  child: Text(l.takePayment),
                ),
              ),
            ),
          ),
        SectionTitle(l.todaysBills),
        for (final b in bills)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                title: Text(b.customerName, style: TextStyle(decoration: b.voided ? TextDecoration.lineThrough : null)),
                subtitle: Text(
                  '${formatTime(context, b.createdAt)} · ${paymentLabel(context, b.method)}${b.discount > 0 ? ' · -${formatRs(b.discount)}' : ''}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(formatRs(b.total), style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (!b.voided)
                      IconButton(
                        tooltip: l.deleteBill,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _askDelete(context, ref, b),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _askDelete(BuildContext context, WidgetRef ref, Bill bill) async {
    final l = context.l10n;
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteBill),
        content: TextField(
          controller: reason,
          decoration: InputDecoration(labelText: l.reason),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.send)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runAction(context, () => ref.read(backendProvider).voidBill(bill.id, reason.text), success: l.requestSent);
    }
    reason.dispose();
  }
}

class BillSheet extends ConsumerStatefulWidget {
  const BillSheet({super.key, required this.booking});
  final Booking booking;

  @override
  ConsumerState<BillSheet> createState() => _BillSheetState();
}

class _BillSheetState extends ConsumerState<BillSheet> {
  late final Set<String> _services = {...widget.booking.serviceIds};
  PaymentMethod _method = PaymentMethod.cash;
  final _discount = TextEditingController(text: '0');
  final _reason = TextEditingController();
  bool _freeCut = false;

  @override
  void dispose() {
    _discount.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final settings = ref.watch(settingsProvider).value ?? const ShopSettings();
    final services = ref.watch(servicesProvider).value ?? const <Service>[];
    final card = ref.watch(loyaltyProvider(widget.booking.customerId)).value;
    final map = {for (final s in services) s.id: s};
    final subtotal = totalPrice(_services, map);
    final discount = int.tryParse(_discount.text) ?? 0;
    final decision = checkDiscount(me.role, discount, settings);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.booking.customerName, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in services)
                  FilterChip(
                    selected: _services.contains(s.id),
                    label: Text('${s.name(context.lang)} · ${formatRs(s.price)}'),
                    onSelected: (v) => setState(() => v ? _services.add(s.id) : _services.remove(s.id)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if ((card?.credit ?? 0) > 0)
              ListTile(
                leading: const Icon(Icons.redeem, color: UstaraColors.ok),
                title: Text('${l.credit}: -${formatRs(card!.credit)}'),
              ),
            if ((card?.freeCuts ?? 0) > 0)
              CheckboxListTile(
                value: _freeCut,
                onChanged: (v) => setState(() => _freeCut = v ?? false),
                title: Text(l.useFreeCut),
              ),
            if (can(me.role, Permission.giveDiscount)) ...[
              TextField(
                controller: _discount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.discount,
                  helperText: decision == DiscountDecision.needsApproval ? l.requestSent : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (discount > 0) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _reason,
                  decoration: InputDecoration(labelText: l.discountReason),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Text(l.paymentMethod),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final m in PaymentMethod.values)
                  ChoiceChip(
                    selected: _method == m,
                    label: Text(paymentLabel(context, m)),
                    onSelected: (_) => setState(() => _method = m),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${l.total}: ${formatRs((subtotal - discount - (card?.credit ?? 0)).clamp(0, subtotal))}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('bill-confirm'),
              onPressed: _services.isEmpty
                  ? null
                  : () async {
                      final ok = await runAction(
                        context,
                        () => ref
                            .read(backendProvider)
                            .completeService(
                              bookingId: widget.booking.id,
                              serviceIds: _services.toList(),
                              method: _method,
                              discount: discount,
                              useFreeCut: _freeCut,
                              discountReason: _reason.text,
                            ),
                        success: l.saved,
                      );
                      if (ok && context.mounted) Navigator.of(context).pop();
                    },
              child: Text(l.takePayment),
            ),
          ],
        ),
      ),
    );
  }
}

class CashDrawerScreen extends ConsumerStatefulWidget {
  const CashDrawerScreen({super.key});

  @override
  ConsumerState<CashDrawerScreen> createState() => _CashDrawerScreenState();
}

class _CashDrawerScreenState extends ConsumerState<CashDrawerScreen> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final backend = ref.read(backendProvider);
    final bills = ref.watch(todayBillsProvider).value ?? const <Bill>[];
    return AsyncView(
      value: ref.watch(todayCashProvider),
      builder: (session) {
        if (session == null) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.openingCash),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => runAction(context, () => backend.openDrawer(int.tryParse(_amount.text) ?? 0)),
                child: Text(l.openDrawer),
              ),
            ],
          );
        }
        final expected = session.expectedCash ?? expectedCash(openingCash: session.openingCash, bills: bills);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            StatGrid(
              children: [
                StatTile(label: l.openingCash, value: formatRs(session.openingCash)),
                StatTile(label: l.expectedCash, value: formatRs(expected)),
                if (session.isClosed) ...[
                  StatTile(label: l.countedCash, value: formatRs(session.countedCash!)),
                  StatTile(label: l.difference, value: formatRs(session.difference!)),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (session.isClosed)
              Text(l.drawerClosed(session.closedBy ?? ''), textAlign: TextAlign.center)
            else ...[
              TextField(
                key: const Key('cash-counted'),
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.countedCash),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('cash-close'),
                icon: const Icon(Icons.lock_clock),
                label: Text(l.closeDrawer),
                onPressed: () => runAction(context, () => backend.closeDrawer(int.tryParse(_amount.text) ?? 0)),
              ),
            ],
          ],
        );
      },
    );
  }
}

class PartnerMe extends StatelessWidget {
  const PartnerMe({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: OutlinedButton.icon(
          icon: const Icon(Icons.tv),
          label: Text(context.l10n.openTv),
          onPressed: () => openTvScreen(context),
        ),
      ),
      const SizedBox(height: 480, child: ProfileScreen()),
    ],
  );
}
