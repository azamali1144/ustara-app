import 'models.dart';

/// A switch the owner can turn off in Backoffice. [screen] hides a whole tab.
class FeatureDef {
  const FeatureDef(this.key, this.role, this.en, this.ur, {this.screen});
  final String key;
  final Role role;
  final String en;
  final String ur;
  final String? screen;
  String label(String lang) => lang == 'ur' ? ur : en;
}

const featureCatalog = <FeatureDef>[
  // Customer
  FeatureDef('customer.book', Role.customer, 'Book appointments', 'بکنگ', screen: 'book'),
  FeatureDef('customer.queue', Role.customer, 'Live queue', 'لائیو لائن', screen: 'queue'),
  FeatureDef('customer.rewards', Role.customer, 'Rewards and stamps', 'انعامات اور سٹیمپ', screen: 'rewards'),
  FeatureDef('customer.memberships', Role.customer, 'Monthly memberships', 'ماہانہ ممبرشپ'),
  FeatureDef('customer.packages', Role.customer, 'Groom and event packages', 'دولہا اور تقریب پیکج'),
  FeatureDef('customer.referrals', Role.customer, 'Refer a friend', 'دوست کو بتائیں'),
  FeatureDef('customer.voice', Role.customer, 'Voice helper (mic)', 'آواز سے مدد (مائیک)'),
  FeatureDef('web.booking', Role.customer, 'Book from the website', 'ویب سائٹ سے بکنگ'),
  FeatureDef('web.queue', Role.customer, 'Join the line from the website', 'ویب سائٹ سے لائن میں شامل ہوں'),
  // Barber
  FeatureDef('barber.earnings', Role.barber, 'Earnings tab', 'کمائی', screen: 'earnings'),
  FeatureDef('barber.advance', Role.barber, 'Ask for advance', 'ایڈوانس کی درخواست'),
  FeatureDef('barber.voice', Role.barber, 'Voice helper (mic)', 'آواز سے مدد (مائیک)'),
  // Partner
  FeatureDef('partner.counter', Role.partner, 'Counter and payments', 'کاؤنٹر اور ادائیگی', screen: 'counter'),
  FeatureDef('partner.cash', Role.partner, 'Cash drawer', 'گلہ', screen: 'cash'),
  FeatureDef('partner.stock', Role.partner, 'Stock and shop requests', 'سٹاک اور درخواستیں', screen: 'stock'),
  FeatureDef('partner.discounts', Role.partner, 'Give discounts', 'رعایت دینا'),
  FeatureDef('partner.voice', Role.partner, 'Voice helper (mic)', 'آواز سے مدد (مائیک)'),
  // Owner
  FeatureDef('admin.askShop', Role.admin, 'Ask the shop', 'دکان سے پوچھیں'),
  FeatureDef('admin.footfall', Role.admin, 'Door camera check', 'دروازے کے کیمرے کی گنتی'),
  FeatureDef('admin.branches', Role.admin, 'Branches', 'برانچیں'),
  FeatureDef('admin.voice', Role.admin, 'Voice helper (mic)', 'آواز سے مدد (مائیک)'),
];

/// The shop's public profile on the website, edited by the owner in the app
/// or the web portal. Until real photos exist the site uses brand artwork.
class ShopSite {
  const ShopSite({
    this.aboutEn = '',
    this.aboutUr = '',
    this.address = '',
    this.directions = '',
    this.mapsUrl = '',
    this.phone = '',
    this.whatsapp = '',
    this.instagram = '',
    this.tiktok = '',
    this.facebook = '',
    this.googleReviewUrl = '',
    this.offerEn = '',
    this.offerUr = '',
    this.gallery = const [],
  });

  final String aboutEn;
  final String aboutUr;
  final String address;
  final String directions;
  final String mapsUrl;
  final String phone;
  final String whatsapp;
  final String instagram;
  final String tiktok;
  final String facebook;
  final String googleReviewUrl;
  final String offerEn;
  final String offerUr;

  /// Photo addresses for the website gallery. Empty means brand artwork.
  final List<String> gallery;

  static const fields = [
    'aboutEn', 'aboutUr', 'address', 'directions', 'mapsUrl', 'phone', 'whatsapp', //
    'instagram', 'tiktok', 'facebook', 'googleReviewUrl', 'offerEn', 'offerUr',
  ];

  Map<String, Object?> toMap() => {
    'aboutEn': aboutEn,
    'aboutUr': aboutUr,
    'address': address,
    'directions': directions,
    'mapsUrl': mapsUrl,
    'phone': phone,
    'whatsapp': whatsapp,
    'instagram': instagram,
    'tiktok': tiktok,
    'facebook': facebook,
    'googleReviewUrl': googleReviewUrl,
    'offerEn': offerEn,
    'offerUr': offerUr,
    'gallery': gallery,
  };

  factory ShopSite.fromMap(Map<String, Object?>? m) {
    if (m == null) return const ShopSite();
    String v(String k) => (m[k] as String?)?.trim() ?? '';
    return ShopSite(
      aboutEn: v('aboutEn'),
      aboutUr: v('aboutUr'),
      address: v('address'),
      directions: v('directions'),
      mapsUrl: v('mapsUrl'),
      phone: v('phone'),
      whatsapp: v('whatsapp'),
      instagram: v('instagram'),
      tiktok: v('tiktok'),
      facebook: v('facebook'),
      googleReviewUrl: v('googleReviewUrl'),
      offerEn: v('offerEn'),
      offerUr: v('offerUr'),
      gallery: ((m['gallery'] as List?) ?? const []).whereType<String>().toList(),
    );
  }

  /// Builds a copy from the editor's field values.
  factory ShopSite.fromFields(Map<String, String> f, {List<String> gallery = const []}) =>
      ShopSite.fromMap({...f, 'gallery': gallery});

  String value(String field) => (toMap()[field] as String?) ?? '';
}

/// Everything the owner controls from Backoffice: switches, voice phrases,
/// brand, theme and the app's own words.
class AppConfig {
  const AppConfig({
    this.features = const {},
    this.voicePhrases = const {},
    this.hideDefaultPhrases = const {},
    this.logoUrl,
    this.theme = 'brass',
    this.texts = const {},
    this.site = const ShopSite(),
  });

  /// Feature key to on/off. Missing means on.
  final Map<String, bool> features;

  /// 'role.lang' (e.g. 'barber.ur') to the owner's own phrases.
  final Map<String, List<String>> voicePhrases;

  /// Roles for which only the owner's phrases are shown.
  final Set<String> hideDefaultPhrases;

  /// Logo picture: a web address, or a data: URI in demo mode.
  final String? logoUrl;
  final String theme;

  /// Language ('en'/'ur') to text key to the owner's text.
  final Map<String, Map<String, String>> texts;

  /// The website's shop profile.
  final ShopSite site;

  bool on(String key) => features[key] ?? true;

  /// Tab names hidden for [role].
  Set<String> hiddenScreens(Role role) => {
    for (final f in featureCatalog)
      if (f.role == role && f.screen != null && !on(f.key)) f.screen!,
  };

  List<String> phrases(Role role, String lang) => voicePhrases['${role.name}.$lang'] ?? const [];

  AppConfig copyWith({
    Map<String, bool>? features,
    Map<String, List<String>>? voicePhrases,
    Set<String>? hideDefaultPhrases,
    String? logoUrl,
    bool clearLogo = false,
    String? theme,
    Map<String, Map<String, String>>? texts,
    ShopSite? site,
  }) => AppConfig(
    features: features ?? this.features,
    voicePhrases: voicePhrases ?? this.voicePhrases,
    hideDefaultPhrases: hideDefaultPhrases ?? this.hideDefaultPhrases,
    logoUrl: clearLogo ? null : (logoUrl ?? this.logoUrl),
    theme: theme ?? this.theme,
    texts: texts ?? this.texts,
    site: site ?? this.site,
  );

  Map<String, Object?> toMap() => {
    'features': features,
    'voicePhrases': voicePhrases,
    'hideDefaultPhrases': hideDefaultPhrases.toList(),
    'logoUrl': logoUrl,
    'theme': theme,
    'texts': texts,
    'site': site.toMap(),
  };

  factory AppConfig.fromMap(Map<String, Object?>? m) {
    if (m == null) return const AppConfig();
    Map<String, Object?> map(Object? v) => (v as Map?)?.cast<String, Object?>() ?? const {};
    return AppConfig(
      features: {for (final e in map(m['features']).entries) e.key: e.value == true},
      voicePhrases: {
        for (final e in map(m['voicePhrases']).entries)
          e.key: ((e.value as List?) ?? const []).whereType<String>().toList(),
      },
      hideDefaultPhrases: ((m['hideDefaultPhrases'] as List?) ?? const []).whereType<String>().toSet(),
      logoUrl: m['logoUrl'] as String?,
      theme: (m['theme'] as String?) ?? 'brass',
      site: ShopSite.fromMap((m['site'] as Map?)?.cast<String, Object?>()),
      texts: {
        for (final e in map(m['texts']).entries)
          e.key: {
            for (final t in map(e.value).entries)
              if (t.value is String && (t.value as String).trim().isNotEmpty) t.key: t.value as String,
          },
      },
    );
  }
}

/// Headings and descriptions shown first in the text editor; every other
/// text can be found by searching.
const mainTextKeys = <String>[
  'appName',
  'tagline',
  'navHome',
  'navBook',
  'navQueue',
  'navRewards',
  'navProfile',
  'navToday',
  'navEarnings',
  'navMe',
  'navFloor',
  'navCounter',
  'navCash',
  'navStock',
  'navTeam',
  'navInbox',
  'navInsights',
  'askShop',
  'dailySummary',
  'vTalk',
  'vYouCanSay',
  'holdToSpeak',
  'orType',
];
