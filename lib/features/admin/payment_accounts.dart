import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

/// Owner sets where customers send money; the counter shows these details.
class PaymentAccountsCard extends ConsumerStatefulWidget {
  const PaymentAccountsCard({super.key});

  @override
  ConsumerState<PaymentAccountsCard> createState() => _PaymentAccountsCardState();
}

class _PaymentAccountsCardState extends ConsumerState<PaymentAccountsCard> {
  static const _keys = [
    'accountTitle',
    'jazzCashNumber',
    'easypaisaNumber',
    'raastId',
    'bankName',
    'iban',
    'cardMachine',
  ];
  final _c = {for (final k in _keys) k: TextEditingController()};
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider).value;
    if (s != null && !_loaded) {
      final m = s.paymentAccountsMap();
      for (final k in _keys) {
        _c[k]!.text = (m[k] as String?) ?? '';
      }
      _loaded = true;
    }
    final labels = {
      'accountTitle': l.accountTitle,
      'jazzCashNumber': paymentLabel(context, PaymentMethod.jazzCash),
      'easypaisaNumber': paymentLabel(context, PaymentMethod.easypaisa),
      'raastId': l.raastId,
      'bankName': l.bankName,
      'iban': 'IBAN',
      'cardMachine': l.cardMachine,
    };
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.account_balance_wallet_outlined, color: UstaraColors.brass),
        title: Text(l.paymentAccounts),
        subtitle: Text(l.paymentAccountsHint),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final k in _keys) ...[
            TextField(
              key: Key('acct-$k'),
              controller: _c[k],
              textDirection: k == 'accountTitle' || k == 'bankName' || k == 'cardMachine' ? null : TextDirection.ltr,
              decoration: InputDecoration(labelText: labels[k]),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton(
            key: const Key('acct-save'),
            onPressed: () => runAction(
              context,
              () => ref.read(backendProvider).updatePaymentAccounts({for (final k in _keys) k: _c[k]!.text.trim()}),
              success: l.saved,
            ),
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}
