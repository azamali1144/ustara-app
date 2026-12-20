/// The owner's control room: offer codes, campaigns and the audit trail.
library;

enum OfferKind { percent, amount }

class Offer {
  const Offer({
    required this.code,
    this.title = '',
    this.kind = OfferKind.percent,
    this.value = 10,
    this.endsAt,
    this.maxUses = 0,
    this.uses = 0,
    this.active = true,
  });

  final String code;
  final String title;
  final OfferKind kind;
  final int value;
  final DateTime? endsAt;

  /// 0 means no limit.
  final int maxUses;
  final int uses;
  final bool active;

  bool usableAt(DateTime now) =>
      active && (endsAt == null || now.isBefore(endsAt!)) && (maxUses == 0 || uses < maxUses);

  /// Rupees off a bill of [subtotal], never more than the bill.
  int discountOn(int subtotal) {
    final off = kind == OfferKind.percent ? (subtotal * value.clamp(0, 100) / 100).round() : value;
    return off.clamp(0, subtotal);
  }

  Offer copyWith({
    String? title,
    OfferKind? kind,
    int? value,
    DateTime? endsAt,
    bool clearEnd = false,
    int? maxUses,
    bool? active,
    int? uses,
  }) => Offer(
    code: code,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    value: value ?? this.value,
    endsAt: clearEnd ? null : (endsAt ?? this.endsAt),
    maxUses: maxUses ?? this.maxUses,
    uses: uses ?? this.uses,
    active: active ?? this.active,
  );

  factory Offer.fromMap(String code, Map<String, Object?> m, DateTime? Function(Object?) toDate) => Offer(
    code: code,
    title: (m['title'] as String?) ?? code,
    kind: m['kind'] == 'amount' ? OfferKind.amount : OfferKind.percent,
    value: (m['value'] as num?)?.toInt() ?? 0,
    endsAt: toDate(m['endsAt']),
    maxUses: (m['maxUses'] as num?)?.toInt() ?? 0,
    uses: (m['uses'] as num?)?.toInt() ?? 0,
    active: m['active'] != false,
  );
}

/// Upper case letters and digits only, 20 at most.
String cleanOfferCode(String v) {
  final s = v.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
  return s.length > 20 ? s.substring(0, 20) : s;
}

enum Audience { lapsed, all, members, newcomers }

extension AudienceWire on Audience {
  String get wire => this == Audience.newcomers ? 'new' : name;
}

class CampaignResult {
  const CampaignResult({required this.matched, required this.sent, required this.skipped, required this.noChannel});
  final int matched;
  final int sent;

  /// Held back by the no-spam rules (2 a month, just visited, opted out).
  final int skipped;

  /// No app and no phone to text.
  final int noChannel;

  factory CampaignResult.fromMap(Map<String, Object?> m) => CampaignResult(
    matched: (m['matched'] as num?)?.toInt() ?? 0,
    sent: (m['sent'] as num?)?.toInt() ?? 0,
    skipped: (m['skipped'] as num?)?.toInt() ?? 0,
    noChannel: (m['noChannel'] as num?)?.toInt() ?? 0,
  );
}

class AuditEntry {
  const AuditEntry({
    required this.what,
    required this.fields,
    required this.byName,
    required this.at,
    this.before = '',
    this.after = '',
  });
  final String what;
  final List<String> fields;
  final String byName;
  final DateTime at;
  final String before;
  final String after;

  factory AuditEntry.fromMap(Map<String, Object?> m, DateTime? Function(Object?) toDate) => AuditEntry(
    what: (m['what'] as String?) ?? '',
    fields: ((m['fields'] as List?) ?? const []).map((e) => '$e').toList(),
    byName: (m['byName'] as String?) ?? '',
    at: toDate(m['at']) ?? DateTime.now(),
    before: (m['before'] as String?) ?? '',
    after: (m['after'] as String?) ?? '',
  );
}

enum ExportKind { sales, customers, bookings, expenses, attendance }

/// Google Calendar "add event" link for a booking.
Uri googleCalendarLink({
  required String title,
  required DateTime start,
  required DateTime end,
  String details = '',
  String location = '',
}) {
  String f(DateTime d) {
    final u = d.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year}${two(u.month)}${two(u.day)}T${two(u.hour)}${two(u.minute)}00Z';
  }

  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': title,
    'dates': '${f(start)}/${f(end)}',
    if (details.isNotEmpty) 'details': details,
    if (location.isNotEmpty) 'location': location,
  });
}
