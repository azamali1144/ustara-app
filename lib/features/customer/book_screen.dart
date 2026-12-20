import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/scheduling.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

/// Service, then barber or "any barber, fastest", then a live slot.
class BookScreen extends ConsumerStatefulWidget {
  const BookScreen({super.key});

  @override
  ConsumerState<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends ConsumerState<BookScreen> {
  final Set<String> _services = {};
  String? _barberId;
  int _dayOffset = 0;
  DateTime? _slot;
  final _family = TextEditingController();
  final _offer = TextEditingController();

  /// What the checked offer code gives, e.g. "Eid offer: 20% off".
  String? _offerText;

  @override
  void dispose() {
    _family.dispose();
    _offer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final services = ref.watch(servicesProvider).value ?? const <Service>[];
    final barbers = ref.watch(barbersProvider).value ?? const <Barber>[];
    final settings = ref.watch(settingsProvider).value ?? const ShopSettings();
    final now = ref.watch(clockProvider)();
    final day = DateTime(now.year, now.month, now.day).add(Duration(days: _dayOffset));
    final dayBookings = ref.watch(bookingsForDayProvider(day)).value ?? const <Booking>[];
    final serviceMap = {for (final s in services) s.id: s};
    final minutes = totalMinutes(_services, serviceMap);
    final closed = settings.closedOn(day);
    final slots = _services.isEmpty || closed
        ? const <DateTime>[]
        : freeSlots(
            day: day,
            minutes: minutes,
            barbers: barbers,
            bookings: dayBookings,
            settings: settings,
            now: now,
            barberId: _barberId,
          );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionTitle(l.chooseServices),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in services)
              FilterChip(
                key: Key('svc-${s.id}'),
                selected: _services.contains(s.id),
                label: Text('${s.name(context.lang)} · ${formatRs(s.price)}'),
                onSelected: (v) => setState(() {
                  v ? _services.add(s.id) : _services.remove(s.id);
                  _slot = null;
                }),
              ),
          ],
        ),
        SectionTitle(l.chooseBarber),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              selected: _barberId == null,
              label: Text(l.anyBarber),
              onSelected: (_) => setState(() {
                _barberId = null;
                _slot = null;
              }),
            ),
            for (final b in barbers)
              ChoiceChip(
                selected: _barberId == b.id,
                avatar: Avatar(b.name, radius: 10, photoUrl: b.photoUrl),
                label: Text('${b.name} ★${b.rating.toStringAsFixed(1)}'),
                onSelected: (_) => setState(() {
                  _barberId = b.id;
                  _slot = null;
                }),
              ),
          ],
        ),
        SectionTitle(l.chooseTime),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < 7; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    selected: _dayOffset == i,
                    label: Text(
                      i == 0
                          ? l.today
                          : i == 1
                          ? l.tomorrow
                          : DateFormat.MMMEd(context.lang).format(day.add(Duration(days: i - _dayOffset))),
                    ),
                    onSelected: (_) => setState(() {
                      _dayOffset = i;
                      _slot = null;
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (closed) EmptyNote(l.shopClosedDay) else if (_services.isNotEmpty && slots.isEmpty) EmptyNote(l.noSlots),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in slots)
              ChoiceChip(
                selected: _slot == t,
                label: Text(formatTime(context, t)),
                onSelected: (_) => setState(() => _slot = t),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _family,
          decoration: InputDecoration(labelText: l.forFamily),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                key: const Key('offer-field'),
                controller: _offer,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l.offerCodeField),
                onChanged: (_) => setState(() => _offerText = null),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              key: const Key('offer-apply'),
              onPressed: _offer.text.trim().isEmpty
                  ? null
                  : () async {
                      String? text;
                      final ok = await runAction(
                        context,
                        () async => text = await ref.read(backendProvider).checkOffer(_offer.text.trim()),
                      );
                      if (ok && mounted) setState(() => _offerText = text);
                    },
              child: Text(l.applyCode),
            ),
          ],
        ),
        if (_offerText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('✓ $_offerText', style: TextStyle(color: UstaraColors.brass)),
          ),
        const SizedBox(height: 16),
        if (_services.isNotEmpty)
          Text(
            '${l.total}: ${formatRs(totalPrice(_services, serviceMap))} · ${l.minutes(minutes)}',
            style: TextStyle(color: UstaraColors.ivoryMuted),
          ),
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('confirm-booking'),
          onPressed: _slot == null
              ? null
              : () async {
                  final slot = _slot!;
                  final ok = await runAction(
                    context,
                    () => ref
                        .read(backendProvider)
                        .createBooking(
                          serviceIds: _services.toList(),
                          start: slot,
                          barberId: _barberId,
                          forFamilyMember: _family.text.trim().isEmpty ? null : _family.text.trim(),
                          offerCode: _offerText == null ? null : _offer.text.trim(),
                        ),
                    success: l.bookingConfirmed(formatTime(context, slot)),
                  );
                  if (ok) {
                    setState(() {
                      _slot = null;
                      _services.clear();
                      _family.clear();
                      _offer.clear();
                      _offerText = null;
                    });
                  }
                },
          child: Text(l.confirmBooking),
        ),
      ],
    );
  }
}
