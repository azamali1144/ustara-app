// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class L10nUr extends L10n {
  L10nUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'استرا';

  @override
  String get tagline => 'ہر بار، بہترین۔';

  @override
  String get chooseLanguage => 'اپنی زبان منتخب کریں';

  @override
  String get phoneNumber => 'فون نمبر';

  @override
  String get yourName => 'آپ کا نام';

  @override
  String get sendCode => 'کوڈ بھیجیں';

  @override
  String get enterCode => '6 ہندسوں کا کوڈ درج کریں';

  @override
  String get verify => 'آگے بڑھیں';

  @override
  String get demoMode => 'ڈیمو موڈ: نمونہ ڈیٹا، کچھ آن لائن محفوظ نہیں ہوتا';

  @override
  String get tryAs => 'ایپ آزمائیں بطور';

  @override
  String get roleCustomer => 'کسٹمر';

  @override
  String get roleBarber => 'باربر';

  @override
  String get rolePartner => 'پارٹنر';

  @override
  String get roleAdmin => 'مالک';

  @override
  String get navHome => 'ہوم';

  @override
  String get navBook => 'بکنگ';

  @override
  String get navQueue => 'قطار';

  @override
  String get navRewards => 'انعامات';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get navToday => 'آج';

  @override
  String get navEarnings => 'کمائی';

  @override
  String get navMe => 'میں';

  @override
  String get navFloor => 'فلور';

  @override
  String get navCounter => 'کاؤنٹر';

  @override
  String get navCash => 'کیش';

  @override
  String get navApprovals => 'منظوری';

  @override
  String get navAlerts => 'الرٹس';

  @override
  String hello(String name) {
    return 'السلام علیکم، $name';
  }

  @override
  String get bookAgain => 'دوبارہ بک کریں';

  @override
  String bookAgainHint(String services, String barber) {
    return '$services، $barber کے ساتھ';
  }

  @override
  String nextFreeSlot(String time) {
    return 'اگلا خالی وقت: $time';
  }

  @override
  String get noPastVisits => 'اپنی پہلی بکنگ کریں';

  @override
  String get liveWait => 'ابھی انتظار کا وقت';

  @override
  String minutes(int n) {
    return '$n منٹ';
  }

  @override
  String get joinQueue => 'قطار میں شامل ہوں';

  @override
  String inQueue(int n) {
    return 'آپ قطار میں نمبر $n ہیں';
  }

  @override
  String get upcoming => 'آنے والی بکنگ';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get chooseServices => '1۔ سروس منتخب کریں';

  @override
  String get chooseBarber => '2۔ باربر منتخب کریں';

  @override
  String get anyBarber => 'کوئی بھی باربر، جلدی';

  @override
  String get chooseTime => '3۔ وقت منتخب کریں';

  @override
  String get today => 'آج';

  @override
  String get tomorrow => 'کل';

  @override
  String get noSlots => 'اس دن کوئی وقت خالی نہیں';

  @override
  String get confirmBooking => 'بکنگ کنفرم کریں';

  @override
  String bookingConfirmed(String time) {
    return '$time کے لیے بک ہو گیا';
  }

  @override
  String get forFamily => 'گھر کے فرد کے لیے (اختیاری)';

  @override
  String get stampCard => 'اسٹیمپ کارڈ';

  @override
  String stampsLeft(int n) {
    return 'مفت کٹ کے لیے مزید $n وزٹ';
  }

  @override
  String freeCutsReady(int n) {
    return '$n مفت کٹ تیار ہے';
  }

  @override
  String get visits => 'وزٹس';

  @override
  String get history => 'تاریخچہ';

  @override
  String get receipt => 'رسید';

  @override
  String get rateVisit => 'آپ کا وزٹ کیسا رہا؟';

  @override
  String get rateLowPrompt =>
      'معذرت۔ ہمیں بتائیں کیا غلط ہوا؛ یہ سیدھا مالک کو جائے گا۔';

  @override
  String get rateHighPrompt => 'شکریہ! کیا آپ گوگل پر ریویو دیں گے؟';

  @override
  String get send => 'بھیجیں';

  @override
  String get language => 'زبان';

  @override
  String get promotions => 'آفرز (مہینے میں زیادہ سے زیادہ 2)';

  @override
  String get bookingMessages => 'بکنگ پیغامات اور رسیدیں ہمیشہ آن رہتی ہیں';

  @override
  String get helpWhatsApp => 'واٹس ایپ پر مدد';

  @override
  String get signOut => 'سائن آؤٹ';

  @override
  String get myClients => 'آج کے میرے کلائنٹ';

  @override
  String get nextClient => 'اگلا کلائنٹ';

  @override
  String get inChair => 'کرسی پر';

  @override
  String get done => 'مکمل';

  @override
  String get noClients => 'کوئی کلائنٹ انتظار میں نہیں';

  @override
  String get holdToSpeak => 'دبائیں اور بولیں';

  @override
  String get listening => 'سن رہا ہے… روکنے کے لیے دبائیں';

  @override
  String get orType => 'یا جو بولنا ہے لکھیں';

  @override
  String get confirmTitle => 'کیا یہ محفوظ کریں؟';

  @override
  String get notUnderstood => 'معاف کیجیے، سمجھ نہیں آیا۔ دوبارہ کوشش کریں۔';

  @override
  String get saved => 'محفوظ ہو گیا';

  @override
  String get todayEarnings => 'آج';

  @override
  String get weekEarnings => 'اس ہفتے';

  @override
  String get monthEarnings => 'اس مہینے';

  @override
  String get cuts => 'کٹس';

  @override
  String get tips => 'ٹپس';

  @override
  String get onBreak => 'وقفے پر';

  @override
  String get backToWork => 'واپس کام پر';

  @override
  String get rating => 'ریٹنگ';

  @override
  String chair(int n) {
    return 'کرسی $n';
  }

  @override
  String get free => 'خالی';

  @override
  String busyLeft(int n) {
    return 'مصروف، $n منٹ باقی';
  }

  @override
  String get walkIn => 'واک اِن شامل کریں';

  @override
  String get noShow => 'نہیں آیا';

  @override
  String get moveTo => 'منتقل کریں';

  @override
  String get openBills => 'بل کے لیے تیار';

  @override
  String get takePayment => 'ادائیگی لیں';

  @override
  String get discount => 'رعایت (روپے)';

  @override
  String get discountReason => 'رعایت کی وجہ';

  @override
  String get useFreeCut => 'اسٹیمپ کارڈ سے مفت کٹ استعمال کریں';

  @override
  String get total => 'کل';

  @override
  String get paymentMethod => 'ادائیگی';

  @override
  String get todaysBills => 'آج کے بل';

  @override
  String get deleteBill => 'بل حذف کریں';

  @override
  String get openingCash => 'شروع کا کیش';

  @override
  String get openDrawer => 'دراز کھولیں';

  @override
  String get expectedCash => 'دراز میں ہونا چاہیے';

  @override
  String get countedCash => 'گنا ہوا کیش';

  @override
  String get closeDrawer => 'دن بند کریں';

  @override
  String get difference => 'فرق';

  @override
  String drawerClosed(String name) {
    return '$name نے دن بند کیا';
  }

  @override
  String get sales => 'سیل';

  @override
  String get chairsBusy => 'مصروف کرسیاں';

  @override
  String get cashInDrawer => 'دراز میں کیش';

  @override
  String get newCustomers => 'نئے کسٹمر';

  @override
  String get waitingForYou => 'آپ کی منظوری کے منتظر';

  @override
  String get approve => 'منظور';

  @override
  String get reject => 'مسترد';

  @override
  String get nothingPending => 'کچھ زیرِ التوا نہیں';

  @override
  String get noAlerts => 'کوئی الرٹ نہیں';

  @override
  String get dailySummary => 'آج اب تک';

  @override
  String get byBarber => 'باربر کے لحاظ سے';

  @override
  String get byPayment => 'ادائیگی کے لحاظ سے';

  @override
  String get requestSent => 'درخواست مالک کو بھیج دی گئی';

  @override
  String get reason => 'وجہ';

  @override
  String get customerName => 'کسٹمر کا نام';

  @override
  String get add => 'شامل کریں';

  @override
  String get queueEmpty => 'قطار خالی ہے';

  @override
  String get close => 'بند کریں';

  @override
  String get freeCutsLabel => 'مفت کٹس';

  @override
  String get staff => 'اسٹاف';

  @override
  String get inviteStaff => 'اسٹاف شامل کریں';

  @override
  String get inviteHint =>
      'وہ اس فون نمبر سے سائن اِن کر کے رسائی حاصل کریں گے۔';

  @override
  String get staffAdded => 'اسٹاف شامل ہو گیا';

  @override
  String get name => 'نام';

  @override
  String get tierMember => 'ممبر';

  @override
  String get tierRegular => 'ریگولر';

  @override
  String get tierGold => 'گولڈ';

  @override
  String get tierBrass => 'براس';

  @override
  String get yourTier => 'آپ کا لیول';

  @override
  String visitsToTier(int n) {
    return 'اگلے لیول کے لیے مزید $n وزٹ';
  }

  @override
  String get topTier => 'آپ سب سے اوپر کے لیول پر ہیں۔ شکریہ!';

  @override
  String get perkStamp => 'اسٹیمپ کارڈ: دسواں کٹ مفت';

  @override
  String get perkPriority => 'بکنگ میں ترجیحی وقت';

  @override
  String get perkTowel => 'ہر وزٹ پر مفت گرم تولیہ';

  @override
  String get perkBirthday => 'سالگرہ پر شیو ہماری طرف سے';

  @override
  String get referFriend => 'دوست کو بلائیں';

  @override
  String referHint(String amount) {
    return 'آپ دونوں کو $amount کی رعایت۔ اپنا کوڈ شیئر کریں:';
  }

  @override
  String get haveCode => 'دوست کا کوڈ ہے؟';

  @override
  String get apply => 'لگائیں';

  @override
  String creditReady(String amount) {
    return 'اگلے وزٹ پر $amount کی رعایت';
  }

  @override
  String get navStock => 'اسٹاک';

  @override
  String get stockLow => 'کم';

  @override
  String get addItem => 'آئٹم شامل کریں';

  @override
  String get quantity => 'تعداد';

  @override
  String get reorderAt => 'کب منگوانا ہے';

  @override
  String get expensesToday => 'آج کے اخراجات';

  @override
  String get addExpense => 'خرچہ شامل کریں';

  @override
  String get amount => 'رقم (روپے)';

  @override
  String get note => 'نوٹ';

  @override
  String get pending => 'مالک کی منظوری باقی';

  @override
  String get whatsappChats => 'آپ کے لیے واٹس ایپ چیٹس';

  @override
  String get markHandled => 'ہو گیا';

  @override
  String get payroll => 'اس مہینے کی تنخواہ';

  @override
  String get salary => 'تنخواہ';

  @override
  String get commission => 'کمیشن';

  @override
  String get advances => 'ایڈوانس';

  @override
  String get net => 'ادائیگی';

  @override
  String get markPaid => 'ادا شدہ';

  @override
  String get paid => 'ادا ہو گیا';

  @override
  String get editPay => 'تنخواہ کا اصول';

  @override
  String get commissionPercent => 'کمیشن %';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get reviewHelper => 'ریویو جواب مددگار';

  @override
  String get pasteReview => 'کسٹمر کا ریویو یہاں لکھیں';

  @override
  String get draftReply => 'جواب تیار کریں';

  @override
  String get copied => 'کاپی ہو گیا';

  @override
  String get requestAdvance => 'ایڈوانس کی درخواست';

  @override
  String get openTv => 'دکان کی ٹی وی اسکرین کھولیں';

  @override
  String get tvWait => 'ابھی انتظار';

  @override
  String get tvScan => 'بکنگ یا قطار کے لیے اسکین کریں';

  @override
  String get credit => 'کریڈٹ';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get membership => 'ممبرشپ';

  @override
  String perMonth(String amount) {
    return '$amount ماہانہ';
  }

  @override
  String planCuts(int n) {
    return 'مہینے میں $n کٹ اور بے شمار داڑھی';
  }

  @override
  String get join => 'شامل ہوں';

  @override
  String get membershipRequested =>
      'درخواست ہو گئی۔ شروع کرنے کے لیے کاؤنٹر پر ادائیگی کریں۔';

  @override
  String membershipActive(int n, String date) {
    return 'اس مہینے $n کٹ باقی، $date تک';
  }

  @override
  String get membershipRequests => 'ممبرشپ کی درخواستیں';

  @override
  String get activate => 'ادائیگی ہو گئی، شروع کریں';

  @override
  String depositDue(String amount) {
    return 'یہ بکنگ رکھنے کے لیے $amount ڈپازٹ ضروری ہے';
  }

  @override
  String get depositNote =>
      'پچھلی بکنگز چھوٹنے کی وجہ سے JazzCash یا Easypaisa پر ڈپازٹ بھیجیں۔ یہ آپ کے بل سے کم ہو جائے گا۔';

  @override
  String get depositsToConfirm => 'تصدیق کے لیے ڈپازٹ';

  @override
  String get depositReceived => 'مل گیا';

  @override
  String get depositPaidLabel => 'ڈپازٹ ادا';

  @override
  String get packages => 'دولہا اور تقریب پیکجز';

  @override
  String get requestQuote => 'قیمت معلوم کریں';

  @override
  String get people => 'افراد';

  @override
  String get date => 'تاریخ';

  @override
  String get pickDate => 'تاریخ منتخب کریں';

  @override
  String get packageRequests => 'پیکج کی درخواستیں';

  @override
  String quoteSent(String amount) {
    return 'قیمت: $amount';
  }

  @override
  String get sendQuote => 'قیمت بھیجیں';

  @override
  String get accept => 'قبول';

  @override
  String get decline => 'انکار';

  @override
  String get statusRequested => 'قیمت کا انتظار';

  @override
  String get statusConfirmed => 'کنفرم';

  @override
  String get statusDeclined => 'انکار';

  @override
  String get askShop => 'دکان سے پوچھیں';

  @override
  String get askHint => 'مثلاً کس باربر کے سب سے زیادہ ریگولر کسٹمر ہیں؟';

  @override
  String get ask => 'پوچھیں';

  @override
  String get cameIn => 'آئے (دروازے کا کیمرہ)';

  @override
  String footfallGap(int n) {
    return 'بلوں سے $n زیادہ لوگ آئے۔ کیمرے دیکھ لیں۔';
  }

  @override
  String get branches => 'برانچز';

  @override
  String get addBranch => 'برانچ شامل کریں';

  @override
  String get allBranches => 'آج تمام برانچز';

  @override
  String get address => 'پتہ';

  @override
  String get payCash => 'نقد';

  @override
  String get payJazzCash => 'جاز کیش';

  @override
  String get payEasypaisa => 'ایزی پیسہ';

  @override
  String get payRaast => 'راسٹ';

  @override
  String get payCard => 'کارڈ';

  @override
  String perPerson(String price) {
    return '$price فی کس';
  }
}
