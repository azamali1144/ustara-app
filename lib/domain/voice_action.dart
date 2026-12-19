import 'models.dart';

/// The fixed list of things a voice note can turn into. The AI may only
/// pick one of these; the server checks the speaker's role again before
/// anything is saved.
enum VoiceIntent {
  // Staff at the chair
  nextClient,
  startService,
  completeService,
  reportLowStock,
  myEarnings,
  requestLeave,
  requestAdvance,
  checkIn,
  checkOut,
  startBreak,
  endBreak,
  // Counter and owner
  moveBooking,
  recordExpense,
  addWalkIn,
  todaySales,
  teamStatus,
  pendingApprovals,
  askShop,
  // Customers
  joinQueue,
  myWaitTime,
  myStamps,
  cancelBooking,
  // Everyone
  queueStatus,
  navigate,
  switchLanguage,
  signOut,
  help,
  unknown,
}

const _staff = {Role.barber, Role.partner, Role.admin};
const _floor = {Role.barber, Role.partner};
const _counter = {Role.partner, Role.admin};
const _everyone = {Role.customer, Role.barber, Role.partner, Role.admin};

const Map<VoiceIntent, Set<Role>> voiceIntentRoles = {
  VoiceIntent.nextClient: _staff,
  VoiceIntent.startService: _staff,
  VoiceIntent.completeService: _staff,
  VoiceIntent.reportLowStock: _staff,
  VoiceIntent.myEarnings: _staff,
  VoiceIntent.requestLeave: {Role.barber, Role.partner},
  VoiceIntent.requestAdvance: _floor,
  VoiceIntent.checkIn: _floor,
  VoiceIntent.checkOut: _floor,
  VoiceIntent.startBreak: _floor,
  VoiceIntent.endBreak: _floor,
  VoiceIntent.moveBooking: _counter,
  VoiceIntent.recordExpense: _counter,
  VoiceIntent.addWalkIn: _counter,
  VoiceIntent.todaySales: _counter,
  VoiceIntent.teamStatus: _counter,
  VoiceIntent.pendingApprovals: {Role.admin},
  VoiceIntent.askShop: {Role.admin},
  VoiceIntent.joinQueue: {Role.customer},
  VoiceIntent.myWaitTime: {Role.customer},
  VoiceIntent.myStamps: {Role.customer},
  VoiceIntent.cancelBooking: {Role.customer},
  VoiceIntent.queueStatus: _everyone,
  VoiceIntent.navigate: _everyone,
  VoiceIntent.switchLanguage: _everyone,
  VoiceIntent.signOut: _everyone,
  VoiceIntent.help: _everyone,
  VoiceIntent.unknown: _everyone,
};

bool roleMayUse(Role role, VoiceIntent intent) => voiceIntentRoles[intent]!.contains(role);

/// Intents that only read and answer; everything else shows a confirm card.
const queryIntents = {
  VoiceIntent.nextClient,
  VoiceIntent.myEarnings,
  VoiceIntent.todaySales,
  VoiceIntent.teamStatus,
  VoiceIntent.pendingApprovals,
  VoiceIntent.askShop,
  VoiceIntent.myWaitTime,
  VoiceIntent.myStamps,
  VoiceIntent.queueStatus,
  VoiceIntent.navigate,
  VoiceIntent.switchLanguage,
  VoiceIntent.help,
  VoiceIntent.unknown,
};

/// Screen names the voice agent can open, per role. The first entry of each
/// list is the tab order in that role's bottom bar.
const Map<Role, List<String>> roleScreens = {
  Role.customer: ['home', 'book', 'queue', 'rewards', 'profile'],
  Role.barber: ['today', 'earnings', 'me'],
  Role.partner: ['floor', 'counter', 'cash', 'stock', 'me'],
  Role.admin: ['home', 'insights', 'team', 'inbox', 'me'],
};

/// Who is speaking and what they are looking at. Sent to the AI so a short
/// phrase like "ho gaya" means the client in this barber's chair.
class VoiceContext {
  const VoiceContext({required this.role, this.screen = ''});
  final Role role;
  final String screen;
}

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
    this.target,
    this.language,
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

  /// Screen to open for [VoiceIntent.navigate].
  final String? target;

  /// 'ur' or 'en' for [VoiceIntent.switchLanguage].
  final String? language;

  /// Read-only intents answer without a confirm card.
  bool get isQuery => queryIntents.contains(intent);

  VoiceAction copyWith({VoiceIntent? intent}) => VoiceAction(
    intent: intent ?? this.intent,
    transcript: transcript,
    customerName: customerName,
    serviceIds: serviceIds,
    amount: amount,
    method: method,
    item: item,
    when: when,
    toBarberName: toBarberName,
    target: target,
    language: language,
  );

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
    'target': target,
    'language': language,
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
    target: m['target'] as String?,
    language: m['language'] as String?,
  );
}

// ---------------------------------------------------------------------------
// Words. Each list mixes English, Roman Urdu and Urdu script, because people
// type and speak all three.

const _yesWords = [
  'haan',
  'han',
  'ji',
  'jee',
  'yes',
  'ok',
  'okay',
  'theek',
  'thik',
  'kar do',
  'save',
  'ہاں',
  'جی',
  'ٹھیک',
  'اوکے',
  'کر دو',
  'کردو',
];
const _noWords = ['nahi', 'nahin', 'na', 'no', 'cancel', 'mat', 'rehne do', 'نہیں', 'نا', 'مت', 'رہنے دو', 'کینسل'];

/// "Yes" or "no" after a confirm card; null when the reply is neither.
bool? parseYesNo(String text) {
  final t = ' ${normalizeVoiceText(text)} ';
  bool word(String w) => t.contains(' $w ') || t.contains(' $w,') || t.contains(' $w.');
  if (_noWords.any(word)) return false;
  if (_yesWords.any(word)) return true;
  return null;
}

/// Lower case, Urdu digits to ASCII, Urdu punctuation to spaces.
String normalizeVoiceText(String text) {
  const urduDigits = '۰۱۲۳۴۵۶۷۸۹';
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final ch in text.toLowerCase().runes) {
    final c = String.fromCharCode(ch);
    final u = urduDigits.indexOf(c);
    final a = arabicDigits.indexOf(c);
    if (u >= 0) {
      b.write(u);
    } else if (a >= 0) {
      b.write(a);
    } else if ('،۔؟!?'.contains(c)) {
      b.write(' ');
    } else {
      b.write(c);
    }
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

const _unitWords = {
  'ek': 1,
  'aik': 1,
  'ایک': 1,
  'do': 2,
  'دو': 2,
  'teen': 3,
  'tin': 3,
  'تین': 3,
  'char': 4,
  'chaar': 4,
  'چار': 4,
  'panch': 5,
  'paanch': 5,
  'پانچ': 5,
  'chay': 6,
  'chhe': 6,
  'che': 6,
  'چھ': 6,
  'saat': 7,
  'سات': 7,
  'aath': 8,
  'aat': 8,
  'آٹھ': 8,
  'nau': 9,
  'نو': 9,
  'das': 10,
  'دس': 10,
  'gyarah': 11,
  'گیارہ': 11,
  'barah': 12,
  'baara': 12,
  'بارہ': 12,
  'terah': 13,
  'تیرہ': 13,
  'chaudah': 14,
  'chauda': 14,
  'چودہ': 14,
  'pandrah': 15,
  'pandra': 15,
  'پندرہ': 15,
  'solah': 16,
  'sola': 16,
  'سولہ': 16,
  'satrah': 17,
  'سترہ': 17,
  'atharah': 18,
  'athara': 18,
  'اٹھارہ': 18,
  'unees': 19,
  'انیس': 19,
  'bees': 20,
  'بیس': 20,
  'pachees': 25,
  'پچیس': 25,
  'tees': 30,
  'تیس': 30,
  'chalees': 40,
  'چالیس': 40,
  'pachas': 50,
  'pachaas': 50,
  'پچاس': 50,
};
const _hundredWords = {'sau', 'so', 'سو'};
const _thousandWords = {'hazar', 'hazaar', 'hajar', 'ہزار', 'thousand'};
const _halfWords = {'dedh': 1.5, 'ڈیڑھ': 1.5, 'dhai': 2.5, 'ڈھائی': 2.5};

/// Every amount in the text: digits ("1,400") and spoken Urdu numbers
/// ("chaudah sau", "ڈیڑھ ہزار", "do hazar paanch sau"). Spoken numbers count
/// only with sau or hazar, so "de do" is not read as 2.
List<int> voiceAmounts(String text) {
  final t = normalizeVoiceText(text);
  final out = <int>[
    for (final m in RegExp(r'(\d[\d,]*)').allMatches(t)) ?int.tryParse(m.group(1)!.replaceAll(',', '')),
  ];
  var total = 0.0;
  var current = 0.0;
  var sawMultiplier = false;
  void flush() {
    final v = (total + current).round();
    if (sawMultiplier && v > 0) out.add(v);
    total = 0;
    current = 0;
    sawMultiplier = false;
  }

  for (final w in t.split(' ')) {
    if (_unitWords[w] case final n?) {
      current += n;
    } else if (_halfWords[w] case final h?) {
      current += h;
    } else if (_hundredWords.contains(w) && (current > 0 || sawMultiplier || total > 0)) {
      current = (current == 0 ? 1 : current) * 100;
      sawMultiplier = true;
    } else if (_thousandWords.contains(w)) {
      total += (current == 0 ? 1 : current) * 1000;
      current = 0;
      sawMultiplier = true;
    } else {
      flush();
    }
  }
  flush();
  return out;
}

/// Common Pakistani first names in Urdu script, so "بلال" finds "Bilal".
const urduNames = {
  'bilal': 'بلال',
  'usman': 'عثمان',
  'ali': 'علی',
  'ahmed': 'احمد',
  'ahmad': 'احمد',
  'hamza': 'حمزہ',
  'zain': 'زین',
  'umar': 'عمر',
  'umer': 'عمر',
  'hassan': 'حسن',
  'hasan': 'حسن',
  'hussain': 'حسین',
  'faisal': 'فیصل',
  'kamran': 'کامران',
  'imran': 'عمران',
  'saqib': 'ثاقب',
  'danish': 'دانش',
  'saad': 'سعد',
  'talha': 'طلحہ',
  'abdullah': 'عبداللہ',
  'khawaja': 'خواجہ',
  'asad': 'اسد',
  'fahad': 'فہد',
  'shoaib': 'شعیب',
  'waqas': 'وقاص',
  'noman': 'نعمان',
  'arsalan': 'ارسلان',
  'salman': 'سلمان',
  'rizwan': 'رضوان',
  'atif': 'عاطف',
  'yasir': 'یاسر',
  'junaid': 'جنید',
  'shahzad': 'شہزاد',
  'nadeem': 'ندیم',
  'tariq': 'طارق',
  'adil': 'عادل',
  'muhammad': 'محمد',
  'azam': 'اعظم',
  'ibrahim': 'ابراہیم',
  'zubair': 'زبیر',
  'haris': 'حارث',
  'awais': 'اویس',
  'raza': 'رضا',
  'kashif': 'کاشف',
  'sohail': 'سہیل',
  'naveed': 'نوید',
  'farhan': 'فرحان',
  'owais': 'اویس',
  'zeeshan': 'ذیشان',
  'mohsin': 'محسن',
  'babar': 'بابر',
  'shahid': 'شاہد',
  'javed': 'جاوید',
  'aslam': 'اسلم',
  'akram': 'اکرم',
  'rehan': 'ریحان',
  'sami': 'سمیع',
  'ayaan': 'ایان',
  'musa': 'موسیٰ',
  'yousaf': 'یوسف',
};

/// True when [name] (as stored, in English letters) is said in [text], in
/// English letters or Urdu script. Matches on the first name.
bool nameMentioned(String name, String text) {
  final t = normalizeVoiceText(text);
  final parts = name.toLowerCase().split(RegExp(r'\s+')).where((p) => p.length > 1).toList();
  if (parts.isEmpty) return false;
  final first = parts.first;
  if (RegExp('(^|[^a-z])${RegExp.escape(first)}([^a-z]|\$)').hasMatch(t)) return true;
  final ur = urduNames[first];
  return ur != null && t.contains(ur);
}

const _serviceWords = {
  'fade': ['fade', 'feed', 'فیڈ'],
  'haircut': ['haircut', 'hair cut', 'baal', 'cutting', 'kating', 'بال', 'کٹنگ', 'ہیئر کٹ', 'ہیر کٹ', 'کٹائی'],
  'beard': ['beard', 'daarhi', 'darhi', 'dari', 'dadhi', 'داڑھی', 'داڑہی', 'ڈاڑھی'],
  'shave': ['shave', 'shaving', 'shev', 'شیو', 'شیونگ'],
  'kids': ['kids', 'bachay', 'bache', 'bacha', 'بچے', 'بچوں', 'بچہ'],
  'hot_towel': ['hot towel', 'towel', 'tolia', 'تولیہ', 'تولیا'],
  'facial': ['facial', 'فیشل'],
  'massage': ['massage', 'maalish', 'malish', 'مالش', 'مساج'],
  'color': ['color', 'colour', 'dye', 'rang', 'کلر', 'رنگ'],
};

const _methodWords = {
  PaymentMethod.jazzCash: ['jazzcash', 'jazz cash', 'jazz', 'جاز کیش', 'جاز'],
  PaymentMethod.easypaisa: ['easypaisa', 'easy paisa', 'easy pesa', 'ایزی پیسہ', 'ایزی پیسا', 'ایزی'],
  PaymentMethod.raast: ['raast', 'rast', 'راست', 'راسٹ'],
  PaymentMethod.card: ['card', 'kaard', 'کارڈ', 'atm'],
  PaymentMethod.cash: ['cash', 'naqd', 'naqad', 'kesh', 'کیش', 'نقد'],
};

/// Screen words. Keys are screen names from [roleScreens], or aliases that
/// [resolveScreen] maps to the right tab for the role.
const _screenWords = {
  'home': ['home', 'ghar', 'main screen', 'ہوم', 'گھر'],
  'book': ['book', 'booking', 'appointment', 'بکنگ', 'بک', 'اپوائنٹمنٹ'],
  'queue': ['queue', 'line', 'lain', 'qatar', 'لائن', 'قطار'],
  'rewards': ['reward', 'stamp', 'inaam', 'انعام', 'سٹیمپ', 'اسٹیمپ'],
  'profile': ['profile', 'account', 'setting', 'پروفائل', 'اکاؤنٹ', 'سیٹنگ'],
  'today': ['today', 'aaj', 'آج'],
  'earnings': ['earning', 'kamai', 'کمائی', 'تنخواہ', 'salary', 'tankhwah'],
  'floor': ['floor', 'chair', 'kursi', 'فلور', 'کرسی', 'کرسیاں'],
  'counter': ['counter', 'bill', 'payment', 'کاؤنٹر', 'بل'],
  'cash': ['cash', 'drawer', 'galla', 'gallah', 'گلہ', 'دراز', 'کیش'],
  'stock': ['stock', 'saman', 'samaan', 'سٹاک', 'اسٹاک', 'سامان'],
  'insights': ['insight', 'stats', 'report', 'riport', 'hisaab', 'hisab', 'analysis', 'رپورٹ', 'حساب', 'اعداد'],
  'team': ['team', 'staff', 'attendance', 'hazri', 'haazri', 'ٹیم', 'سٹاف', 'حاضری'],
  'inbox': ['inbox', 'approval', 'manzoori', 'request', 'درخواست', 'منظوری', 'ان باکس'],
  'me': ['my page', 'mera page', 'میرا صفحہ', 'میرا پیج'],
};

/// The tab for a spoken screen word, mapped onto what this role has.
String? resolveScreen(String? target, Role role) {
  if (target == null) return null;
  final screens = roleScreens[role]!;
  if (screens.contains(target)) return target;
  const aliases = {
    'profile': 'me',
    'me': 'profile',
    'today': 'home',
    'earnings': 'me',
    'rewards': 'profile',
    'cash': 'counter',
    'counter': 'floor',
    'team': 'floor',
    'queue': 'floor',
    'home': 'today',
    'inbox': 'home',
    'stock': 'me',
  };
  if (role == Role.admin && const {'floor', 'queue', 'counter', 'cash', 'today'}.contains(target)) return 'home';
  final alt = aliases[target];
  if (alt != null && screens.contains(alt)) return alt;
  if (target == 'home') return screens.first;
  return null;
}

/// Offline parser used in demo mode and when the AI service cannot be
/// reached. Understands English, Roman Urdu and Urdu script. [context]
/// breaks ties: the same words mean different things to a customer and a
/// barber, and on different screens.
VoiceAction parseVoiceText(
  String text, {
  required List<Service> services,
  required List<Barber> barbers,
  VoiceContext? context,
}) {
  final role = context?.role ?? Role.barber;
  final screen = context?.screen ?? '';
  final t = normalizeVoiceText(text);
  bool has(List<String> words) => words.any(t.contains);
  VoiceAction act(
    VoiceIntent intent, {
    String? customerName,
    List<String> serviceIds = const [],
    int? amount,
    PaymentMethod? method,
    String? item,
    String? when,
    String? toBarberName,
    String? target,
    String? language,
  }) => VoiceAction(
    intent: intent,
    transcript: text,
    customerName: customerName,
    serviceIds: serviceIds,
    amount: amount,
    method: method,
    item: item,
    when: when,
    toBarberName: toBarberName,
    target: target,
    language: language,
  );

  if (t.isEmpty) return act(VoiceIntent.unknown);

  final amount = voiceAmounts(t).where((a) => a >= 50).firstOrNull;
  PaymentMethod? method;
  for (final e in _methodWords.entries) {
    if (has(e.value)) {
      method = e.key;
      break;
    }
  }
  final serviceIds = <String>[];
  for (final s in services) {
    final words = _serviceWords[s.id] ?? [s.nameEn.toLowerCase()];
    if (has(words) || (s.nameUr.isNotEmpty && t.contains(s.nameUr))) serviceIds.add(s.id);
  }
  String? screenWord() {
    for (final e in _screenWords.entries) {
      if (has(e.value)) return e.key;
    }
    return null;
  }

  String? nameBefore(List<String> markers) {
    for (final m in markers) {
      final r = RegExp(r'([a-z]+)(?:\s+(?:bhai|sahab|sahib))?\s+' + m + r'\b').firstMatch(t);
      if (r != null && !const {'mera', 'meri', 'is', 'us', 'aaj', 'kal', 'customer', 'client'}.contains(r.group(1))) {
        return _title(r.group(1)!);
      }
      final u = RegExp(r'(\S+)(?:\s+(?:بھائی|صاحب))?\s+' + _urduMarker(m) + r'(\s|$)').firstMatch(t);
      if (u != null) {
        final word = u.group(1)!;
        final roman = urduNames.entries.where((e) => e.value == word).firstOrNull?.key;
        if (roman != null) return _title(roman);
      }
    }
    return null;
  }

  // 1. App-wide commands.
  if (has(['sign out', 'signout', 'log out', 'logout', 'سائن آؤٹ', 'لاگ آؤٹ'])) {
    return act(VoiceIntent.signOut);
  }
  final wantsUrdu = has(['urdu', 'اردو']);
  final wantsEnglish = has(['english', 'angrezi', 'inglish', 'انگلش', 'انگریزی']);
  if ((wantsUrdu || wantsEnglish) &&
      (has([
            'language',
            'zuban',
            'zaban',
            'زبان',
            'mein karo',
            'kar do',
            'میں کرو',
            'کر دو',
            'change',
            'badal',
            'بدل',
          ]) ||
          t.split(' ').length <= 3)) {
    return act(VoiceIntent.switchLanguage, language: wantsUrdu ? 'ur' : 'en');
  }
  if (has(['help', 'madad', 'kya kar sakt', 'kya bol', 'مدد', 'کیا کر سکت', 'کیا بول'])) {
    return act(VoiceIntent.help);
  }
  final open = has([
    'open',
    'kholo',
    'khol do',
    'dikhao',
    'dikha do',
    'le chalo',
    'jao',
    'go to',
    'show',
    'کھولو',
    'کھول دو',
    'دکھاؤ',
    'دکھا دو',
    'لے چلو',
    'جاؤ',
    'پر جاؤ',
  ]);
  if (open) {
    final target = resolveScreen(screenWord(), role);
    if (target != null) return act(VoiceIntent.navigate, target: target);
  }

  if (role != Role.customer && has(['kharcha', 'kharch', 'expense', 'خرچہ', 'خرچ'])) {
    return act(VoiceIntent.recordExpense, amount: amount, item: text);
  }

  // 2. Attendance and breaks (barbers and partners).
  if (role == Role.barber || role == Role.partner) {
    if (has([
      'break khatam',
      'break over',
      'break end',
      'wapas aa gaya',
      'wapis aa gaya',
      'back from break',
      'وقفہ ختم',
      'بریک ختم',
      'واپس آ گیا',
      'واپس آگیا',
    ])) {
      return act(VoiceIntent.endBreak);
    }
    if (has(['break', 'waqfa', 'namaz', 'chai pe', 'khana kha', 'وقفہ', 'بریک', 'نماز', 'چائے', 'کھانا'])) {
      return act(VoiceIntent.startBreak);
    }
    if (has([
      'check out',
      'checkout',
      'ghar ja',
      'ja raha hoon',
      'ja raha hun',
      'nikal raha',
      'chhutti kar',
      'duty khatam',
      "i'm leaving",
      'leaving now',
      'گھر جا',
      'جا رہا ہوں',
      'نکل رہا',
      'ڈیوٹی ختم',
      'چھٹی کر رہا',
    ])) {
      return act(VoiceIntent.checkOut);
    }
    if (has([
      'check in',
      'checkin',
      'aa gaya',
      'agaya',
      'pahunch gaya',
      'pohanch gaya',
      'duty shuru',
      'hazri laga',
      "i'm in",
      'i am in',
      'حاضری لگا',
      'آ گیا',
      'آگیا',
      'پہنچ گیا',
      'ڈیوٹی شروع',
    ])) {
      return act(VoiceIntent.checkIn);
    }
  }

  // 3. Customer phrases.
  if (role == Role.customer) {
    if (has(['cancel', 'mansookh', 'kainsal', 'کینسل', 'منسوخ'])) return act(VoiceIntent.cancelBooking);
    if (has([
      'kitni der',
      'kitna time',
      'meri bari',
      'meri baari',
      'mera number',
      'how long',
      'my turn',
      'wait time',
      'کتنی دیر',
      'میری باری',
      'میرا نمبر',
      'کتنا وقت',
    ])) {
      return act(VoiceIntent.myWaitTime);
    }
    if (has(['stamp', 'free cut', 'muft', 'points', 'loyalty', 'سٹیمپ', 'اسٹیمپ', 'مفت', 'پوائنٹ'])) {
      return act(VoiceIntent.myStamps);
    }
    if (has(['join', 'laga do', 'lagao', 'naam likh', 'لگا دو', 'لگاؤ', 'نام لکھ'])) {
      return act(VoiceIntent.joinQueue, serviceIds: serviceIds);
    }
    if (has(['book', 'appointment', 'waqt lena', 'بک', 'بکنگ', 'اپوائنٹمنٹ', 'وقت لینا'])) {
      return act(VoiceIntent.navigate, target: 'book');
    }
    if (has(['queue', 'line', 'kitne log', 'rush', 'رش', 'لائن', 'کتنے لوگ', 'قطار'])) {
      return act(VoiceIntent.queueStatus);
    }
    final target = resolveScreen(screenWord(), role);
    if (target != null) return act(VoiceIntent.navigate, target: target);
    return act(VoiceIntent.unknown);
  }

  // 4. Owner and counter questions.
  if (role == Role.admin || role == Role.partner) {
    if (has(['approval', 'manzoori', 'pending', 'request', 'منظوری', 'درخواست']) && role == Role.admin) {
      return act(VoiceIntent.pendingApprovals);
    }
    if (has([
      'kaun aaya',
      'kon aaya',
      'kaun hai shop',
      'who is in',
      'who came',
      'team',
      'staff',
      'hazri',
      'attendance',
      'کون آیا',
      'ٹیم',
      'سٹاف',
      'حاضری',
    ])) {
      return act(VoiceIntent.teamStatus);
    }
    if (has([
      'sale',
      'sales',
      'aaj ki kamai',
      'galla',
      'kitna paisa',
      'kitne paise',
      'total',
      'سیل',
      'آج کی کمائی',
      'گلہ',
      'کتنے پیسے',
      'ٹوٹل',
    ])) {
      return act(VoiceIntent.todaySales);
    }
    if (role == Role.admin &&
        (t.endsWith('?') ||
            has(['kaun sa', 'konsa', 'which', 'best', 'busiest', 'zyada', 'sab se', 'کون سا', 'سب سے', 'زیادہ']))) {
      return act(VoiceIntent.askShop);
    }
  }

  // 5. Floor work.
  if (has([
    'next customer',
    'next client',
    'agla customer',
    'agla client',
    'agla kaun',
    'kaun hai',
    'who is next',
    'اگلا گاہک',
    'اگلا کسٹمر',
    'اگلا کون',
    'کون ہے',
  ])) {
    return act(VoiceIntent.nextClient);
  }
  if (has(['queue', 'line', 'kitne log', 'waiting', 'intezar', 'لائن', 'قطار', 'کتنے لوگ', 'انتظار'])) {
    return act(VoiceIntent.queueStatus);
  }
  if (has(['advance', 'peshgi', 'udhaar', 'udhar', 'ایڈوانس', 'پیشگی', 'ادھار'])) {
    return act(VoiceIntent.requestAdvance, amount: amount, item: text);
  }
  if (has(['kamai', 'earning', 'kitna kamaya', 'meri sale', 'کمائی', 'کتنا کمایا'])) {
    return act(role == Role.barber ? VoiceIntent.myEarnings : VoiceIntent.todaySales);
  }
  if (has(['chutti', 'chhutti', 'leave', 'off chahiye', 'چھٹی'])) {
    final when = RegExp(r'(kal|aaj|parson|tomorrow|today|کل|آج|پرسوں)[^,.]*').firstMatch(t)?.group(0);
    return act(VoiceIntent.requestLeave, when: when ?? text);
  }
  if (has([
    'khatam hone',
    'khatam ho ga',
    'low stock',
    'running out',
    'stock',
    'nahi raha',
    'ختم ہونے',
    'ختم ہو گ',
    'ختم ہوگ',
    'سٹاک',
    'نہیں رہا',
    'کم ہے',
    'kam hai',
  ])) {
    final item =
        RegExp(r'([a-z]+)\s+(khatam|low|running|nahi|kam)').firstMatch(t)?.group(1) ??
        RegExp(r'(\S+)\s+(ختم|نہیں|کم)').firstMatch(t)?.group(1);
    return act(VoiceIntent.reportLowStock, item: item == null ? null : _title(item));
  }
  if (has(['shift karo', 'shift kar', 'move', 'ke paas', 'ke pas', 'شفٹ', 'کے پاس'])) {
    final customer = nameBefore(['ka', 'ki', 'ko']);
    final to = barbers
        .where((b) => nameMentioned(b.name, t) && b.name.toLowerCase() != customer?.toLowerCase())
        .lastOrNull;
    return act(VoiceIntent.moveBooking, customerName: customer, toBarberName: to?.name);
  }
  final walkIn = has([
    'walk in',
    'walk-in',
    'walkin',
    'naya customer',
    'naya client',
    'customer aaya',
    'customer aya',
    'add karo',
    'add kar',
    'نیا گاہک',
    'نیا کسٹمر',
    'گاہک آیا',
    'کسٹمر آیا',
    'ایڈ کرو',
  ]);
  if ((role == Role.partner || role == Role.admin) &&
      (walkIn || (screen == 'counter' && serviceIds.isNotEmpty && amount == null && !has(_doneWords)))) {
    return act(
      VoiceIntent.addWalkIn,
      customerName: nameBefore(['ka', 'ki', 'ko', 'hai', 'aaya', 'aya']) ?? _nameAfter(t),
      serviceIds: serviceIds,
    );
  }
  if (has(['start', 'shuru', 'chair pe', 'bitha', 'شروع', 'بٹھا', 'کرسی پر'])) {
    return act(VoiceIntent.startService, customerName: nameBefore(['ka', 'ki', 'ko']));
  }
  if (has(_doneWords) || amount != null) {
    return act(
      VoiceIntent.completeService,
      customerName: nameBefore(['ka', 'ki', 'ko']),
      serviceIds: serviceIds,
      amount: amount,
      method: method ?? PaymentMethod.cash,
    );
  }
  final target = resolveScreen(screenWord(), role);
  if (target != null && t.split(' ').length <= 3) return act(VoiceIntent.navigate, target: target);
  return act(VoiceIntent.unknown);
}

const _doneWords = [
  'ho gaya',
  'ho gayi',
  'hogaya',
  'done',
  'complete',
  'diye',
  'mukammal',
  'farigh',
  'ہو گیا',
  'ہوگیا',
  'ہو گئی',
  'مکمل',
  'دیے',
  'دئیے',
  'فارغ',
];

String _urduMarker(String m) => switch (m) {
  'ka' => 'کا',
  'ki' => 'کی',
  'ko' => 'کو',
  'hai' => 'ہے',
  _ => 'آیا',
};

String? _nameAfter(String t) {
  final r = RegExp(r'(?:customer|client|naam|name)\s+([a-z]+)').firstMatch(t);
  if (r != null) return _title(r.group(1)!);
  for (final e in urduNames.entries) {
    if (t.contains(e.value)) return _title(e.key);
  }
  return null;
}

String _title(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
