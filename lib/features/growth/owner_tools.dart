import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/growth.dart';
import '../../domain/team.dart';
import '../../domain/models.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// Salary + commission + tips - advances for each barber this month.
/// The owner checks and marks paid.
class PayrollCard extends ConsumerWidget {
  const PayrollCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final now = ref.watch(clockProvider)();
    final from = DateTime(now.year, now.month);
    final to = DateTime(now.year, now.month + 1);
    final month = monthKey(now);
    final barbers = ref.watch(barbersProvider).value ?? const <Barber>[];
    final rules = ref.watch(payRulesProvider).value ?? const <String, PayRule>{};
    final bills = ref.watch(billsInRangeProvider((from: from, to: to, barberId: null))).value ?? const <Bill>[];
    final approvals = ref.watch(approvalsProvider).value ?? const <ApprovalRequest>[];
    final paid = ref.watch(paidPayslipsProvider(month)).value ?? const <String>{};
    int advancesFor(String barberId) => approvals
        .where(
          (a) =>
              a.type == ApprovalType.advance &&
              a.status == ApprovalStatus.approved &&
              a.refId == barberId &&
              !a.createdAt.isBefore(from) &&
              a.createdAt.isBefore(to),
        )
        .fold(0, (s, a) => s + a.amount);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.payroll, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            for (final b in barbers) ...[
              const Divider(height: 24),
              Builder(
                builder: (context) {
                  final rule = rules[b.id] ?? const PayRule();
                  final slip = payslip(barberId: b.id, monthBills: bills, rule: rule, advances: advancesFor(b.id));
                  final isPaid = paid.contains(b.id);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Avatar(b.name, radius: 16, photoUrl: b.photoUrl),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(b.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                          ),
                          OutlinedButton.icon(
                            key: Key('edit-pay-${b.id}'),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: Text(l.editPay),
                            onPressed: () => _editRule(context, ref, b, rule),
                          ),
                        ],
                      ),
                      _line(l.payRuleNow, '${formatRs(rule.monthlySalary)} + ${rule.commissionPercent}%'),
                      _line(l.cuts, '${slip.cuts} · ${formatRs(slip.sales)}'),
                      _line(l.salary, formatRs(slip.salary)),
                      _line(l.commission, formatRs(slip.commission)),
                      _line(l.tips, formatRs(slip.tips)),
                      _line(l.advances, '-${formatRs(slip.advances)}'),
                      _line(l.net, formatRs(slip.net), bold: true),
                      const SizedBox(height: 6),
                      isPaid
                          ? Text('✓ ${l.paid}', style: const TextStyle(color: UstaraColors.ok))
                          : OutlinedButton(
                              key: Key('pay-${b.id}'),
                              onPressed: () =>
                                  runAction(context, () => ref.read(backendProvider).markPayslipPaid(month, slip)),
                              child: Text(l.markPaid),
                            ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: UstaraColors.ivoryMuted)),
        ),
        Text(
          value,
          style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400, fontSize: bold ? 17 : 14),
        ),
      ],
    ),
  );

  Future<void> _editRule(BuildContext context, WidgetRef ref, Barber b, PayRule rule) async {
    final l = context.l10n;
    final salary = TextEditingController(text: '${rule.monthlySalary}');
    final pct = TextEditingController(text: '${rule.commissionPercent}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${b.name}: ${l.editPay}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: salary,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.salary),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: pct,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.commissionPercent),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.save)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runAction(
        context,
        () => ref
            .read(backendProvider)
            .setPayRule(
              b.id,
              PayRule(
                monthlySalary: int.tryParse(salary.text) ?? 0,
                commissionPercent: (int.tryParse(pct.text) ?? 0).clamp(0, 100),
              ),
            ),
      );
    }
  }
}

/// Paste a Google or app review; the AI drafts a polite reply to copy.
class ReviewHelperCard extends ConsumerStatefulWidget {
  const ReviewHelperCard({super.key});

  @override
  ConsumerState<ReviewHelperCard> createState() => _ReviewHelperCardState();
}

class _ReviewHelperCardState extends ConsumerState<ReviewHelperCard> {
  final _review = TextEditingController();
  String? _reply;
  bool _busy = false;

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final reviews = ref.watch(reviewsProvider).value ?? const <Review>[];
    final barbers = ref.watch(barberMapProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.reviewHelper, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            const SizedBox(height: 4),
            Text(l.reviewHelperExplain, style: const TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13)),
            const SizedBox(height: 10),
            Text(l.customerReviews, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (reviews.isEmpty) Text(l.noReviewsYet, style: const TextStyle(color: UstaraColors.ivoryMuted)),
            for (final r in reviews.take(10))
              ListTile(
                key: Key('review-${r.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Text(
                  '★' * r.stars,
                  style: TextStyle(color: r.stars <= 2 ? UstaraColors.danger : UstaraColors.brass),
                ),
                title: Text(r.comment.isEmpty ? '-' : r.comment),
                subtitle: Text(
                  '${r.customerName}${barbers[r.barberId] == null ? '' : ' · ${barbers[r.barberId]!.name}'} · ${formatTime(context, r.createdAt)}',
                ),
                trailing: const Icon(Icons.edit_note),
                onTap: () => setState(() {
                  _review.text = r.comment;
                  _reply = null;
                }),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: _review,
              maxLines: 3,
              decoration: InputDecoration(hintText: l.pasteReview),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      await runAction(context, () async {
                        final r = await ref
                            .read(backendProvider)
                            .draftReviewReply(_review.text, language: context.lang);
                        if (mounted) setState(() => _reply = r);
                      });
                      if (mounted) setState(() => _busy = false);
                    },
              child: Text(l.draftReply),
            ),
            if (_reply != null) ...[
              const SizedBox(height: 12),
              SelectableText(_reply!),
              TextButton.icon(
                icon: const Icon(Icons.copy),
                label: Text(l.copy),
                onPressed: () => Clipboard.setData(ClipboardData(text: _reply!)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
