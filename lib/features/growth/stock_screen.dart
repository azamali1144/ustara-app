import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/growth.dart';
import '../../domain/models.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';
import '../scale/staff_scale.dart';

/// Partner's stock list with reorder flags, today's expenses, and WhatsApp
/// chats the AI assistant handed over.
class StockScreen extends ConsumerWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final stock = ref.watch(stockProvider).value ?? const <StockItem>[];
    final expenses =
        ref.watch(expensesProvider((from: today, to: today.add(const Duration(days: 1))))).value ?? const <Expense>[];
    final chats = ref.watch(handoversProvider).value ?? const <ChatHandover>[];
    final backend = ref.read(backendProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        const ShopRequestsSection(),
        if (chats.isNotEmpty) ...[
          SectionTitle(l.whatsappChats),
          for (final c in chats)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.chat, color: UstaraColors.ok),
                  title: Text(c.customerName),
                  subtitle: Text(c.lastMessage),
                  trailing: TextButton(
                    onPressed: () => runAction(context, () => backend.resolveHandover(c.id)),
                    child: Text(l.markHandled),
                  ),
                ),
              ),
            ),
        ],
        SectionTitle(
          l.navStock,
          trailing: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l.addItem),
            onPressed: () => _addItem(context, ref),
          ),
        ),
        for (final s in stock)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                title: Text(s.name),
                subtitle: Text(
                  '${s.quantity} ${s.unit}${s.isLow ? ' · ${l.stockLow}' : ''}',
                  style: TextStyle(color: s.isLow ? UstaraColors.warn : UstaraColors.ivoryMuted),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton.outlined(
                      key: Key('stock-minus-${s.id}'),
                      icon: const Icon(Icons.remove),
                      onPressed: () => runAction(context, () => backend.adjustStock(s.id, -1)),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      icon: const Icon(Icons.add),
                      onPressed: () => runAction(context, () => backend.adjustStock(s.id, 1)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        SectionTitle(
          l.expensesToday,
          trailing: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l.addExpense),
            onPressed: () => _addExpense(context, ref),
          ),
        ),
        for (final e in expenses)
          ListTile(
            title: Text(e.note),
            subtitle: e.pending ? Text(l.pending, style: const TextStyle(color: UstaraColors.warn)) : null,
            trailing: Text(formatRs(e.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }

  Future<void> _addItem(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final name = TextEditingController();
    final qty = TextEditingController();
    final reorder = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.addItem),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: l.name),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: qty,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.quantity),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reorder,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.reorderAt),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.add)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runAction(
        context,
        () => ref
            .read(backendProvider)
            .addStockItem(name.text.trim(), int.tryParse(qty.text) ?? 0, int.tryParse(reorder.text) ?? 0),
      );
    }
  }

  Future<void> _addExpense(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final amount = TextEditingController();
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.addExpense),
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
              controller: note,
              decoration: InputDecoration(labelText: l.note),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.add)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runAction(
        context,
        () => ref.read(backendProvider).recordExpense(int.tryParse(amount.text) ?? 0, note.text.trim()),
      );
    }
  }
}
