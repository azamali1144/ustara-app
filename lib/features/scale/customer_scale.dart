import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/scale.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

/// Monthly membership: pick a plan, pay at the counter, cuts are covered.
class MembershipCard extends ConsumerWidget {
  const MembershipCard({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).on('customer.memberships')) return const SizedBox.shrink();
    final l = context.l10n;
    final plans = ref.watch(membershipPlansProvider).value ?? const <MembershipPlan>[];
    final mine = ref.watch(membershipProvider(customerId)).value;
    final now = ref.watch(clockProvider)();
    final active = mine != null && mine.isActiveAt(now);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.membership, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            const SizedBox(height: 8),
            if (active)
              Text(
                l.membershipActive(mine.cutsLeft, DateFormat.MMMd(context.lang).format(mine.validUntil!)),
                style: const TextStyle(color: UstaraColors.ok, fontWeight: FontWeight.w600),
              )
            else if (mine?.status == MembershipStatus.requested)
              Text(l.membershipRequested, style: const TextStyle(color: UstaraColors.warn))
            else
              for (final p in plans)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(
                              '${l.perMonth(formatRs(p.price))} · ${l.planCuts(p.cutsPerMonth)}',
                              style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        key: Key('join-${p.id}'),
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                        onPressed: () => runAction(context, () => ref.read(backendProvider).requestMembership(p.id)),
                        child: Text(l.join),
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

/// Groom and event packages: request a quote, then accept it.
class PackagesCard extends ConsumerWidget {
  const PackagesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).on('customer.packages')) return const SizedBox.shrink();
    final l = context.l10n;
    final packages = ref.watch(packagesProvider).value ?? const <ServicePackage>[];
    final requests = ref.watch(packageRequestsProvider).value ?? const <PackageRequest>[];
    final backend = ref.read(backendProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.packages, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            for (final p in packages)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(p.name),
                subtitle: Text('${p.description}\n${context.l10n.perPerson(formatRs(p.pricePerPerson))}'),
                isThreeLine: true,
                trailing: TextButton(
                  key: Key('quote-${p.id}'),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: UstaraColors.charcoalRaised,
                    builder: (_) => _PackageRequestSheet(package: p),
                  ),
                  child: Text(l.requestQuote),
                ),
              ),
            for (final r in requests) ...[
              const Divider(),
              Text(
                '${packages.where((p) => p.id == r.packageId).firstOrNull?.name ?? r.packageId} · '
                '${DateFormat.MMMd(context.lang).format(r.date)} · ${r.people} ${l.people}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              switch (r.status) {
                PackageRequestStatus.requested => Text(
                  l.statusRequested,
                  style: const TextStyle(color: UstaraColors.warn),
                ),
                PackageRequestStatus.confirmed => Text(
                  '${l.statusConfirmed} · ${formatRs(r.quote ?? 0)}',
                  style: const TextStyle(color: UstaraColors.ok),
                ),
                PackageRequestStatus.declined => Text(
                  l.statusDeclined,
                  style: TextStyle(color: UstaraColors.ivoryMuted),
                ),
                PackageRequestStatus.quoted => Row(
                  children: [
                    Expanded(child: Text(l.quoteSent(formatRs(r.quote ?? 0)))),
                    TextButton(
                      onPressed: () => runAction(context, () => backend.answerPackageQuote(r.id, accept: false)),
                      child: Text(l.decline),
                    ),
                    FilledButton(
                      key: Key('accept-${r.id}'),
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                      onPressed: () => runAction(context, () => backend.answerPackageQuote(r.id, accept: true)),
                      child: Text(l.accept),
                    ),
                  ],
                ),
              },
            ],
          ],
        ),
      ),
    );
  }
}

class _PackageRequestSheet extends ConsumerStatefulWidget {
  const _PackageRequestSheet({required this.package});
  final ServicePackage package;

  @override
  ConsumerState<_PackageRequestSheet> createState() => _PackageRequestSheetState();
}

class _PackageRequestSheetState extends ConsumerState<_PackageRequestSheet> {
  DateTime? _date;
  int _people = 1;
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final now = ref.watch(clockProvider)();
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.package.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text(_date == null ? l.pickDate : DateFormat.yMMMd(context.lang).format(_date!)),
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: now,
                lastDate: now.add(const Duration(days: 365)),
                initialDate: now.add(const Duration(days: 7)),
              );
              if (d != null) setState(() => _date = d);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(l.people)),
              IconButton.outlined(
                onPressed: _people > 1 ? () => setState(() => _people--) : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('$_people', style: const TextStyle(fontSize: 20)),
              ),
              IconButton.filled(
                onPressed: _people < 20 ? () => setState(() => _people++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            decoration: InputDecoration(labelText: l.note),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _date == null
                ? null
                : () async {
                    final ok = await runAction(
                      context,
                      () => ref
                          .read(backendProvider)
                          .requestPackage(
                            packageId: widget.package.id,
                            date: _date!,
                            people: _people,
                            notes: _notes.text.trim(),
                          ),
                      success: l.saved,
                    );
                    if (ok && context.mounted) Navigator.of(context).pop();
                  },
            child: Text(l.requestQuote),
          ),
        ],
      ),
    );
  }
}
