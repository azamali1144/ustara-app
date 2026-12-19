import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backend.dart';
import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/voice_action.dart';
import '../../domain/permissions.dart';
import '../../domain/phone.dart';
import '../../domain/scale.dart';
import '../../domain/scheduling.dart';
import '../../theme/ustara_theme.dart';
import '../common/attendance.dart';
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
    final config = ref.watch(appConfigProvider);
    return PresencePinger(
      child: RoleShell(
        floatingAction: config.on('partner.voice') ? const VoiceFab() : null,
        hiddenScreens: config.hiddenScreens(Role.partner),
        screens: roleScreens[Role.partner]!,
        tabs: [
          (Icons.grid_view, l.navFloor, const FloorBoard()),
          (Icons.point_of_sale, l.navCounter, const CounterScreen()),
          (Icons.account_balance_wallet_outlined, l.navCash, const CashDrawerScreen()),
          (Icons.inventory_2_outlined, l.navStock, const StockScreen()),
          (Icons.person_outline, l.navMe, const PartnerMe()),
        ],
      ),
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
              _BookingRow(
                booking: b,
                leading: '${i + 1}',
                services: services,
                barbers: barbers,
                backend: backend,
                waitingSince: b.queuedAt ?? b.start,
                now: now,
              ),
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
            Row(
              children: [
                Avatar(barber.name, radius: 14, photoUrl: barber.photoUrl),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(barber.name, style: const TextStyle(fontSize: 18), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              barber.onBreak ? l.onBreak : (busy ? '${booking!.customerName}\n${l.busyLeft(left)}' : l.free),
              style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13),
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
    this.waitingSince,
    this.now,
  });
  final Booking booking;
  final String leading;
  final Map<String, Service> services;
  final List<Barber> barbers;
  final Backend backend;

  /// Set for the queue: shows how long the customer has been waiting.
  final DateTime? waitingSince;
  final DateTime? now;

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
              child: Text(leading, style: TextStyle(color: UstaraColors.brass)),
            ),
          ),
          title: Text(b.customerName),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${b.serviceIds.map((s) => services[s]?.name(context.lang) ?? s).join(' + ')} · ${barber?.name ?? l.anyBarber}',
              ),
              if (waitingSince != null && now != null) WaitingBadge(minutes: now!.difference(waitingSince!).inMinutes),
            ],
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
  final _phone = TextEditingController();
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
          PhoneField(controller: _phone),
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
                            customerPhone: normalizePkPhone(_phone.text) ?? '',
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
  final _discount = TextEditingController();
  final _reason = TextEditingController();
  final _ref = TextEditingController();
  bool? _freeCut;

  @override
  void dispose() {
    _discount.dispose();
    _reason.dispose();
    _ref.dispose();
    super.dispose();
  }

  Widget _line(String label, int amount, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: color)),
        ),
        Text(
          '-${formatRs(amount)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final settings = ref.watch(settingsProvider).value ?? const ShopSettings();
    final services = ref.watch(servicesProvider).value ?? const <Service>[];
    final card = ref.watch(loyaltyProvider(widget.booking.customerId)).value;
    final membership = ref.watch(membershipProvider(widget.booking.customerId)).value;
    final map = {for (final s in services) s.id: s};
    final lines = [
      for (final id in _services)
        if (map[id] != null) BillLine(serviceId: id, name: map[id]!.nameEn, price: map[id]!.price),
    ];
    final discount = int.tryParse(_discount.text) ?? 0;
    final hasFreeCut = (card?.freeCuts ?? 0) > 0;
    final useFree = _freeCut ?? hasFreeCut;
    final br = billBreakdown(
      lines: lines,
      now: ref.watch(clockProvider)(),
      discount: discount,
      useFreeCut: useFree,
      card: card,
      membership: membership,
      depositPaid: widget.booking.depositPaid ? widget.booking.deposit : 0,
    );
    final decision = checkDiscount(me.role, discount, settings);
    final accounts = settings.accountFor(_method);
    final stampsLeft = settings.stampsForFreeCut - (card?.stamps ?? 0);
    return Padding(
      padding: EdgeInsets.fromLTRB(8, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('bill-back'),
                  tooltip: l.back,
                  icon: const BackButtonIcon(),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(child: Text(widget.booking.customerName, style: Theme.of(context).textTheme.titleLarge)),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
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
                  // Stamp card: always visible so staff know where the customer stands.
                  Card(
                    margin: EdgeInsets.zero,
                    child: hasFreeCut
                        ? SwitchListTile(
                            key: const Key('bill-free-cut'),
                            value: useFree,
                            onChanged: (v) => setState(() => _freeCut = v),
                            secondary: const Icon(Icons.card_giftcard, color: UstaraColors.ok),
                            title: Text(l.useFreeCut),
                            subtitle: Text(l.freeCutsReady(card!.freeCuts)),
                          )
                        : ListTile(
                            leading: Icon(Icons.card_giftcard, color: UstaraColors.ivoryMuted),
                            title: Text(l.freeCutNotYet),
                            subtitle: Text(l.stampsToFreeCut(card?.stamps ?? 0, settings.stampsForFreeCut, stampsLeft)),
                          ),
                  ),
                  const SizedBox(height: 12),
                  if (can(me.role, Permission.giveDiscount) &&
                      (me.role != Role.partner || ref.watch(appConfigProvider).on('partner.discounts'))) ...[
                    TextField(
                      controller: _discount,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l.discount,
                        hintText: '0',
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
                    const SizedBox(height: 12),
                  ],
                  Text(l.paymentMethod),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in PaymentMethod.values)
                        ChoiceChip(
                          key: Key('method-${m.name}'),
                          selected: _method == m,
                          label: Text(paymentLabel(context, m)),
                          onSelected: (_) => setState(() => _method = m),
                        ),
                    ],
                  ),
                  if (_method != PaymentMethod.cash) ...[
                    const SizedBox(height: 10),
                    PaymentDetailsCard(method: _method, accounts: accounts, title: settings.accountTitle),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('payment-ref'),
                      controller: _ref,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: _method == PaymentMethod.card ? l.cardSlipNumber : l.transactionId,
                        helperText: l.paymentRefHelp,
                        helperMaxLines: 2,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: Text(l.subtotal)),
                      Text(formatRs(br.subtotal)),
                    ],
                  ),
                  if (br.freeCut > 0) _line(l.freeCut, br.freeCut, color: UstaraColors.ok),
                  if (br.membership > 0) _line(l.membership, br.membership, color: UstaraColors.ok),
                  if (br.deposit > 0) _line(l.depositPaidLine, br.deposit, color: UstaraColors.ok),
                  if (br.discount > 0) _line(l.discount, br.discount),
                  if (br.credit > 0) _line(l.credit, br.credit, color: UstaraColors.ok),
                  const Divider(),
                  Text(
                    '${l.total}: ${formatRs(br.total)}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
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
                                    useFreeCut: useFree,
                                    discountReason: _reason.text,
                                    paymentRef: _ref.text,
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
          ],
        ),
      ),
    );
  }
}

/// Where the customer sends the money, large enough to read out or show.
class PaymentDetailsCard extends StatelessWidget {
  const PaymentDetailsCard({super.key, required this.method, required this.accounts, required this.title});
  final PaymentMethod method;
  final List<(String, String)> accounts;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final howTo = switch (method) {
      PaymentMethod.jazzCash => l.howJazzCash,
      PaymentMethod.easypaisa => l.howEasypaisa,
      PaymentMethod.raast => l.howRaast,
      PaymentMethod.card => l.howCard,
      PaymentMethod.cash => '',
    };
    return Card(
      margin: EdgeInsets.zero,
      color: UstaraColors.charcoal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: UstaraColors.brass),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(howTo),
            const SizedBox(height: 8),
            if (accounts.isEmpty)
              Text(l.noAccountSet, style: const TextStyle(color: UstaraColors.warn))
            else ...[
              if (title.isNotEmpty) Text(title, style: TextStyle(color: UstaraColors.ivoryMuted)),
              for (final (label, value) in accounts)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(label, style: TextStyle(color: UstaraColors.ivoryMuted)),
                      ),
                      SelectableText(
                        value,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: UstaraColors.brass),
                      ),
                    ],
                  ),
                ),
            ],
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
      const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: AttendanceCard()),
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

/// "Waiting 12 min": green under 10 minutes, amber to 20, red after.
class WaitingBadge extends StatelessWidget {
  const WaitingBadge({super.key, required this.minutes});
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final m = minutes < 0 ? 0 : minutes;
    final color = m < 10 ? UstaraColors.ok : (m < 20 ? UstaraColors.warn : UstaraColors.danger);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_bottom, size: 16, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              m >= 20 ? '${context.l10n.waitingFor(m)} · ${context.l10n.nobodyTookYet}' : context.l10n.waitingFor(m),
              style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
