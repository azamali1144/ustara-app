import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/insights.dart';
import '../../domain/phone.dart';
import '../../domain/team.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

class _PeriodController extends Notifier<InsightPeriod> {
  @override
  InsightPeriod build() => InsightPeriod.today;
  void set(InsightPeriod p) => state = p;
}

final insightPeriodProvider = NotifierProvider<_PeriodController, InsightPeriod>(_PeriodController.new);

/// Everything the owner may want to know, for today, the week or the month:
/// money, every service done, payments, barbers, busy times, new customers
/// with phone and time, top and missing customers, bookings and ratings.
final insightsProvider = Provider<AsyncValue<ShopInsights>>((ref) {
  final now = ref.watch(clockProvider)();
  final (from, to) = periodRange(ref.watch(insightPeriodProvider), now);
  final today = DateTime(now.year, now.month, now.day);
  // Bills from 90 days back, so "came back" and "not seen for 30 days" work.
  final historyFrom = from.subtract(const Duration(days: 90));
  final bills = ref.watch(
    billsInRangeProvider((from: historyFrom, to: today.add(const Duration(days: 1)), barberId: null)),
  );
  final bookings = ref.watch(bookingsBetweenProvider((from: from, to: to)));
  final customers = ref.watch(customersProvider);
  final expenses = ref.watch(expensesProvider((from: from, to: to)));
  final reviews = ref.watch(reviewsProvider);
  if (bills.hasError) return AsyncError(bills.error!, bills.stackTrace ?? StackTrace.current);
  if (customers.hasError) return AsyncError(customers.error!, customers.stackTrace ?? StackTrace.current);
  if (!bills.hasValue || !bookings.hasValue || !customers.hasValue) return const AsyncLoading();
  return AsyncData(
    buildInsights(
      from: from,
      to: to,
      now: now,
      history: bills.value!,
      bookings: bookings.value!,
      customers: customers.value!,
      expenses: expenses.value ?? const [],
      reviews: reviews.value ?? const <Review>[],
    ),
  );
});

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final period = ref.watch(insightPeriodProvider);
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              for (final (p, label) in [
                (InsightPeriod.today, l.pToday),
                (InsightPeriod.week, l.pWeek),
                (InsightPeriod.month, l.pMonth),
                (InsightPeriod.last30, l.p30),
              ])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    key: Key('period-${p.name}'),
                    label: Text(label),
                    selected: period == p,
                    onSelected: (_) => ref.read(insightPeriodProvider.notifier).set(p),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: AsyncView(
            value: ref.watch(insightsProvider),
            builder: (x) => _InsightsBody(x: x),
          ),
        ),
      ],
    );
  }
}

class _InsightsBody extends ConsumerWidget {
  const _InsightsBody({required this.x});
  final ShopInsights x;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final services = ref.watch(serviceMapProvider);
    final barbers = ref.watch(barberMapProvider);
    final now = ref.watch(clockProvider)();
    final serviceRows = x.services.entries.toList()..sort((a, b) => b.value.count.compareTo(a.value.count));
    final maxService = serviceRows.isEmpty ? 1 : serviceRows.first.value.count;
    final methodRows = x.methods.entries.toList()..sort((a, b) => b.value.amount.compareTo(a.value.amount));
    final barberRows = x.barbers.values.toList()..sort((a, b) => b.sales.compareTo(a.sales));
    final maxBarber = barberRows.isEmpty ? 1 : barberRows.first.sales.clamp(1, 1 << 31);
    return ListView(
      key: const Key('insights-list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        // Money
        StatGrid(
          children: [
            StatTile(label: l.iSales, value: formatRs(x.sales), icon: Icons.payments_outlined),
            StatTile(label: l.iClients, value: '${x.bills}', icon: Icons.content_cut),
            StatTile(label: l.iAvgBill, value: formatRs(x.averageBill), icon: Icons.receipt_long_outlined),
            StatTile(label: l.iNewToday, value: '${x.newCustomers.length}', icon: Icons.person_add_alt),
            StatTile(label: l.iExpenses, value: formatRs(x.expenses), icon: Icons.shopping_bag_outlined),
            StatTile(label: l.iProfit, value: formatRs(x.profit), icon: Icons.savings_outlined),
          ],
        ),
        if (x.bills == 0)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l.iEmpty, style: const TextStyle(color: UstaraColors.ivoryMuted)),
          ),

        // Every service
        SectionTitle(l.iServices(x.serviceCount)),
        _Panel(
          children: [
            for (final e in serviceRows)
              _BarRow(
                label: services[e.key]?.name(lang) ?? e.key,
                value: '${l.iTimes(e.value.count)} · ${formatRs(e.value.amount)}',
                fraction: e.value.count / maxService,
              ),
          ],
        ),

        // New customers with phone and time
        SectionTitle(
          l.iNewCustomers(x.newCustomers.length),
          trailing: x.newCustomers.isEmpty
              ? null
              : TextButton.icon(
                  key: const Key('copy-new-customers'),
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(l.iCopy),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: newCustomersText(
                          x.newCustomers,
                          (t) => '${DateFormat.MMMd(lang).format(t)} ${formatTimeIn(lang, t)}',
                        ),
                      ),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.iCopied)));
                    }
                  },
                ),
        ),
        Card(
          child: Column(
            children: [
              if (x.newCustomers.isEmpty) ListTile(title: Text(l.iNoNew)),
              for (final c in x.newCustomers.take(50))
                ListTile(
                  key: Key('new-customer-${c.id}'),
                  leading: Avatar(c.name),
                  title: Text(c.name.isEmpty ? '-' : c.name),
                  subtitle: Text('${displayPkPhone(c.phone)}\n${_sourceLabel(context, c.source)}', textDirection: null),
                  isThreeLine: true,
                  trailing: Text(
                    '${_dayLabel(context, c.registeredAt!, now)}\n${formatTime(context, c.registeredAt!)}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 12, color: UstaraColors.ivoryMuted),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l.iTotalCustomers(x.totalCustomers),
                    style: const TextStyle(color: UstaraColors.ivoryMuted),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Barbers
        SectionTitle(l.iBarbers),
        Card(
          child: Column(
            children: [
              for (final b in barberRows)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      Avatar(barbers[b.barberId]?.name ?? b.barberId, photoUrl: barbers[b.barberId]?.photoUrl),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    barbers[b.barberId]?.name ?? b.barberId,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                ),
                                if (b.rating != null)
                                  Text(
                                    '${b.rating!.toStringAsFixed(1)} ★',
                                    style: const TextStyle(color: UstaraColors.brass),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            _Bar(fraction: b.sales / maxBarber),
                            const SizedBox(height: 4),
                            Text(
                              l.iBarberLine(b.clients, formatRs(b.sales), formatRs(b.average)),
                              style: const TextStyle(fontSize: 13),
                            ),
                            if (b.topService != null)
                              Text(
                                '${l.iTopService(services[b.topService]?.name(lang) ?? b.topService!)} · ${l.iTips}: ${formatRs(b.tips)}',
                                style: const TextStyle(fontSize: 12, color: UstaraColors.ivoryMuted),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Payments
        SectionTitle(l.iMethods),
        _Panel(
          children: [
            for (final e in methodRows)
              _BarRow(
                label: paymentLabel(context, e.key),
                value: '${formatRs(e.value.amount)} (${e.value.count})',
                fraction: x.sales == 0 ? 0 : e.value.amount / x.sales,
              ),
          ],
        ),

        // Busy times
        SectionTitle(l.iBusyHours),
        _HourChart(byHour: x.byHour, lang: lang),
        SectionTitle(l.iBusyDays),
        _Panel(
          children: [
            for (var d = 0; d < 7; d++)
              if (x.byWeekday[d] > 0)
                _BarRow(
                  label: DateFormat.EEEE(lang).format(DateTime(2024, 1, 1 + d)),
                  value: formatRs(x.byWeekday[d]),
                  fraction: x.byWeekday[d] / x.byWeekday.reduce((a, b) => a > b ? a : b),
                ),
          ],
        ),

        // Customers
        SectionTitle(l.iCustomers),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l.iNewVsReturning(x.uniqueClients, x.returningClients, x.uniqueClients - x.returningClients),
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ),
        if (x.topCustomers.isNotEmpty) ...[
          SectionTitle(l.iTopCustomers),
          Card(
            child: Column(
              children: [
                for (final (i, t) in x.topCustomers.take(5).indexed)
                  ListTile(
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: UstaraColors.darkBrass,
                      child: Text('${i + 1}', style: const TextStyle(fontSize: 13, color: UstaraColors.ivory)),
                    ),
                    title: Text(t.name),
                    subtitle: Text(l.iVisitsSpend(t.visits, formatRs(t.spend))),
                  ),
              ],
            ),
          ),
        ],
        if (x.missing.isNotEmpty) ...[
          SectionTitle(l.iMissing),
          Card(
            child: Column(
              children: [
                for (final t in x.missing.take(8))
                  ListTile(
                    leading: const Icon(Icons.person_search, color: UstaraColors.warn),
                    title: Text(t.name),
                    subtitle: Text(l.iLastSeen(now.difference(t.lastVisit!).inDays)),
                  ),
              ],
            ),
          ),
        ],

        // Bookings and queue
        SectionTitle(l.iBookings),
        _Panel(
          children: [
            _Line(l.iAppBookings, '${x.appBookings}'),
            _Line(l.iWalkIns, '${x.walkIns}'),
            _Line(l.iNoShows, '${x.noShows}', warn: x.noShows > 0),
            _Line(l.iCancelled, '${x.cancelled}'),
            if (x.averageWaitMinutes != null) _Line(l.iAvgWait, l.iMinutes(x.averageWaitMinutes!)),
          ],
        ),

        // Discounts, free cuts, deleted bills
        SectionTitle(l.iDiscounts),
        _Panel(
          children: [
            _Line(l.iDiscountGiven, formatRs(x.discounts)),
            _Line(l.iFreeCuts(x.freeCuts), formatRs(x.freeCutValue)),
            _Line(l.iMembership, formatRs(x.membershipCovered)),
            _Line(l.iTips, formatRs(x.tips)),
            _Line(l.iVoided(x.voided), formatRs(x.voidedAmount), warn: x.voided > 0),
          ],
        ),

        // Ratings
        if (x.averageRating != null) ...[
          SectionTitle(l.iRatings),
          Card(
            child: ListTile(
              leading: const Icon(Icons.star, color: UstaraColors.brass),
              title: Text(l.iRatingLine(x.averageRating!.toStringAsFixed(1), x.ratings)),
            ),
          ),
        ],
      ],
    );
  }
}

String _sourceLabel(BuildContext context, String source) {
  final l = context.l10n;
  return switch (source) {
    'counter' => l.srcCounter,
    'whatsapp' => l.srcWhatsapp,
    _ => l.srcApp,
  };
}

String _dayLabel(BuildContext context, DateTime t, DateTime now) {
  final day = DateTime(t.year, t.month, t.day);
  if (day == DateTime(now.year, now.month, now.day)) return context.l10n.pToday;
  return DateFormat.MMMd(context.lang).format(t);
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: children.isEmpty
            ? [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text('-', style: TextStyle(color: UstaraColors.ivoryMuted)),
                ),
              ]
            : children,
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});
  final double fraction;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: Stack(
      children: [
        Container(height: 8, color: UstaraColors.charcoalLine),
        FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          child: Container(height: 8, color: UstaraColors.brass),
        ),
      ],
    ),
  );
}

class _BarRow extends StatelessWidget {
  const _BarRow({required this.label, required this.value, required this.fraction});
  final String label;
  final String value;
  final double fraction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        _Bar(fraction: fraction),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.warn = false});
  final String label;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: warn ? UstaraColors.warn : null),
        ),
      ],
    ),
  );
}

/// Sales by hour from 10 am to midnight, as small columns.
class _HourChart extends StatelessWidget {
  const _HourChart({required this.byHour, required this.lang});
  final List<int> byHour;
  final String lang;

  @override
  Widget build(BuildContext context) {
    const hours = [10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23];
    final max = hours.map((h) => byHour[h]).fold(1, (a, b) => a > b ? a : b);
    final peak = hours.reduce((a, b) => byHour[a] >= byHour[b] ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
        child: Column(
          children: [
            SizedBox(
              height: 90,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final h in hours)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: FractionallySizedBox(
                            heightFactor: (byHour[h] / max).clamp(0.02, 1.0),
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              decoration: BoxDecoration(
                                color: h == peak && byHour[h] > 0 ? UstaraColors.brass : UstaraColors.darkBrass,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  for (final h in hours)
                    Expanded(
                      child: Text(
                        h % 2 == 0 ? '${h > 12 ? h - 12 : h}' : '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10, color: UstaraColors.ivoryMuted),
                      ),
                    ),
                ],
              ),
            ),
            if (byHour[peak] > 0) ...[
              const SizedBox(height: 6),
              Text(
                '${formatTimeIn(lang, DateTime(2024, 1, 1, peak))} – ${formatTimeIn(lang, DateTime(2024, 1, 1, peak + 1))}',
                style: const TextStyle(color: UstaraColors.brass),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
