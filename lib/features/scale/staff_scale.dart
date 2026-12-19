import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/scale.dart';
import '../../theme/ustara_theme.dart';
import '../common/voice_io.dart';
import '../common/widgets.dart';

/// Partner's requests: memberships to start, deposits to confirm and
/// package quotes to send.
class ShopRequestsSection extends ConsumerWidget {
  const ShopRequestsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final backend = ref.read(backendProvider);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final plans = {for (final p in ref.watch(membershipPlansProvider).value ?? const <MembershipPlan>[]) p.id: p};
    final memberships = ref.watch(membershipRequestsProvider).value ?? const <Membership>[];
    final packages = {for (final p in ref.watch(packagesProvider).value ?? const <ServicePackage>[]) p.id: p};
    final requests = (ref.watch(packageRequestsProvider).value ?? const <PackageRequest>[])
        .where((r) => r.status == PackageRequestStatus.requested)
        .toList();
    final deposits = [
      ...ref.watch(bookingsForDayProvider(today)).value ?? const <Booking>[],
      ...ref.watch(bookingsForDayProvider(today.add(const Duration(days: 1)))).value ?? const <Booking>[],
    ].where((b) => b.deposit > 0 && !b.depositPaid && b.status == BookingStatus.booked).toList();

    if (memberships.isEmpty && requests.isEmpty && deposits.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (deposits.isNotEmpty) ...[
          SectionTitle(l.depositsToConfirm),
          for (final b in deposits)
            Card(
              child: ListTile(
                title: Text(b.customerName),
                subtitle: Text(
                  '${DateFormat.MMMd(context.lang).format(b.start)} ${formatTime(context, b.start)} · ${formatRs(b.deposit)}',
                ),
                trailing: FilledButton(
                  key: Key('deposit-${b.id}'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => runAction(context, () => backend.markDepositPaid(b.id)),
                  child: Text(l.depositReceived),
                ),
              ),
            ),
        ],
        if (memberships.isNotEmpty) ...[
          SectionTitle(l.membershipRequests),
          for (final m in memberships)
            Card(
              child: ListTile(
                title: Text(plans[m.planId]?.name ?? m.planId),
                subtitle: Text('${m.customerName} · ${formatRs(plans[m.planId]?.price ?? 0)}'),
                trailing: FilledButton(
                  key: Key('activate-${m.customerId}'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () =>
                      runAction(context, () => backend.activateMembership(m.customerId, method: PaymentMethod.cash)),
                  child: Text(l.activate),
                ),
              ),
            ),
        ],
        if (requests.isNotEmpty) ...[
          SectionTitle(l.packageRequests),
          for (final r in requests) _QuoteTile(request: r, package: packages[r.packageId]),
        ],
      ],
    );
  }
}

class _QuoteTile extends ConsumerStatefulWidget {
  const _QuoteTile({required this.request, required this.package});
  final PackageRequest request;
  final ServicePackage? package;

  @override
  ConsumerState<_QuoteTile> createState() => _QuoteTileState();
}

class _QuoteTileState extends ConsumerState<_QuoteTile> {
  late final _quote = TextEditingController(
    text: widget.package == null ? '' : '${suggestedQuote(widget.package!, widget.request.people)}',
  );

  @override
  void dispose() {
    _quote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = widget.request;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${r.customerName}: ${widget.package?.name ?? r.packageId}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${DateFormat.yMMMd(context.lang).format(r.date)} · ${r.people} ${l.people}${r.notes.isEmpty ? '' : '\n${r.notes}'}',
              style: TextStyle(color: UstaraColors.ivoryMuted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _quote,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l.amount),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: Key('send-quote-${r.id}'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: () => runAction(
                    context,
                    () => ref.read(backendProvider).quotePackage(r.id, int.tryParse(_quote.text) ?? 0),
                    success: l.saved,
                  ),
                  child: Text(l.sendQuote),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Owner asks a question in plain words; the answer comes from the shop's
/// own numbers.
class AskShopCard extends ConsumerStatefulWidget {
  const AskShopCard({super.key});

  @override
  ConsumerState<AskShopCard> createState() => _AskShopCardState();
}

class _AskShopCardState extends ConsumerState<AskShopCard> {
  final _q = TextEditingController();
  String? _answer;
  bool _busy = false;
  bool _listening = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _speak() async {
    final io = ref.read(voiceIoProvider);
    if (_listening) {
      await io.stop();
      setState(() => _listening = false);
      return;
    }
    if (!await io.init()) {
      if (mounted) setState(() => _answer = context.l10n.vNoSpeech);
      return;
    }
    if (!mounted) return;
    setState(() => _listening = true);
    await io.listen(
      language: context.lang,
      onWords: (words, done) {
        if (!mounted) return;
        _q.text = words;
        if (done) {
          setState(() => _listening = false);
          _ask(speak: true);
        }
      },
    );
  }

  Future<void> _ask({bool speak = false}) async {
    if (_q.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final lang = context.lang;
    await runAction(context, () async {
      final a = await ref.read(backendProvider).askShop(_q.text.trim(), language: lang);
      if (mounted) setState(() => _answer = a);
      if (speak) await ref.read(voiceIoProvider).speak(a, language: lang);
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(appConfigProvider).on('admin.askShop')) return const SizedBox.shrink();
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: UstaraColors.brass),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.askShop,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('ask-shop'),
              controller: _q,
              textDirection: context.lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
              decoration: InputDecoration(
                hintText: l.askHint,
                prefixIcon: IconButton(
                  key: const Key('ask-mic'),
                  tooltip: l.vAskMic,
                  icon: Icon(_listening ? Icons.stop_circle : Icons.mic, color: UstaraColors.brass),
                  onPressed: _speak,
                ),
                suffixIcon: _busy
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(key: const Key('ask-send'), icon: const Icon(Icons.send), onPressed: _ask),
              ),
              onSubmitted: (_) => _ask(),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e
                    in context.lang == 'ur'
                        ? const ['سب سے مصروف دن؟', 'واپس آنے والے گاہک کس کے ہیں؟', 'نئے گاہک کتنے؟']
                        : const ['Busiest day?', 'Who has the most repeat customers?', 'How many new customers?'])
                  ActionChip(
                    label: Text(e, style: const TextStyle(fontSize: 12)),
                    onPressed: () {
                      _q.text = e;
                      _ask();
                    },
                  ),
              ],
            ),
            if (_answer != null) ...[
              const SizedBox(height: 12),
              Text(_answer!, key: const Key('ask-answer'), style: const TextStyle(fontSize: 16, height: 1.5)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Door-camera count against bills made today.
class FootfallTile extends ConsumerWidget {
  const FootfallTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).on('admin.footfall')) return const SizedBox.shrink();
    final l = context.l10n;
    final visitors = ref.watch(todayFootfallProvider).value;
    if (visitors == null) return const SizedBox.shrink();
    final bills = (ref.watch(todayBillsProvider).value ?? const <Bill>[])
        .where((b) => !b.voided && b.barberId.isNotEmpty)
        .length;
    final inShop = (ref.watch(todayBookingsProvider).value ?? const <Booking>[])
        .where((b) => b.status == BookingStatus.inChair || b.status == BookingStatus.queued)
        .length;
    final check = footfall(visitors: visitors, bills: bills, inShop: inShop);
    Widget row(String label, String value, {Color? color, bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: color)),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: color),
          ),
        ],
      ),
    );
    final warn = check.worthChecking;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.sensor_door_outlined, color: UstaraColors.brass),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.doorCheckTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(l.doorCheckExplain, style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13)),
            const SizedBox(height: 8),
            row(l.doorWalkedIn, '$visitors'),
            row(l.doorPaid, '- $bills'),
            row(l.doorInShop, '- $inShop'),
            row(l.doorCompanions, '- ${check.expectedCompanions}'),
            const Divider(),
            row(l.doorUnexplained, '${check.gap}', color: warn ? UstaraColors.warn : UstaraColors.ok, bold: true),
            const SizedBox(height: 6),
            Text(
              warn ? l.doorWarn(check.gap) : l.doorOk,
              style: TextStyle(color: warn ? UstaraColors.warn : UstaraColors.ok),
            ),
          ],
        ),
      ),
    );
  }
}

/// Branch switcher and today's comparison; shown once a second branch exists.
class BranchesCard extends ConsumerWidget {
  const BranchesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).on('admin.branches')) return const SizedBox.shrink();
    final l = context.l10n;
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    if (branches.length < 2) return const SizedBox.shrink();
    final current = ref.watch(currentBranchProvider);
    final all = (ref.watch(allBranchBillsTodayProvider).value ?? const <Bill>[]).where((b) => !b.voided);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final b in branches)
                  ChoiceChip(
                    selected: current == b.id,
                    label: Text(b.name),
                    onSelected: (_) => ref.read(selectedBranchProvider.notifier).select(b.id),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l.allBranches, style: TextStyle(color: UstaraColors.ivoryMuted)),
            for (final b in branches)
              Row(
                children: [
                  Expanded(child: Text(b.name)),
                  Text(formatRs(all.where((x) => x.branchId == b.id).fold(0, (s, x) => s + x.total))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class AddBranchButton extends ConsumerWidget {
  const AddBranchButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return OutlinedButton.icon(
      icon: const Icon(Icons.add_business_outlined),
      label: Text(l.addBranch),
      onPressed: () async {
        final name = TextEditingController();
        final address = TextEditingController();
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(l.addBranch),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: InputDecoration(labelText: l.name),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: address,
                  decoration: InputDecoration(labelText: l.address),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.add)),
            ],
          ),
        );
        if (ok == true && context.mounted && name.text.trim().isNotEmpty) {
          await runAction(
            context,
            () => ref.read(backendProvider).addBranch(name.text.trim(), address: address.text.trim()),
          );
        }
      },
    );
  }
}
