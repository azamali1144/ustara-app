import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/voice_action.dart';
import '../../domain/phone.dart';
import '../../theme/ustara_theme.dart';
import '../common/voice.dart';
import 'backoffice.dart';
import 'owner_profile.dart';
import 'insights_screen.dart';
import '../common/widgets.dart';
import 'control_room.dart';
import '../customer/customer_shell.dart' show ProfileScreen;
import '../growth/owner_tools.dart';
import 'payment_accounts.dart';
import 'team_screen.dart';
import '../growth/tv_screen.dart';
import '../scale/staff_scale.dart';
import '../partner/partner_shell.dart' show FloorBoard;

/// Built for checking in for a few minutes a day: numbers first, then what
/// is waiting.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final config = ref.watch(appConfigProvider);
    final pending = (ref.watch(approvalsProvider).value ?? const [])
        .where((a) => a.status == ApprovalStatus.pending)
        .length;
    return RoleShell(
      floatingAction: config.on('admin.voice') ? const VoiceFab() : null,
      hiddenScreens: config.hiddenScreens(Role.admin),
      screens: roleScreens[Role.admin]!,
      tabs: [
        (Icons.insights, l.navHome, const AdminDashboard()),
        (Icons.bar_chart, l.navInsights, const InsightsScreen()),
        (Icons.groups_outlined, l.navTeam, const TeamScreen()),
        (
          pending > 0 ? Icons.mark_email_unread : Icons.inbox_outlined,
          '${l.navInbox}${pending > 0 ? ' ($pending)' : ''}',
          const InboxScreen(),
        ),
        (Icons.person_outline, l.navMe, const AdminMe()),
      ],
    );
  }
}

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final bills = ref.watch(todayBillsProvider).value ?? const <Bill>[];
    final bookings = ref.watch(todayBookingsProvider).value ?? const <Booking>[];
    final barbers = ref.watch(barberMapProvider);
    final cash = ref.watch(todayCashProvider).value;
    final summary = summarizeDay(bills);
    final busy = bookings.where((b) => b.status == BookingStatus.inChair).length;
    final queued = bookings.where((b) => b.status == BookingStatus.queued).length;
    final pending = (ref.watch(approvalsProvider).value ?? const <ApprovalRequest>[])
        .where((a) => a.status == ApprovalStatus.pending)
        .toList();
    final drawer = cash == null
        ? null
        : (cash.isClosed ? cash.countedCash : expectedCash(openingCash: cash.openingCash, bills: bills));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BranchesCard(),
        const SizedBox(height: 12),
        const AskShopCard(),
        const SizedBox(height: 16),
        Text(l.dailySummary, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        StatGrid(
          children: [
            StatTile(label: l.sales, value: formatRs(summary.sales), icon: Icons.payments_outlined),
            StatTile(label: l.cuts, value: '${summary.cuts}', icon: Icons.content_cut),
            StatTile(label: l.chairsBusy, value: '$busy / ${barbers.length}', icon: Icons.chair_outlined),
            StatTile(label: l.waitingInQueue, value: '$queued', icon: Icons.groups_outlined),
            StatTile(
              label: l.cashInDrawer,
              value: drawer == null ? '-' : formatRs(drawer),
              icon: Icons.account_balance_wallet_outlined,
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const Key('live-floor'),
          icon: const Icon(Icons.grid_view),
          label: Text(l.liveFloor),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: Text(l.navFloor)),
                body: const FloorBoard(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const FootfallTile(),
        if (pending.isNotEmpty) ...[
          SectionTitle('${l.waitingForYou} (${pending.length})'),
          for (final a in pending.take(3)) ApprovalCard(request: a),
        ],
        SectionTitle(l.byBarber),
        Card(
          child: Column(
            children: [
              for (final e in summary.byBarber.entries)
                ListTile(
                  leading: Avatar(barbers[e.key]?.name ?? e.key, photoUrl: barbers[e.key]?.photoUrl),
                  title: Text(barbers[e.key]?.name ?? e.key),
                  trailing: Text('${l.cuts}: ${e.value}'),
                ),
            ],
          ),
        ),
        SectionTitle(l.byPayment),
        Card(
          child: Column(
            children: [
              for (final e in summary.byMethod.entries)
                ListTile(title: Text(paymentLabel(context, e.key)), trailing: Text(formatRs(e.value))),
            ],
          ),
        ),
      ],
    );
  }
}

/// Requests to decide, and alerts to know about, in one place.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l.navApprovals),
              Tab(text: l.navAlerts),
            ],
          ),
          const Expanded(child: TabBarView(children: [ApprovalsScreen(), AlertsScreen()])),
        ],
      ),
    );
  }
}

class ApprovalsScreen extends ConsumerWidget {
  const ApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(approvalsProvider),
    builder: (all) {
      final pending = all.where((a) => a.status == ApprovalStatus.pending).toList();
      final done = all.where((a) => a.status != ApprovalStatus.pending).take(20);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (pending.isEmpty) EmptyNote(context.l10n.nothingPending),
          for (final a in pending) ApprovalCard(request: a),
          if (done.isNotEmpty) SectionTitle(context.l10n.history),
          for (final a in done)
            ListTile(
              title: Text(a.summary),
              subtitle: a.decisionNote.isEmpty ? null : Text('${context.l10n.reason}: ${a.decisionNote}'),
              trailing: Icon(
                a.status == ApprovalStatus.approved ? Icons.check : Icons.close,
                color: a.status == ApprovalStatus.approved ? UstaraColors.ok : UstaraColors.danger,
              ),
            ),
        ],
      );
    },
  );
}

class ApprovalCard extends ConsumerWidget {
  const ApprovalCard({super.key, required this.request});
  final ApprovalRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final backend = ref.read(backendProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(request.summary, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              if (request.reason.isNotEmpty)
                Text('${l.reason}: ${request.reason}', style: TextStyle(color: UstaraColors.ivoryMuted)),
              Text(
                formatTime(context, request.createdAt),
                style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: Key('reject-${request.id}'),
                      onPressed: () async {
                        final note = await askRejectReason(context);
                        if (note == null || !context.mounted) return;
                        await runAction(context, () => backend.decideApproval(request.id, false, note: note));
                      },
                      child: Text(l.reject),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: Key('approve-${request.id}'),
                      onPressed: () => runAction(context, () => backend.decideApproval(request.id, true)),
                      child: Text(l.approve),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(alertsProvider),
    builder: (alerts) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (alerts.isEmpty) EmptyNote(context.l10n.noAlerts),
        for (final a in alerts) AlertTile(alert: a),
      ],
    ),
  );
}

class AlertTile extends StatelessWidget {
  const AlertTile({super.key, required this.alert});
  final ShopAlert alert;

  static const _icons = {
    AlertKind.lowRating: Icons.star_half,
    AlertKind.cashDifference: Icons.money_off,
    AlertKind.discountOverLimit: Icons.local_offer_outlined,
    AlertKind.billDeleted: Icons.delete_outline,
    AlertKind.lowStock: Icons.inventory_2_outlined,
    AlertKind.lateOpening: Icons.schedule,
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      child: ListTile(
        leading: Icon(_icons[alert.kind], color: UstaraColors.warn),
        title: Text(alert.message),
        subtitle: Text(DateFormat.MMMd(context.lang).add_jm().format(alert.createdAt)),
      ),
    ),
  );
}

class AdminMe extends StatelessWidget {
  const AdminMe({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const OwnerProfileCard(),
      const SizedBox(height: 12),
      const BackofficeCard(),
      const SizedBox(height: 12),
      const PayrollCard(),
      const SizedBox(height: 12),
      const ControlRoomCard(),
      const SizedBox(height: 12),
      const PaymentAccountsCard(),
      const SizedBox(height: 12),
      const ReviewHelperCard(),
      const SizedBox(height: 12),
      const AddBranchButton(),
      const SizedBox(height: 12),
      const InviteStaffCard(),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        icon: const Icon(Icons.tv),
        label: Text(context.l10n.openTv),
        onPressed: () => openTvScreen(context),
      ),
      const SizedBox(height: 420, child: ProfileScreen()),
    ],
  );
}

/// Adding a staff member takes under a minute: name, phone, role.
class InviteStaffCard extends ConsumerStatefulWidget {
  const InviteStaffCard({super.key});

  @override
  ConsumerState<InviteStaffCard> createState() => _InviteStaffCardState();
}

class _InviteStaffCardState extends ConsumerState<InviteStaffCard> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  Role _role = Role.barber;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.inviteStaff, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            Text(l.inviteHint, style: TextStyle(color: UstaraColors.ivoryMuted)),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: l.name),
            ),
            const SizedBox(height: 10),
            PhoneField(controller: _phone),
            const SizedBox(height: 10),
            SegmentedButton<Role>(
              segments: [
                ButtonSegment(value: Role.barber, label: Text(l.roleBarber)),
                ButtonSegment(value: Role.partner, label: Text(l.rolePartner)),
                ButtonSegment(value: Role.admin, label: Text(l.roleAdmin)),
              ],
              selected: {_role},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final ok = await runAction(
                  context,
                  () => ref
                      .read(backendProvider)
                      .inviteStaff(
                        name: _name.text.trim(),
                        phone: normalizePkPhone(_phone.text) ?? _phone.text,
                        role: _role,
                      ),
                  success: l.staffAdded,
                );
                if (ok) {
                  _name.clear();
                  _phone.clear();
                }
              },
              child: Text(l.add),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks why a request is turned down: tap a common reason or type one.
Future<String?> askRejectReason(BuildContext context) {
  final l = context.l10n;
  final c = TextEditingController();
  final reasons = [l.rejectNoBudget, l.rejectTooMuch, l.rejectTalkFirst, l.rejectNotNow];
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(l.rejectWhy),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in reasons)
                    ChoiceChip(selected: c.text == r, label: Text(r), onSelected: (_) => setState(() => c.text = r)),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('reject-reason'),
                controller: c,
                maxLines: 2,
                decoration: InputDecoration(labelText: l.reason),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.back)),
          FilledButton(
            key: const Key('reject-send'),
            onPressed: c.text.trim().isEmpty ? null : () => Navigator.pop(ctx, c.text.trim()),
            child: Text(l.reject),
          ),
        ],
      ),
    ),
  );
}
