import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/growth.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

String tierName(L10n l, Tier t) => switch (t) {
  Tier.member => l.tierMember,
  Tier.regular => l.tierRegular,
  Tier.gold => l.tierGold,
  Tier.brass => l.tierBrass,
};

List<String> tierPerks(L10n l, Tier t) => [
  l.perkStamp,
  if (t.index >= Tier.regular.index) l.perkPriority,
  if (t.index >= Tier.gold.index) l.perkTowel,
  if (t.index >= Tier.brass.index) l.perkBirthday,
];

/// Regular, Gold, Brass after a few visits; perks, no points maths.
class TierCard extends ConsumerWidget {
  const TierCard({super.key, required this.card});
  final LoyaltyCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tier = tierFor(card.visits);
    final next = visitsToNextTier(card.visits);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.workspace_premium, color: UstaraColors.brass, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.yourTier, style: TextStyle(color: UstaraColors.ivoryMuted)),
                      Text(
                        tierName(l, tier),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final p in tierPerks(l, tier))
              Row(
                children: [
                  const Icon(Icons.check, size: 16, color: UstaraColors.ok),
                  const SizedBox(width: 6),
                  Expanded(child: Text(p)),
                ],
              ),
            const SizedBox(height: 8),
            Text(next == null ? l.topTier : l.visitsToTier(next), style: TextStyle(color: UstaraColors.ivoryMuted)),
          ],
        ),
      ),
    );
  }
}

/// Referral code to share, plus a box for a friend's code.
class ReferralCard extends ConsumerStatefulWidget {
  const ReferralCard({super.key, required this.card});
  final LoyaltyCard card;

  @override
  ConsumerState<ReferralCard> createState() => _ReferralCardState();
}

class _ReferralCardState extends ConsumerState<ReferralCard> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(appConfigProvider).on('customer.referrals')) return const SizedBox.shrink();
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value!;
    final reward = (ref.watch(settingsProvider).value ?? const ShopSettings()).referralReward;
    final code = me.referralCode ?? referralCode(me.name, me.id);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.referFriend, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            const SizedBox(height: 4),
            Text(l.referHint(formatRs(reward))),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('referral-code'),
              icon: const Icon(Icons.copy),
              label: Text(code, style: const TextStyle(fontSize: 20, letterSpacing: 2)),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(
                    text: 'USTARA Barber Co.: use my code $code for ${formatRs(reward)} off your first cut.',
                  ),
                );
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.copied)));
              },
            ),
            if (widget.card.credit > 0) ...[
              const SizedBox(height: 10),
              Text(
                l.creditReady(formatRs(widget.card.credit)),
                style: const TextStyle(color: UstaraColors.ok, fontWeight: FontWeight.w600),
              ),
            ],
            if (widget.card.referredBy == null && widget.card.visits <= 1) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _code,
                      decoration: InputDecoration(labelText: l.haveCode),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                    onPressed: () =>
                        runAction(context, () => ref.read(backendProvider).applyReferral(_code.text), success: l.saved),
                    child: Text(l.apply),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
