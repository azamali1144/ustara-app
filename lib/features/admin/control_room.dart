import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/control_room.dart';
import '../../domain/models.dart';
import '../../theme/ustara_theme.dart';
import '../common/download.dart';
import '../common/widgets.dart';

/// Owner > Me > Control room: the "shop setup", marketing and records parts
/// of the web portal plan. Same screens in the app and the web portal; the
/// web portal shows them wide.
class ControlRoomCard extends StatelessWidget {
  const ControlRoomCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget tile(String key, IconData icon, String title, String sub, Widget page) => ListTile(
      key: Key(key),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: UstaraColors.brass, size: 28),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(sub),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(title)),
            body: Center(
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 860), child: page),
            ),
          ),
        ),
      ),
    );
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
            child: Text(l.crTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l.crSubtitle, style: TextStyle(color: UstaraColors.ivoryMuted)),
          ),
          tile('cr-services', Icons.content_cut, l.servicesPrices, l.servicesPricesSub, const ServicesPricesPage()),
          const Divider(height: 1),
          tile('cr-hours', Icons.schedule, l.hoursLimits, l.hoursLimitsSub, const HoursLimitsPage()),
          const Divider(height: 1),
          tile('cr-offers', Icons.local_offer_outlined, l.offersTitle, l.offersSub, const OffersPage()),
          const Divider(height: 1),
          tile('cr-campaign', Icons.campaign_outlined, l.campaignTitle, l.campaignSub, const CampaignPage()),
          const Divider(height: 1),
          tile('cr-export', Icons.table_view_outlined, l.exportTitle, l.exportSub, const ExportPage()),
          const Divider(height: 1),
          tile('cr-audit', Icons.history, l.auditTitle, l.auditSub, const AuditPage()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Services and prices

class ServicesPricesPage extends ConsumerWidget {
  const ServicesPricesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final services = ref.watch(allServicesProvider).value ?? const <Service>[];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.servicesPricesSub, style: TextStyle(color: UstaraColors.ivoryMuted)),
        const SizedBox(height: 12),
        for (final s in services)
          Card(
            child: ListTile(
              key: Key('svc-edit-${s.id}'),
              title: Text('${s.nameEn} · ${s.nameUr}'),
              subtitle: Text('${formatRs(s.price)} · ${l.minutes(s.minutes)}${s.active ? '' : ' · ${l.hiddenLabel}'}'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _editService(context, ref, s),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('svc-add'),
          icon: const Icon(Icons.add),
          label: Text(l.addService),
          onPressed: () =>
              _editService(context, ref, const Service(id: '', nameEn: '', nameUr: '', price: 500, minutes: 30)),
        ),
      ],
    );
  }

  Future<void> _editService(BuildContext context, WidgetRef ref, Service s) async {
    final l = context.l10n;
    final en = TextEditingController(text: s.nameEn);
    final ur = TextEditingController(text: s.nameUr);
    final price = TextEditingController(text: '${s.price}');
    final minutes = TextEditingController(text: '${s.minutes}');
    var active = s.active;
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(s.id.isEmpty ? l.addService : s.nameEn),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('svc-en'),
                  controller: en,
                  decoration: InputDecoration(labelText: l.serviceNameEn),
                ),
                TextField(
                  key: const Key('svc-ur'),
                  controller: ur,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(labelText: l.serviceNameUr),
                ),
                TextField(
                  key: const Key('svc-price'),
                  controller: price,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.priceRs),
                ),
                TextField(
                  controller: minutes,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.minutesLabel),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.shownToCustomers),
                  value: active,
                  onChanged: (v) => setState(() => active = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(key: const Key('svc-save'), onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
          ],
        ),
      ),
    );
    if (save != true || !context.mounted) return;
    await runAction(
      context,
      () => ref
          .read(backendProvider)
          .saveService(
            Service(
              id: s.id,
              nameEn: en.text.trim(),
              nameUr: ur.text.trim(),
              price: int.tryParse(price.text) ?? 0,
              minutes: int.tryParse(minutes.text) ?? 30,
              active: active,
            ),
          ),
      success: l.saved,
    );
  }
}

// ---------------------------------------------------------------------------
// Hours, closed days and limits

class HoursLimitsPage extends ConsumerStatefulWidget {
  const HoursLimitsPage({super.key});

  @override
  ConsumerState<HoursLimitsPage> createState() => _HoursLimitsPageState();
}

class _HoursLimitsPageState extends ConsumerState<HoursLimitsPage> {
  static const _limitKeys = [
    'chairs',
    'partnerDiscountLimit',
    'partnerAdvanceLimit',
    'partnerPurchaseLimit',
    'cashDifferenceAlert',
    'stampsForFreeCut',
    'cancelCutoffHours',
    'referralReward',
    'depositAmount',
    'noShowsForDeposit',
  ];
  final _c = {for (final k in _limitKeys) k: TextEditingController()};
  int? _open;
  int? _close;
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _hour(BuildContext context, int h) => h == 24 ? '12 am' : formatTime(context, DateTime(2027, 1, 1, h));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider).value;
    if (s != null && !_loaded) {
      final m = s.toMap();
      for (final k in _limitKeys) {
        _c[k]!.text = '${m[k] ?? ''}';
      }
      _open = s.openHour;
      _close = s.closeHour;
      _loaded = true;
    }
    final labels = {
      'chairs': l.limitChairs,
      'partnerDiscountLimit': l.limitPartnerDiscount,
      'partnerAdvanceLimit': l.limitPartnerAdvance,
      'partnerPurchaseLimit': l.limitPartnerPurchase,
      'cashDifferenceAlert': l.limitCashAlert,
      'stampsForFreeCut': l.limitStamps,
      'cancelCutoffHours': l.limitCancelHours,
      'referralReward': l.limitReferral,
      'depositAmount': l.limitDeposit,
      'noShowsForDeposit': l.limitNoShows,
    };
    final holidays = [...?s?.holidays]..sort();
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionTitle(l.hoursLimits),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: const Key('open-hour'),
                isExpanded: true,
                initialValue: _open,
                decoration: InputDecoration(labelText: l.opensAt),
                items: [for (var h = 0; h < 24; h++) DropdownMenuItem(value: h, child: Text(_hour(context, h)))],
                onChanged: (v) => setState(() => _open = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                key: const Key('close-hour'),
                isExpanded: true,
                initialValue: _close,
                decoration: InputDecoration(labelText: l.closesAt),
                items: [for (var h = 1; h <= 24; h++) DropdownMenuItem(value: h, child: Text(_hour(context, h)))],
                onChanged: (v) => setState(() => _close = v),
              ),
            ),
          ],
        ),
        SectionTitle(l.limitsTitle),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (final k in _limitKeys)
              SizedBox(
                width: wide ? 260 : double.infinity,
                child: TextField(
                  key: Key('limit-$k'),
                  controller: _c[k],
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: labels[k]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('limits-save'),
          onPressed: () => runAction(
            context,
            () => ref.read(backendProvider).saveShopSettings({
              'openHour': ?_open,
              'closeHour': ?_close,
              for (final k in _limitKeys)
                if (int.tryParse(_c[k]!.text) != null) k: int.parse(_c[k]!.text),
            }),
            success: l.saved,
          ),
          child: Text(l.save),
        ),
        SectionTitle(l.holidaysTitle),
        Text(l.holidaysHint, style: TextStyle(color: UstaraColors.ivoryMuted)),
        const SizedBox(height: 8),
        if (holidays.isEmpty) EmptyNote(l.noClosedDays),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in holidays)
              InputChip(
                label: Text(DateFormat.yMMMEd(context.lang).format(DateTime.parse(d))),
                onDeleted: () => runAction(
                  context,
                  () => ref.read(backendProvider).saveHolidays(holidays.where((x) => x != d).toList()),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('holiday-add'),
          icon: const Icon(Icons.event_busy),
          label: Text(l.addClosedDay),
          onPressed: () async {
            final now = ref.read(clockProvider)();
            final day = await showDatePicker(
              context: context,
              firstDate: DateTime(now.year, now.month, now.day),
              lastDate: now.add(const Duration(days: 400)),
            );
            if (day == null || !context.mounted) return;
            String two(int n) => n.toString().padLeft(2, '0');
            final key = '${day.year}-${two(day.month)}-${two(day.day)}';
            await runAction(context, () => ref.read(backendProvider).saveHolidays({...holidays, key}.toList()));
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Offer codes

class OffersPage extends ConsumerWidget {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final offers = ref.watch(offersProvider).value ?? const <Offer>[];
    final now = ref.watch(clockProvider)();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.offersSub, style: TextStyle(color: UstaraColors.ivoryMuted)),
        const SizedBox(height: 12),
        for (final o in offers)
          Card(
            child: ListTile(
              key: Key('offer-${o.code}'),
              leading: Icon(
                o.usableAt(now) ? Icons.local_offer : Icons.local_offer_outlined,
                color: o.usableAt(now) ? UstaraColors.brass : UstaraColors.ivoryMuted,
              ),
              title: Text('${o.code} · ${o.title}'),
              subtitle: Text(
                [
                  o.kind == OfferKind.percent ? '${o.value}${l.percentOff}' : '${formatRs(o.value)} ${l.rupeesOff}',
                  l.offerUses(o.uses),
                  if (o.endsAt != null) '${l.offerEnds} ${DateFormat.yMMMd(context.lang).format(o.endsAt!)}',
                  if (!o.active) l.hiddenLabel,
                ].join(' · '),
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _editOffer(context, ref, o),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('offer-add'),
          icon: const Icon(Icons.add),
          label: Text(l.newOffer),
          onPressed: () => _editOffer(context, ref, null),
        ),
      ],
    );
  }

  Future<void> _editOffer(BuildContext context, WidgetRef ref, Offer? o) async {
    final l = context.l10n;
    final code = TextEditingController(text: o?.code ?? '');
    final title = TextEditingController(text: o?.title ?? '');
    final value = TextEditingController(text: '${o?.value ?? 20}');
    final maxUses = TextEditingController(text: '${o?.maxUses ?? 0}');
    var kind = o?.kind ?? OfferKind.percent;
    var endsAt = o?.endsAt;
    var active = o?.active ?? true;
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(o == null ? l.newOffer : o.code),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (o == null)
                  TextField(
                    key: const Key('offer-code'),
                    controller: code,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(labelText: l.offerCode, hintText: 'EID20'),
                  ),
                TextField(
                  controller: title,
                  decoration: InputDecoration(labelText: l.offerName),
                ),
                const SizedBox(height: 8),
                SegmentedButton<OfferKind>(
                  segments: [
                    ButtonSegment(value: OfferKind.percent, label: Text(l.percentOff)),
                    ButtonSegment(value: OfferKind.amount, label: Text(l.rupeesOff)),
                  ],
                  selected: {kind},
                  onSelectionChanged: (v) => setState(() => kind = v.first),
                ),
                TextField(
                  key: const Key('offer-value'),
                  controller: value,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.offerValue),
                ),
                TextField(
                  controller: maxUses,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.maxUses),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.offerEnds),
                  subtitle: Text(endsAt == null ? l.noEndDate : DateFormat.yMMMEd(context.lang).format(endsAt!)),
                  trailing: endsAt == null
                      ? const Icon(Icons.event)
                      : IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => endsAt = null)),
                  onTap: () async {
                    final now = DateTime.now();
                    final d = await showDatePicker(
                      context: ctx,
                      firstDate: now,
                      lastDate: now.add(const Duration(days: 400)),
                    );
                    if (d != null) setState(() => endsAt = DateTime(d.year, d.month, d.day, 23, 59));
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.activeLabel),
                  value: active,
                  onChanged: (v) => setState(() => active = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(key: const Key('offer-save'), onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
          ],
        ),
      ),
    );
    if (save != true || !context.mounted) return;
    await runAction(
      context,
      () => ref
          .read(backendProvider)
          .saveOffer(
            Offer(
              code: o?.code ?? cleanOfferCode(code.text),
              title: title.text.trim(),
              kind: kind,
              value: int.tryParse(value.text) ?? 0,
              endsAt: endsAt,
              maxUses: int.tryParse(maxUses.text) ?? 0,
              uses: o?.uses ?? 0,
              active: active,
            ),
          ),
      success: l.saved,
    );
  }
}

// ---------------------------------------------------------------------------
// Campaign

class CampaignPage extends ConsumerStatefulWidget {
  const CampaignPage({super.key});

  @override
  ConsumerState<CampaignPage> createState() => _CampaignPageState();
}

class _CampaignPageState extends ConsumerState<CampaignPage> {
  var _audience = Audience.lapsed;
  final _days = TextEditingController(text: '45');
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _sms = false;
  CampaignResult? _result;

  @override
  void dispose() {
    _days.dispose();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = _result;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.campaignSub, style: TextStyle(color: UstaraColors.ivoryMuted)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (a, label) in [
              (Audience.lapsed, l.audienceLapsed),
              (Audience.all, l.audienceAll),
              (Audience.members, l.audienceMembers),
              (Audience.newcomers, l.audienceNew),
            ])
              ChoiceChip(
                key: Key('aud-${a.name}'),
                selected: _audience == a,
                label: Text(label),
                onSelected: (_) => setState(() => _audience = a),
              ),
          ],
        ),
        if (_audience == Audience.lapsed || _audience == Audience.newcomers)
          TextField(
            controller: _days,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l.daysLabel),
          ),
        TextField(
          key: const Key('camp-title'),
          controller: _title,
          maxLength: 60,
          decoration: InputDecoration(labelText: l.messageTitle),
        ),
        TextField(
          key: const Key('camp-body'),
          controller: _body,
          maxLength: 300,
          maxLines: 3,
          decoration: InputDecoration(labelText: l.messageBody),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _sms,
          title: Text(l.alsoSms),
          onChanged: (v) => setState(() => _sms = v ?? false),
        ),
        FilledButton.icon(
          key: const Key('camp-send'),
          icon: const Icon(Icons.send),
          label: Text(l.sendNow),
          onPressed: () async {
            CampaignResult? res;
            final ok = await runAction(
              context,
              () async => res = await ref
                  .read(backendProvider)
                  .sendCampaign(
                    audience: _audience,
                    days: int.tryParse(_days.text) ?? 45,
                    title: _title.text.trim(),
                    body: _body.text.trim(),
                    sms: _sms,
                  ),
            );
            if (ok && mounted) setState(() => _result = res);
          },
        ),
        if (r != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.campaignDone(r.sent, r.matched, r.skipped, r.noChannel)),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Excel export

class ExportPage extends ConsumerStatefulWidget {
  const ExportPage({super.key});

  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  var _kind = ExportKind.sales;
  DateTimeRange? _range;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final now = ref.watch(clockProvider)();
    final range =
        _range ?? DateTimeRange(start: DateTime(now.year, now.month), end: DateTime(now.year, now.month, now.day));
    final fmt = DateFormat.yMMMd(context.lang);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.exportSub, style: TextStyle(color: UstaraColors.ivoryMuted)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (k, label) in [
              (ExportKind.sales, l.exportSales),
              (ExportKind.customers, l.exportCustomers),
              (ExportKind.bookings, l.exportBookings),
              (ExportKind.expenses, l.exportExpenses),
              (ExportKind.attendance, l.exportAttendance),
            ])
              ChoiceChip(
                key: Key('exp-${k.name}'),
                selected: _kind == k,
                label: Text(label),
                onSelected: (_) => setState(() => _kind = k),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.date_range),
          title: Text(l.dateRange),
          subtitle: Text('${fmt.format(range.start)} – ${fmt.format(range.end)}'),
          onTap: () async {
            final r = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2026),
              lastDate: now,
              initialDateRange: range,
            );
            if (r != null) setState(() => _range = r);
          },
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('exp-download'),
          icon: const Icon(Icons.download),
          label: Text(l.downloadFile),
          onPressed: () => runAction(context, () async {
            final file = await ref
                .read(backendProvider)
                .exportCsv(_kind, range.start, range.end.add(const Duration(days: 1)));
            if (!saveTextFile(file.name, file.csv)) {
              await Clipboard.setData(ClipboardData(text: file.csv));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.exportCopied)));
              }
            }
          }),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Audit trail

class AuditPage extends ConsumerWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final entries = ref.watch(auditProvider).value ?? const <AuditEntry>[];
    final fmt = DateFormat.yMMMd(context.lang);
    if (entries.isEmpty) return ListView(padding: const EdgeInsets.all(16), children: [EmptyNote(l.auditEmpty)]);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final e = entries[i];
        return Card(
          child: ExpansionTile(
            leading: Icon(Icons.history, color: UstaraColors.brass),
            title: Text('${e.what}: ${e.fields.join(', ')}'),
            subtitle: Text('${e.byName} · ${fmt.format(e.at)} ${formatTime(context, e.at)}'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (e.before.isNotEmpty) SelectableText('− ${e.before}', textDirection: TextDirection.ltr),
              if (e.after.isNotEmpty) SelectableText('+ ${e.after}', textDirection: TextDirection.ltr),
            ],
          ),
        );
      },
    );
  }
}
