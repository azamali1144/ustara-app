import 'models.dart';

/// The fixed list of things a voice note can turn into. The AI may only
/// pick one of these; the server checks the speaker's role again before
/// anything is saved.
enum VoiceIntent {
  nextClient,
  startService,
  completeService,
  reportLowStock,
  myEarnings,
  requestLeave,
  moveBooking,
  recordExpense,
  unknown,
}

const Map<VoiceIntent, Set<Role>> voiceIntentRoles = {
  VoiceIntent.nextClient: {Role.barber, Role.partner, Role.admin},
  VoiceIntent.startService: {Role.barber, Role.partner, Role.admin},
  VoiceIntent.completeService: {Role.barber, Role.partner, Role.admin},
  VoiceIntent.reportLowStock: {Role.barber, Role.partner, Role.admin},
  VoiceIntent.myEarnings: {Role.barber, Role.partner, Role.admin},
  VoiceIntent.requestLeave: {Role.barber},
  VoiceIntent.moveBooking: {Role.partner, Role.admin},
  VoiceIntent.recordExpense: {Role.partner, Role.admin},
  VoiceIntent.unknown: {Role.barber, Role.partner, Role.admin},
};

bool roleMayUse(Role role, VoiceIntent intent) => voiceIntentRoles[intent]!.contains(role);

/// What the AI understood, shown on the confirm card before saving.
class VoiceAction {
  const VoiceAction({
    required this.intent,
    required this.transcript,
    this.customerName,
    this.serviceIds = const [],
    this.amount,
    this.method,
    this.item,
    this.when,
    this.toBarberName,
  });

  final VoiceIntent intent;
  final String transcript;
  final String? customerName;
  final List<String> serviceIds;
  final int? amount;
  final PaymentMethod? method;
  final String? item;
  final String? when;
  final String? toBarberName;

  /// Read-only intents answer without a confirm card.
  bool get isQuery => intent == VoiceIntent.nextClient || intent == VoiceIntent.myEarnings;

  Map<String, Object?> toMap() => {
    'intent': intent.name,
    'transcript': transcript,
    'customerName': customerName,
    'serviceIds': serviceIds,
    'amount': amount,
    'method': method?.name,
    'item': item,
    'when': when,
    'toBarberName': toBarberName,
  };

  factory VoiceAction.fromMap(Map<String, Object?> m) => VoiceAction(
    intent: VoiceIntent.values.firstWhere((i) => i.name == m['intent'], orElse: () => VoiceIntent.unknown),
    transcript: (m['transcript'] as String?) ?? '',
    customerName: m['customerName'] as String?,
    serviceIds: ((m['serviceIds'] as List?) ?? const []).cast<String>(),
    amount: (m['amount'] as num?)?.toInt(),
    method: PaymentMethod.values.where((p) => p.name == m['method']).firstOrNull,
    item: m['item'] as String?,
    when: m['when'] as String?,
    toBarberName: m['toBarberName'] as String?,
  );
}

/// Offline keyword parser used in demo mode and as a fallback when the AI
/// service cannot be reached. It understands simple Roman Urdu and English.
VoiceAction parseVoiceText(String text, {required List<Service> services, required List<Barber> barbers}) {
  final t = text.toLowerCase();
  bool has(List<String> words) => words.any(t.contains);

  final amountMatch = RegExp(r'(\d[\d,]*)')
      .allMatches(t)
      .map((m) => int.tryParse(m.group(1)!.replaceAll(',', '')))
      .whereType<int>();
  final amount = amountMatch.where((a) => a >= 50).firstOrNull;

  PaymentMethod? method;
  if (has(['jazzcash', 'jazz cash', 'jazz'])) {
    method = PaymentMethod.jazzCash;
  } else if (has(['easypaisa', 'easy paisa'])) {
    method = PaymentMethod.easypaisa;
  } else if (has(['raast'])) {
    method = PaymentMethod.raast;
  } else if (has(['card'])) {
    method = PaymentMethod.card;
  } else if (has(['cash', 'naqd'])) {
    method = PaymentMethod.cash;
  }

  final serviceIds = <String>[];
  const aliases = {
    'fade': ['fade'],
    'haircut': ['haircut', 'hair cut', 'baal', 'cutting'],
    'beard': ['beard', 'daarhi', 'darhi', 'dari'],
    'shave': ['shave', 'shaving'],
    'kids': ['kids', 'bachay', 'bache'],
    'hot_towel': ['hot towel', 'towel'],
  };
  for (final s in services) {
    final keys = aliases[s.id] ?? [s.nameEn.toLowerCase()];
    if (keys.any(t.contains)) serviceIds.add(s.id);
  }

  String? nameBefore(List<String> markers) {
    for (final m in markers) {
      final r = RegExp(r'([a-z]+)(?:\s+bhai)?\s+' + m).firstMatch(t);
      if (r != null) return _title(r.group(1)!);
    }
    return null;
  }

  if (has(['next customer', 'next client', 'agla customer', 'kaun hai', 'who is next'])) {
    return VoiceAction(intent: VoiceIntent.nextClient, transcript: text);
  }
  if (has(['kamai', 'earning', 'earnings', 'kitna kamaya'])) {
    return VoiceAction(intent: VoiceIntent.myEarnings, transcript: text);
  }
  if (has(['chutti', 'leave', 'off chahiye'])) {
    final when = RegExp(r'(kal|aaj|parson|tomorrow|today)[^,.]*').firstMatch(t)?.group(0);
    return VoiceAction(intent: VoiceIntent.requestLeave, transcript: text, when: when ?? text);
  }
  if (has(['khatam', 'low stock', 'running out', 'stock'])) {
    final item = RegExp(r'([a-z]+)\s+(khatam|low|running)').firstMatch(t)?.group(1);
    return VoiceAction(intent: VoiceIntent.reportLowStock, transcript: text, item: item == null ? null : _title(item));
  }
  if (has(['kharcha', 'expense'])) {
    return VoiceAction(intent: VoiceIntent.recordExpense, transcript: text, amount: amount, item: text);
  }
  if (has(['shift karo', 'move', 'ke paas'])) {
    final to = barbers.where((b) => t.contains(b.name.toLowerCase())).lastOrNull;
    return VoiceAction(
      intent: VoiceIntent.moveBooking,
      transcript: text,
      customerName: nameBefore(['ka', 'ki']),
      toBarberName: to?.name,
    );
  }
  if (has(['start', 'shuru', 'chair'])) {
    return VoiceAction(
      intent: VoiceIntent.startService,
      transcript: text,
      customerName: nameBefore(['ka', 'ki', 'ko']),
    );
  }
  if (has(['ho gaya', 'ho gayi', 'done', 'complete', 'diye', 'mukammal']) || amount != null) {
    return VoiceAction(
      intent: VoiceIntent.completeService,
      transcript: text,
      customerName: nameBefore(['ka', 'ki', 'ko']),
      serviceIds: serviceIds,
      amount: amount,
      method: method ?? PaymentMethod.cash,
    );
  }
  return VoiceAction(intent: VoiceIntent.unknown, transcript: text);
}

String _title(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
