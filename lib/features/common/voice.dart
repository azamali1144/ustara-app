import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../data/backend.dart';
import '../../data/providers.dart';
import '../../domain/app_config.dart';
import '../../domain/billing.dart';
import '../../domain/models.dart';
import '../../domain/scheduling.dart';
import '../../domain/voice_action.dart';
import '../../theme/ustara_theme.dart';
import 'voice_io.dart';
import 'widgets.dart';

/// Things people can say, per role, in the script they read.
const Map<Role, Map<String, List<String>>> voiceExamples = {
  Role.barber: {
    'en': [
      'Next customer kaun hai?',
      'Bilal ka fade aur beard ho gaya, 1400 cash',
      'Main aa gaya',
      'Break pe ja raha hoon',
      'Aaj meri kamai kitni hui?',
      'Blades khatam hone wale hain',
      'Kal chutti chahiye',
      'Ghar ja raha hoon',
    ],
    'ur': [
      'اگلا گاہک کون ہے؟',
      'بلال کا فیڈ اور داڑھی ہو گئی، چودہ سو کیش',
      'میں آ گیا',
      'وقفہ',
      'آج میری کمائی کتنی ہوئی؟',
      'بلیڈ ختم ہونے والے ہیں',
      'کل چھٹی چاہیے',
      'گھر جا رہا ہوں',
    ],
  },
  Role.partner: {
    'en': [
      'Naya customer Hamza, haircut',
      'Usman ka beard ho gaya, 400 jazzcash',
      'Zain ko Ali ke paas shift karo',
      'Line mein kitne log hain?',
      'Aaj ki sale kitni hai?',
      'Chai ka kharcha 300',
      'Counter kholo',
      'Main aa gaya',
    ],
    'ur': [
      'نیا گاہک حمزہ، کٹنگ',
      'عثمان کی داڑھی ہو گئی، چار سو جاز کیش',
      'زین کو علی کے پاس شفٹ کرو',
      'لائن میں کتنے لوگ ہیں؟',
      'آج کی سیل کتنی ہے؟',
      'چائے کا خرچہ تین سو',
      'کاؤنٹر کھولو',
      'میں آ گیا',
    ],
  },
  Role.admin: {
    'en': [
      'Aaj ki sale kitni hai?',
      'Shop mein kaun aaya?',
      'Pending approvals?',
      'Sab se zyada repeat customers kis ke hain?',
      'Report kholo',
      'Team kholo',
      'Line mein kitne log hain?',
      'Urdu mein karo',
    ],
    'ur': [
      'آج کی سیل کتنی ہے؟',
      'دکان میں کون آیا؟',
      'کتنی منظوری باقی ہیں؟',
      'سب سے زیادہ گاہک کس کے ہیں؟',
      'رپورٹ کھولو',
      'ٹیم کھولو',
      'لائن میں کتنے لوگ ہیں؟',
      'انگلش میں کرو',
    ],
  },
  Role.customer: {
    'en': [
      'Line mein kitne log hain?',
      'Mujhe line mein laga do, haircut',
      'Meri baari kab aayegi?',
      'Mere kitne stamps hain?',
      'Booking karni hai',
      'Meri booking cancel karo',
    ],
    'ur': [
      'لائن میں کتنے لوگ ہیں؟',
      'مجھے لائن میں لگا دو، کٹنگ',
      'میری باری کب آئے گی؟',
      'میرے کتنے سٹیمپ ہیں؟',
      'بکنگ کرنی ہے',
      'میری بکنگ کینسل کرو',
    ],
  },
};

/// The owner's own phrases from Backoffice first, then the built-in ones
/// (unless the owner chose to show only theirs).
List<String> examplesFor(Role role, String lang, [AppConfig? config]) {
  final builtIn = voiceExamples[role]?[lang] ?? voiceExamples[role]!['en']!;
  if (config == null) return builtIn;
  final own = config.phrases(role, lang);
  if (config.hideDefaultPhrases.contains(role.name) && own.isNotEmpty) return own;
  return [...own, ...builtIn.where((e) => !own.contains(e))];
}

/// The big brass microphone shown on every screen of every role.
class VoiceFab extends StatelessWidget {
  const VoiceFab({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    height: 72,
    child: FloatingActionButton(
      key: const Key('voice-fab'),
      heroTag: 'voice',
      tooltip: context.l10n.vTalk,
      backgroundColor: UstaraColors.brass,
      foregroundColor: UstaraColors.charcoal,
      shape: const CircleBorder(),
      onPressed: () => showVoiceSheet(context),
      child: const Icon(Icons.mic, size: 36),
    ),
  );
}

Future<void> showVoiceSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: UstaraColors.charcoalRaised,
  builder: (_) => const VoiceSheet(),
);

/// Opens listening at once: tap the mic, speak, and the agent works out what
/// you mean from your words, your role and the screen you are on. Reads the
/// answer aloud, and for anything that saves, asks "yes or no" by voice too.
class VoiceSheet extends ConsumerStatefulWidget {
  const VoiceSheet({super.key, this.autoListen = true});
  final bool autoListen;

  @override
  ConsumerState<VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends ConsumerState<VoiceSheet> {
  AudioRecorder? _rec;
  AudioRecorder get _recorder => _rec ??= AudioRecorder();
  final _text = TextEditingController();
  late final VoiceIO _io = ref.read(voiceIoProvider);
  bool? _sttAvailable;
  bool _listening = false;
  bool _recording = false;
  bool _busy = false;
  bool _awaitingYesNo = false;
  String _heard = '';
  VoiceAction? _action;
  String? _answer;

  @override
  void initState() {
    super.initState();
    _io.init().then((ok) {
      if (!mounted) return;
      setState(() => _sttAvailable = ok);
      if (ok && widget.autoListen) _listen();
    });
  }

  @override
  void dispose() {
    _io.stop();
    _io.quiet();
    _rec?.dispose();
    _text.dispose();
    super.dispose();
  }

  String get _lang => context.lang;

  Future<void> _listen() async {
    if (_listening) {
      await _io.stop();
      setState(() => _listening = false);
      return;
    }
    await _io.quiet();
    setState(() {
      _listening = true;
      _heard = '';
      if (!_awaitingYesNo) {
        _action = null;
        _answer = null;
      }
    });
    await _io.listen(
      language: _lang,
      onWords: (words, done) {
        if (!mounted) return;
        setState(() => _heard = words);
        if (done) {
          setState(() => _listening = false);
          _onHeard(words);
        }
      },
    );
  }

  void _onHeard(String words) {
    if (words.trim().isEmpty) return;
    if (_awaitingYesNo && _action != null) {
      final yes = parseYesNo(words);
      if (yes == true) {
        _confirm();
        return;
      }
      if (yes == false) {
        Navigator.of(context).maybePop();
        return;
      }
    }
    _text.text = words;
    _interpret(text: words);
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

  /// Simple phrases are understood on the phone (fast, free, offline); only
  /// what the phone cannot place goes to the AI.
  Future<VoiceAction> _understand({String? audioPath, String? text}) async {
    final backend = ref.read(backendProvider);
    final me = ref.read(sessionProvider).value!;
    final screen = ref.read(currentScreenProvider);
    if (text != null) {
      final local = parseVoiceText(
        text,
        services: ref.read(servicesProvider).value ?? const [],
        barbers: ref.read(barbersProvider).value ?? const [],
        context: VoiceContext(role: me.role, screen: screen),
      );
      final allowed = roleMayUse(me.role, local.intent) ? local : local.copyWith(intent: VoiceIntent.unknown);
      if (allowed.intent != VoiceIntent.unknown || backend.isDemo) return allowed;
    }
    final a = await backend.interpretVoice(audioPath: audioPath, text: text, language: _lang, screen: screen);
    return roleMayUse(me.role, a.intent) ? a : a.copyWith(intent: VoiceIntent.unknown);
  }

  Future<void> _interpret({String? audioPath, String? text}) async {
    if (text != null && text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _awaitingYesNo = false;
      _action = null;
      _answer = null;
    });
    final l = context.l10n;
    try {
      final action = await _understand(audioPath: audioPath, text: text);
      if (!mounted) return;
      final executor = VoiceExecutor(ref);
      if (action.isQuery) {
        final answer = await executor.answer(action, context);
        if (!mounted) return;
        setState(() {
          _action = action;
          _answer = answer;
        });
        await _io.speak(answer, language: _lang);
        if (action.intent == VoiceIntent.navigate && mounted) {
          await Future<void>.delayed(const Duration(milliseconds: 900));
          if (mounted) Navigator.of(context).maybePop();
        }
        return;
      }
      final lines = executor.describe(action, context);
      setState(() {
        _action = action;
        _answer = lines == null ? executor.missing(action, context) : null;
      });
      if (lines == null) {
        await _io.speak(_answer!, language: _lang);
        return;
      }
      // Read the card aloud, then listen for "yes" or "no".
      await _io.speak('${lines.join('. ')}. ${l.vSayYesNo}', language: _lang);
      if (!mounted) return;
      setState(() => _awaitingYesNo = true);
      if (_sttAvailable == true) {
        await Future<void>.delayed(Duration(milliseconds: 700 + 60 * lines.join().length));
        if (mounted && _awaitingYesNo && !_listening) _listen();
      }
    } on BackendException catch (e) {
      if (mounted) setState(() => _answer = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    final action = _action;
    if (action == null) return;
    final l = context.l10n;
    final executor = VoiceExecutor(ref);
    final ok = await runAction(context, () => executor.execute(action), success: l.saved);
    if (!mounted) return;
    if (ok) {
      final after = executor.afterSave(action, context);
      if (after != null) await _io.speak(after, language: _lang);
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final backend = ref.watch(backendProvider);
    final me = ref.watch(sessionProvider).value;
    final l = context.l10n;
    final urdu = _lang == 'ur';
    final canSpeak = _sttAvailable == true;
    final canRecord = !canSpeak && !backend.isDemo && !kIsWeb;
    final examples = me == null ? const <String>[] : examplesFor(me.role, _lang, ref.watch(appConfigProvider));
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (canSpeak || canRecord) ...[
              Center(
                child: GestureDetector(
                  onTap: _busy ? null : (canSpeak ? _listen : _toggleRecording),
                  child: AnimatedContainer(
                    key: const Key('voice-mic'),
                    duration: const Duration(milliseconds: 250),
                    width: (_listening || _recording) ? 120 : 104,
                    height: (_listening || _recording) ? 120 : 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (_listening || _recording) ? UstaraColors.danger : UstaraColors.brass,
                    ),
                    child: Icon(
                      (_listening || _recording) ? Icons.stop : Icons.mic,
                      size: 52,
                      color: UstaraColors.charcoal,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                (_listening || _recording) ? l.listening : l.holdToSpeak,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              if (_heard.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '“$_heard”',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: urdu ? 22 : 20, color: UstaraColors.brass),
                ),
              ],
              const SizedBox(height: 16),
            ] else if (_sttAvailable == false) ...[
              Text(l.vNoSpeech, style: TextStyle(color: UstaraColors.ivoryMuted)),
              const SizedBox(height: 10),
            ],
            TextField(
              key: const Key('voice-text'),
              controller: _text,
              textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
              style: TextStyle(fontSize: urdu ? 20 : 17),
              decoration: InputDecoration(
                hintText: l.orType,
                suffixIcon: IconButton(
                  key: const Key('voice-send'),
                  icon: const Icon(Icons.send),
                  onPressed: () => _interpret(text: _text.text),
                ),
              ),
              onSubmitted: (t) => _interpret(text: t),
            ),
            const SizedBox(height: 10),
            Text(l.vYouCanSay, style: TextStyle(color: UstaraColors.ivoryMuted)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in examples)
                  ActionChip(
                    label: Text(e, style: TextStyle(fontSize: urdu ? 15 : 13)),
                    onPressed: () {
                      _text.text = e;
                      _interpret(text: e);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (_answer != null)
              Card(
                key: const Key('voice-answer'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _answer!,
                    style: TextStyle(fontSize: urdu ? 20 : 18, height: urdu ? 1.8 : 1.3),
                  ),
                ),
              ),
            if (_action != null && !_action!.isQuery && _answer == null)
              _ConfirmCard(
                action: _action!,
                listeningForYes: _awaitingYesNo && _listening,
                onYes: _confirm,
                onNo: () => Navigator.of(context).maybePop(),
              ),
          ],
        ),
      ),
    );
  }
}

/// Large, plain confirm card: nothing is saved until the green tick or a
/// spoken "yes".
class _ConfirmCard extends ConsumerWidget {
  const _ConfirmCard({required this.action, required this.onYes, required this.onNo, this.listeningForYes = false});
  final VoiceAction action;
  final VoidCallback onYes;
  final VoidCallback onNo;
  final bool listeningForYes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lines = VoiceExecutor(ref).describe(action, context) ?? const [];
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
            const SizedBox(height: 6),
            Text(l.vSayYesNo, style: TextStyle(color: listeningForYes ? UstaraColors.brass : UstaraColors.ivoryMuted)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('voice-cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: UstaraColors.danger,
                      side: const BorderSide(color: UstaraColors.danger),
                    ),
                    onPressed: onNo,
                    child: const Icon(Icons.close, size: 32),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('voice-confirm'),
                    style: FilledButton.styleFrom(backgroundColor: UstaraColors.ok),
                    onPressed: onYes,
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

String screenLabel(BuildContext context, String screen) {
  final l = context.l10n;
  return switch (screen) {
    'home' => l.navHome,
    'book' => l.navBook,
    'queue' => l.navQueue,
    'rewards' => l.navRewards,
    'profile' => l.navProfile,
    'today' => l.navToday,
    'earnings' => l.navEarnings,
    'floor' => l.navFloor,
    'counter' => l.navCounter,
    'cash' => l.navCash,
    'stock' => l.navStock,
    'team' => l.navTeam,
    'inbox' => l.navInbox,
    'insights' => l.navInsights,
    _ => l.navMe,
  };
}

/// Turns an understood [VoiceAction] into answers and backend calls, using
/// today's data to find the booking the speaker means.
class VoiceExecutor {
  VoiceExecutor(this.ref);
  final WidgetRef ref;

  AppUser get _me => ref.read(sessionProvider).value!;
  List<Booking> get _today => ref.read(todayBookingsProvider).value ?? const [];
  Map<String, Service> get _services => ref.read(serviceMapProvider);
  List<Barber> get _barbers => ref.read(barbersProvider).value ?? const [];
  DateTime get _now => ref.read(clockProvider)();

  Iterable<Booking> get _mine => _me.role == Role.barber ? _today.where((b) => b.barberId == _me.barberId) : _today;

  /// The booking the speaker means: by the name they said (English or Urdu
  /// script), else the only one that fits.
  Booking? _find(VoiceAction a, Set<BookingStatus> statuses) {
    final pool = [
      ..._mine.where((b) => statuses.contains(b.status)),
      ..._today.where((b) => b.barberId == null && statuses.contains(b.status) && !_mine.contains(b)),
    ];
    final named = a.customerName?.toLowerCase();
    if (named != null) return pool.where((b) => b.customerName.toLowerCase().contains(named)).firstOrNull;
    final mentioned = pool.where((b) => nameMentioned(b.customerName, a.transcript)).firstOrNull;
    if (mentioned != null) return mentioned;
    // No name: the client in my chair, else the only candidate.
    final inChair = pool.where((b) => b.status == BookingStatus.inChair).toList();
    if (inChair.length == 1) return inChair.first;
    return pool.length == 1 ? pool.first : null;
  }

  Barber? _toBarber(VoiceAction a) {
    final n = a.toBarberName?.toLowerCase();
    return _barbers.where((b) => b.name.toLowerCase() == n).firstOrNull ??
        _barbers.where((b) => n == null && nameMentioned(b.name, a.transcript)).lastOrNull;
  }

  String _serviceNames(List<String> ids, String lang) => ids.map((id) => _services[id]?.name(lang) ?? id).join(' + ');

  Booking? _next() {
    final booked = _mine.where((b) => b.status == BookingStatus.booked).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final queued = queueOrder(_today.where((b) => b.barberId == null || b.barberId == _me.barberId));
    return queued.firstOrNull ?? booked.firstOrNull;
  }

  int _waitFor(int position) {
    final queue = queueOrder(_today);
    return estimateWaitMinutes(
      position: position,
      queue: queue,
      inChair: _today.where((b) => b.status == BookingStatus.inChair).toList(),
      activeChairs: _barbers.where((b) => b.active && !b.onBreak).length,
      now: _now,
    );
  }

  Booking? get _myUpcoming {
    final mine =
        _today
            .where(
              (b) => b.customerId == _me.id && (b.status == BookingStatus.booked || b.status == BookingStatus.queued),
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    if (mine.isNotEmpty) return mine.first;
    final later =
        (ref.read(myBookingsProvider).value ?? const <Booking>[])
            .where((b) => b.status == BookingStatus.booked && b.start.isAfter(_now))
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    return later.firstOrNull;
  }

  List<String> _defaultServices(List<String> ids) => ids.isNotEmpty
      ? ids
      : _services.containsKey('haircut')
      ? const ['haircut']
      : [_services.keys.first];

  /// Answers read-only questions (and does the harmless ones: open a screen,
  /// change language).
  Future<String> answer(VoiceAction a, BuildContext context) async {
    final lang = context.lang;
    final l = context.l10n;
    final backend = ref.read(backendProvider);
    switch (a.intent) {
      case VoiceIntent.nextClient:
        final n = _next();
        if (n == null) return l.noClients;
        final notes = n.notes.isEmpty ? '' : '\n${n.notes}';
        return '${n.customerName}: ${_serviceNames(n.serviceIds, lang)}, ${formatTime(context, n.start)}$notes';
      case VoiceIntent.myEarnings:
        final bills = (ref.read(todayBillsProvider).value ?? const <Bill>[]).where(
          (b) => !b.voided && (_me.role != Role.barber || b.barberId == _me.barberId),
        );
        final sales = bills.fold<int>(0, (s, b) => s + b.total);
        final tips = bills.fold<int>(0, (s, b) => s + b.tip);
        return '${l.todayEarnings}: ${bills.length} ${l.cuts}, ${formatRs(sales)}. ${l.tips}: ${formatRs(tips)}';
      case VoiceIntent.todaySales:
        final bills = (ref.read(todayBillsProvider).value ?? const <Bill>[]).where((b) => !b.voided);
        return l.vSales(bills.length, formatRs(bills.fold<int>(0, (s, b) => s + b.total)));
      case VoiceIntent.teamStatus:
        final active = _barbers.where((b) => b.active).toList();
        final busyIds = _today.where((b) => b.status == BookingStatus.inChair).map((b) => b.barberId).toSet();
        final away = active.where((b) => b.onBreak).length;
        final busy = active.where((b) => busyIds.contains(b.id)).length;
        final free = (active.length - busy - away).clamp(0, active.length);
        final lines = [
          for (final b in active)
            '• ${b.name}: ${b.onBreak
                ? l.onBreak
                : busyIds.contains(b.id)
                ? l.inChair
                : l.statusWaiting}',
        ];
        return '${l.vTeam(active.length, busy, free, away)}\n${lines.join('\n')}';
      case VoiceIntent.pendingApprovals:
        final n = (ref.read(approvalsProvider).value ?? const <ApprovalRequest>[])
            .where((x) => x.status == ApprovalStatus.pending)
            .length;
        if (n > 0) ref.read(navRequestProvider.notifier).go('inbox');
        return l.vPending(n);
      case VoiceIntent.askShop:
        return backend.askShop(a.transcript, language: lang);
      case VoiceIntent.queueStatus:
        final queue = queueOrder(_today);
        if (queue.isEmpty) return l.vQueueEmpty;
        return l.vQueue(queue.length, _waitFor(queue.length));
      case VoiceIntent.myWaitTime:
        final queue = queueOrder(_today);
        final i = queue.indexWhere((b) => b.customerId == _me.id);
        if (i < 0) return l.vNotInQueue;
        return l.vMyWait(i + 1, _waitFor(i));
      case VoiceIntent.myStamps:
        final card = await backend.watchLoyalty(_me.id).first;
        return l.vStamps(card.stamps, card.freeCuts);
      case VoiceIntent.navigate:
        final target = resolveScreen(a.target, _me.role) ?? roleScreens[_me.role]!.first;
        ref.read(navRequestProvider.notifier).go(target);
        return l.vOpening(screenLabel(context, target));
      case VoiceIntent.switchLanguage:
        final to = a.language ?? (lang == 'ur' ? 'en' : 'ur');
        ref.read(localeProvider.notifier).set(to);
        await backend.updateProfile(language: to);
        return l.vLanguageDone;
      case VoiceIntent.help:
        return '${l.vYouCanSay}\n${examplesFor(_me.role, lang, ref.read(appConfigProvider)).map((e) => '• $e').join('\n')}';
      default:
        return '${l.notUnderstood}\n${l.vYouCanSay}\n${examplesFor(_me.role, lang, ref.read(appConfigProvider)).take(3).map((e) => '• $e').join('\n')}';
    }
  }

  /// Lines for the confirm card, or null if something is missing.
  List<String>? describe(VoiceAction a, BuildContext context) {
    final lang = context.lang;
    final l = context.l10n;
    switch (a.intent) {
      case VoiceIntent.startService:
        final b = _find(a, {BookingStatus.booked, BookingStatus.queued});
        if (b == null) return null;
        return ['✂ ${b.customerName}', _serviceNames(b.serviceIds, lang), '▶ ${l.inChair}'];
      case VoiceIntent.completeService:
        final b = _find(a, {BookingStatus.inChair, BookingStatus.booked, BookingStatus.queued});
        if (b == null) return null;
        final ids = a.serviceIds.isEmpty ? b.serviceIds : a.serviceIds;
        final total = totalPrice(ids, _services);
        return [
          '✓ ${b.customerName}',
          _serviceNames(ids, lang),
          '${formatRs(total)} · ${paymentLabel(context, a.method ?? PaymentMethod.cash)}',
          if (a.amount != null && a.amount != total) '⚠ ${formatRs(a.amount!)} ≠ ${formatRs(total)}',
        ];
      case VoiceIntent.reportLowStock:
        return ['📦 ${a.item ?? a.transcript}'];
      case VoiceIntent.requestLeave:
        return ['🗓 ${a.when ?? a.transcript}'];
      case VoiceIntent.recordExpense:
        if (a.amount == null) return null;
        return ['💸 ${formatRs(a.amount!)}', a.item ?? a.transcript];
      case VoiceIntent.requestAdvance:
        if (a.amount == null) return null;
        return ['💵 ${l.vAdvanceLine(formatRs(a.amount!))}'];
      case VoiceIntent.moveBooking:
        final b = _find(a, {BookingStatus.booked, BookingStatus.queued});
        final to = _toBarber(a);
        if (b == null || to == null) return null;
        return ['${b.customerName} → ${to.name}'];
      case VoiceIntent.addWalkIn:
        final name = a.customerName;
        if (name == null || name.isEmpty) return null;
        return ['➕ ${l.vWalkInLine(name)}', _serviceNames(_defaultServices(a.serviceIds), lang)];
      case VoiceIntent.checkIn:
        return ['🟢 ${l.vCheckInLine}'];
      case VoiceIntent.checkOut:
        return ['🔴 ${l.vCheckOutLine}'];
      case VoiceIntent.startBreak:
        return ['☕ ${l.vBreakOnLine}'];
      case VoiceIntent.endBreak:
        return ['✂ ${l.vBreakOffLine}'];
      case VoiceIntent.joinQueue:
        return ['🧍 ${l.vJoinLine}', _serviceNames(_defaultServices(a.serviceIds), lang)];
      case VoiceIntent.cancelBooking:
        final b = _myUpcoming;
        if (b == null) return null;
        return ['✖ ${l.vCancelLine(formatTime(context, b.start))}', _serviceNames(b.serviceIds, lang)];
      case VoiceIntent.signOut:
        return ['↩ ${l.vSignOutLine}'];
      default:
        return null;
    }
  }

  /// What to say when [describe] could not fill the card.
  String missing(VoiceAction a, BuildContext context) {
    final l = context.l10n;
    return switch (a.intent) {
      VoiceIntent.recordExpense || VoiceIntent.requestAdvance => l.vNeedAmount,
      VoiceIntent.cancelBooking => l.vNoBooking,
      VoiceIntent.startService ||
      VoiceIntent.completeService ||
      VoiceIntent.addWalkIn ||
      VoiceIntent.moveBooking => l.vNeedName,
      _ => l.notUnderstood,
    };
  }

  /// Spoken after saving, for the ones where a reply helps.
  String? afterSave(VoiceAction a, BuildContext context) {
    final l = context.l10n;
    final time = formatTime(context, _now);
    return switch (a.intent) {
      VoiceIntent.checkIn => l.vCheckedIn(time),
      VoiceIntent.checkOut => l.vCheckedOut(time),
      VoiceIntent.startBreak => l.vBreakOn,
      VoiceIntent.endBreak => l.vBreakOff,
      _ => l.saved,
    };
  }

  Future<void> execute(VoiceAction a) async {
    final backend = ref.read(backendProvider);
    switch (a.intent) {
      case VoiceIntent.startService:
        final b = _find(a, {BookingStatus.booked, BookingStatus.queued})!;
        await backend.setBookingStatus(b.id, BookingStatus.inChair);
      case VoiceIntent.completeService:
        final b = _find(a, {BookingStatus.inChair, BookingStatus.booked, BookingStatus.queued})!;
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
      case VoiceIntent.requestAdvance:
        await backend.requestAdvance(a.amount!, a.transcript);
      case VoiceIntent.moveBooking:
        final b = _find(a, {BookingStatus.booked, BookingStatus.queued})!;
        await backend.moveBooking(b.id, _toBarber(a)!.id);
      case VoiceIntent.addWalkIn:
        await backend.joinQueue(serviceIds: _defaultServices(a.serviceIds), customerName: a.customerName);
      case VoiceIntent.checkIn:
        await backend.presence('checkIn');
      case VoiceIntent.checkOut:
        await backend.presence('checkOut');
      case VoiceIntent.startBreak:
        await backend.presence('breakStart');
      case VoiceIntent.endBreak:
        await backend.presence('breakEnd');
      case VoiceIntent.joinQueue:
        await backend.joinQueue(serviceIds: _defaultServices(a.serviceIds));
      case VoiceIntent.cancelBooking:
        await backend.setBookingStatus(_myUpcoming!.id, BookingStatus.cancelled);
      case VoiceIntent.signOut:
        await backend.signOut();
      default:
        break;
    }
  }
}
