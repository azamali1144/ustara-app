import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../data/backend.dart';
import '../../data/providers.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/scheduling.dart';
import '../../domain/voice_action.dart';
import '../../theme/ustara_theme.dart';
import 'widgets.dart';

/// The big brass microphone shown on every staff screen.
class VoiceFab extends StatelessWidget {
  const VoiceFab({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    height: 72,
    child: FloatingActionButton(
      heroTag: 'voice',
      backgroundColor: UstaraColors.brass,
      foregroundColor: UstaraColors.charcoal,
      shape: const CircleBorder(),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: UstaraColors.charcoalRaised,
        builder: (_) => const VoiceSheet(),
      ),
      child: const Icon(Icons.mic, size: 36),
    ),
  );
}

class VoiceSheet extends ConsumerStatefulWidget {
  const VoiceSheet({super.key});

  @override
  ConsumerState<VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends ConsumerState<VoiceSheet> {
  final _recorder = AudioRecorder();
  final _text = TextEditingController();
  bool _recording = false;
  bool _busy = false;
  VoiceAction? _action;
  String? _answer;

  static const _examples = [
    'Next customer kaun hai?',
    'Bilal bhai ka fade aur beard ho gaya, 1400 cash diye',
    'Aaj meri kamai kitni hui?',
    'Blades khatam hone wali hain',
    'Kal 3 baje chutti chahiye',
  ];

  @override
  void dispose() {
    _recorder.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_recording) {
      final path = await _recorder.stop();
      setState(() => _recording = false);
      if (path != null) await _interpret(audioPath: path);
      return;
    }
    if (!await _recorder.hasPermission()) return;
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}${Platform.pathSeparator}voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, sampleRate: 16000, numChannels: 1),
      path: path,
    );
    setState(() {
      _recording = true;
      _action = null;
      _answer = null;
    });
  }

  Future<void> _interpret({String? audioPath, String? text}) async {
    setState(() => _busy = true);
    try {
      final action = await ref
          .read(backendProvider)
          .interpretVoice(audioPath: audioPath, text: text, language: context.lang);
      if (!mounted) return;
      final executor = VoiceExecutor(ref);
      setState(() {
        _action = action;
        _answer = action.isQuery ? executor.answer(action, context) : null;
      });
    } on BackendException catch (e) {
      if (mounted) setState(() => _answer = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backend = ref.watch(backendProvider);
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!backend.isDemo) ...[
            Center(
              child: GestureDetector(
                onTap: _busy ? null : _toggleRecording,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: _recording ? 120 : 104,
                  height: _recording ? 120 : 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _recording ? UstaraColors.danger : UstaraColors.brass,
                  ),
                  child: Icon(_recording ? Icons.stop : Icons.mic, size: 52, color: UstaraColors.charcoal),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(_recording ? l.listening : l.holdToSpeak, textAlign: TextAlign.center),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _text,
            decoration: InputDecoration(
              hintText: l.orType,
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => _interpret(text: _text.text),
              ),
            ),
            onSubmitted: (t) => _interpret(text: t),
          ),
          if (backend.isDemo) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in _examples)
                  ActionChip(
                    label: Text(e, style: const TextStyle(fontSize: 12)),
                    onPressed: () {
                      _text.text = e;
                      _interpret(text: e);
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (_busy) const Center(child: CircularProgressIndicator()),
          if (_answer != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_answer!, style: const TextStyle(fontSize: 18)),
              ),
            ),
          if (_action != null && !_action!.isQuery)
            _ConfirmCard(action: _action!, onDone: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

/// Large, plain confirm card: nothing is saved until the green tick.
class _ConfirmCard extends ConsumerWidget {
  const _ConfirmCard({required this.action, required this.onDone});
  final VoiceAction action;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final executor = VoiceExecutor(ref);
    final lines = executor.describe(action, context);
    if (action.intent == VoiceIntent.unknown || lines == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l.notUnderstood, style: const TextStyle(fontSize: 18)),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.confirmTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            const SizedBox(height: 10),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(line, style: const TextStyle(fontSize: 20)),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: UstaraColors.danger,
                      side: const BorderSide(color: UstaraColors.danger),
                    ),
                    onPressed: onDone,
                    child: const Icon(Icons.close, size: 32),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('voice-confirm'),
                    style: FilledButton.styleFrom(backgroundColor: UstaraColors.ok),
                    onPressed: () async {
                      final ok = await runAction(context, () => executor.execute(action), success: l.saved);
                      if (ok) onDone();
                    },
                    child: const Icon(Icons.check, size: 32),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Turns an understood [VoiceAction] into backend calls, using today's data
/// to find the booking the speaker means.
class VoiceExecutor {
  VoiceExecutor(this.ref);
  final WidgetRef ref;

  AppUser get _me => ref.read(sessionProvider).value!;
  List<Booking> get _today => ref.read(todayBookingsProvider).value ?? const [];
  Map<String, Service> get _services => ref.read(serviceMapProvider);

  Iterable<Booking> get _mine => _me.role == Role.barber ? _today.where((b) => b.barberId == _me.barberId) : _today;

  Booking? _find(String? name, Set<BookingStatus> statuses) {
    final pool = [
      ..._mine.where((b) => statuses.contains(b.status)),
      ..._today.where((b) => b.barberId == null && statuses.contains(b.status)),
    ];
    if (name != null) {
      final n = name.toLowerCase();
      final match = pool.where((b) => b.customerName.toLowerCase().contains(n)).firstOrNull;
      if (match != null) return match;
    }
    return pool.length == 1 || name == null ? pool.firstOrNull : null;
  }

  String _serviceNames(List<String> ids, String lang) => ids.map((id) => _services[id]?.name(lang) ?? id).join(' + ');

  Booking? _next() {
    final booked = _mine.where((b) => b.status == BookingStatus.booked).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final queued = queueOrder(_today.where((b) => b.barberId == null || b.barberId == _me.barberId));
    return queued.firstOrNull ?? booked.firstOrNull;
  }

  String answer(VoiceAction a, BuildContext context) {
    final lang = context.lang;
    switch (a.intent) {
      case VoiceIntent.nextClient:
        final n = _next();
        if (n == null) return context.l10n.noClients;
        final notes = n.notes.isEmpty ? '' : '\n${n.notes}';
        return '${n.customerName}: ${_serviceNames(n.serviceIds, lang)}, ${formatTime(context, n.start)}$notes';
      case VoiceIntent.myEarnings:
        final bills = (ref.read(todayBillsProvider).value ?? const <Bill>[]).where(
          (b) => !b.voided && (_me.role != Role.barber || b.barberId == _me.barberId),
        );
        final sales = bills.fold<int>(0, (s, b) => s + b.total);
        final tips = bills.fold<int>(0, (s, b) => s + b.tip);
        return '${context.l10n.todayEarnings}: ${bills.length} ${context.l10n.cuts}, ${formatRs(sales)}. ${context.l10n.tips}: ${formatRs(tips)}';
      default:
        return '';
    }
  }

  /// Lines for the confirm card, or null if the action cannot be matched.
  List<String>? describe(VoiceAction a, BuildContext context) {
    final lang = context.lang;
    switch (a.intent) {
      case VoiceIntent.startService:
        final b = _find(a.customerName, {BookingStatus.booked, BookingStatus.queued});
        if (b == null) return null;
        return ['✂ ${b.customerName}', _serviceNames(b.serviceIds, lang), '▶ ${context.l10n.inChair}'];
      case VoiceIntent.completeService:
        final b = _find(a.customerName, {BookingStatus.inChair, BookingStatus.booked, BookingStatus.queued});
        if (b == null) return null;
        final ids = a.serviceIds.isEmpty ? b.serviceIds : a.serviceIds;
        final total = totalPrice(ids, _services);
        return [
          '✓ ${b.customerName}',
          _serviceNames(ids, lang),
          '${formatRs(total)} · ${(a.method ?? PaymentMethod.cash).name}',
          if (a.amount != null && a.amount != total) '⚠ ${formatRs(a.amount!)} ≠ ${formatRs(total)}',
        ];
      case VoiceIntent.reportLowStock:
        return ['📦 ${a.item ?? a.transcript}'];
      case VoiceIntent.requestLeave:
        return ['🗓 ${a.when ?? a.transcript}'];
      case VoiceIntent.recordExpense:
        if (a.amount == null) return null;
        return ['💸 ${formatRs(a.amount!)}', a.item ?? a.transcript];
      case VoiceIntent.moveBooking:
        final b = _find(a.customerName, {BookingStatus.booked, BookingStatus.queued});
        final to = ref.read(barbersProvider).value?.where((x) => x.name == a.toBarberName).firstOrNull;
        if (b == null || to == null) return null;
        return ['${b.customerName} → ${to.name}'];
      default:
        return null;
    }
  }

  Future<void> execute(VoiceAction a) async {
    final backend = ref.read(backendProvider);
    switch (a.intent) {
      case VoiceIntent.startService:
        final b = _find(a.customerName, {BookingStatus.booked, BookingStatus.queued})!;
        await backend.setBookingStatus(b.id, BookingStatus.inChair);
      case VoiceIntent.completeService:
        final b = _find(a.customerName, {BookingStatus.inChair, BookingStatus.booked, BookingStatus.queued})!;
        await backend.completeService(
          bookingId: b.id,
          serviceIds: a.serviceIds.isEmpty ? b.serviceIds : a.serviceIds,
          method: a.method ?? PaymentMethod.cash,
        );
      case VoiceIntent.reportLowStock:
        await backend.reportLowStock(a.item ?? a.transcript);
      case VoiceIntent.requestLeave:
        await backend.requestLeave(a.when ?? a.transcript);
      case VoiceIntent.recordExpense:
        await backend.recordExpense(a.amount!, a.item ?? a.transcript);
      case VoiceIntent.moveBooking:
        final b = _find(a.customerName, {BookingStatus.booked, BookingStatus.queued})!;
        final to = ref.read(barbersProvider).value!.firstWhere((x) => x.name == a.toBarberName);
        await backend.moveBooking(b.id, to.id);
      case VoiceIntent.nextClient:
      case VoiceIntent.myEarnings:
      case VoiceIntent.unknown:
        break;
    }
  }
}
