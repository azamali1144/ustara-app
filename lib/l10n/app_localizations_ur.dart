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
  String get editPay => 'تنخواہ بدلیں';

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

  @override
  String get back => 'واپس';

  @override
  String get subtotal => 'قیمت';

  @override
  String get freeCut => 'مفت کٹ';

  @override
  String get freeCutNotYet => 'ابھی مفت کٹ نہیں';

  @override
  String stampsToFreeCut(int stamps, int target, int left) {
    return '$target میں سے $stamps مہریں · مفت کٹ کے لیے مزید $left وزٹ';
  }

  @override
  String get depositPaidLine => 'ایڈوانس پہلے دیا ہوا';

  @override
  String get transactionId => 'ٹرانزیکشن آئی ڈی (آخری نمبر)';

  @override
  String get cardSlipNumber => 'کارڈ سلپ نمبر';

  @override
  String get paymentRefHelp =>
      'ادائیگی لیں دبانے سے پہلے دکان کے فون پر رقم آنے کی تصدیق کریں۔';

  @override
  String get howJazzCash => 'گاہک اپنی جاز کیش ایپ سے اس نمبر پر رقم بھیجے:';

  @override
  String get howEasypaisa => 'گاہک اپنی ایزی پیسہ ایپ سے اس نمبر پر رقم بھیجے:';

  @override
  String get howRaast =>
      'گاہک کسی بھی بینک ایپ میں راسٹ چنے اور اس راسٹ آئی ڈی پر بھیجے۔ رقم فوراً اور مفت آتی ہے۔';

  @override
  String get howCard => 'کارڈ مشین پر کارڈ لگائیں، پھر سلپ نمبر لکھیں۔';

  @override
  String get noAccountSet =>
      'مالک نے ابھی یہ اکاؤنٹ شامل نہیں کیا (مالک > میں > ادائیگی اکاؤنٹس)۔';

  @override
  String get accountTitle => 'اکاؤنٹ ٹائٹل (اکاؤنٹ پر نام)';

  @override
  String get raastId => 'راسٹ آئی ڈی (بینک اکاؤنٹ سے منسلک موبائل نمبر)';

  @override
  String get bankName => 'بینک کا نام';

  @override
  String get cardMachine => 'کارڈ مشین (بینک)';

  @override
  String get paymentAccounts => 'ادائیگی اکاؤنٹس';

  @override
  String get paymentAccountsHint =>
      'کاؤنٹر پر دکھائی جانے والی جاز کیش، ایزی پیسہ، راسٹ اور کارڈ کی تفصیل';

  @override
  String get waitingInQueue => 'قطار میں انتظار';

  @override
  String get rejectWhy => 'انکار کی وجہ کیا ہے؟';

  @override
  String get rejectNoBudget => 'اس مہینے بجٹ نہیں';

  @override
  String get rejectTooMuch => 'رقم زیادہ ہے';

  @override
  String get rejectTalkFirst => 'پہلے مجھ سے بات کریں';

  @override
  String get rejectNotNow => 'ابھی نہیں، بعد میں پوچھیں';

  @override
  String get doorCheckTitle => 'دروازے کے کیمرے کی جانچ (آج)';

  @override
  String get doorCheckExplain =>
      'دروازے کا کیمرہ اندر آنے والے ہر شخص کو گنتا ہے۔ اسے بلوں سے ملا کر دیکھتے ہیں کہ کہیں کسی گاہک کا کام ہوا ہو اور بل نہ بنا ہو۔';

  @override
  String get doorWalkedIn => 'اندر آنے والے لوگ';

  @override
  String get doorPaid => 'ادائیگی کرنے والے گاہک';

  @override
  String get doorInShop => 'ابھی کرسی پر یا انتظار میں';

  @override
  String get doorCompanions => 'ساتھ آئے دوست یا بچے (تقریباً 15٪)';

  @override
  String get doorUnexplained => 'جن کا حساب نہیں';

  @override
  String get doorOk => 'سب حساب ٹھیک ہے۔';

  @override
  String doorWarn(int n) {
    return '$n لوگوں کا حساب نہیں ملا۔ کیمرے کی ریکارڈنگ اور آج کے بل دیکھیں۔';
  }

  @override
  String waitingFor(int m) {
    return '$m منٹ سے انتظار';
  }

  @override
  String get nobodyTookYet => 'ابھی کسی باربر نے نہیں لیا';

  @override
  String get payRuleNow => 'تنخواہ + کمیشن';

  @override
  String get takePhoto => 'تصویر کھینچیں';

  @override
  String get choosePhoto => 'گیلری سے چنیں';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String get changePhoto => 'پروفائل تصویر بدلیں';

  @override
  String get navTeam => 'ٹیم';

  @override
  String get teamInNow => 'ابھی دکان پر';

  @override
  String get teamWaitingTime => 'گاہکوں کے انتظار کا وقت';

  @override
  String get teamExplain =>
      'آنے اور جانے کا وقت ہر شخص کے فون سے خود بخود ریکارڈ ہوتا ہے (دکان پر ایپ کا پہلا اور آخری استعمال)، چاہے وہ \'میں آ گیا\' دبانا بھول جائیں۔ کسی پر ٹیپ کریں اور آج کا سارا کام دیکھیں۔';

  @override
  String get allActivity => 'آج جو کچھ ہوا';

  @override
  String get noActivityYet => 'آج ابھی کچھ ریکارڈ نہیں ہوا۔';

  @override
  String minutesShort(int m) {
    return '$m منٹ';
  }

  @override
  String hoursMinutes(int h, int m) {
    return '$h گھنٹے $m منٹ';
  }

  @override
  String get statusNotIn => 'ابھی نہیں آئے';

  @override
  String statusLeft(String time) {
    return '$time پر چلے گئے';
  }

  @override
  String statusWithClient(String name) {
    return '$name کے ساتھ';
  }

  @override
  String get statusWaiting => 'گاہک کا انتظار';

  @override
  String get arrived => 'آمد';

  @override
  String get late => 'دیر سے';

  @override
  String get lateNote => 'دکان کھلنے کے 15 منٹ سے زیادہ بعد آئے۔';

  @override
  String get atShop => 'دکان پر';

  @override
  String get withClients => 'گاہکوں کے ساتھ';

  @override
  String get waitingForCustomers => 'انتظار';

  @override
  String get clients => 'گاہک';

  @override
  String get avgPerClient => 'فی گاہک';

  @override
  String get actCheckIn => 'پہنچ گئے (\'میں آ گیا\' دبایا)';

  @override
  String get actCheckOut => 'آج کے لیے چلے گئے';

  @override
  String get actBreakStart => 'وقفہ شروع کیا';

  @override
  String get actBreakEnd => 'وقفے سے واپس';

  @override
  String actClientStart(String name, String work) {
    return '$name کا کام شروع کیا: $work';
  }

  @override
  String actWaited(int m) {
    return 'گاہک نے $m منٹ انتظار کیا';
  }

  @override
  String actClientDone(String name, String work) {
    return '$name کا کام مکمل: $work';
  }

  @override
  String actPayment(String amount, String name, String method) {
    return '$name سے $amount وصول کیے $method';
  }

  @override
  String actWalkIn(String name) {
    return 'واک اِن $name شامل کیا';
  }

  @override
  String actNoShow(String name) {
    return '$name نہیں آئے';
  }

  @override
  String actCancel(String name) {
    return '$name کی بکنگ منسوخ';
  }

  @override
  String actMove(String name, String barber) {
    return '$name کو $barber کے پاس بھیجا';
  }

  @override
  String actVoid(String name, String amount, String reason) {
    return '$name کا $amount کا بل ہٹایا: $reason';
  }

  @override
  String actLowStock(String item) {
    return 'سامان کم ہونے کی اطلاع: $item';
  }

  @override
  String actLeave(String when) {
    return 'چھٹی مانگی: $when';
  }

  @override
  String actAdvance(String amount) {
    return '$amount ایڈوانس مانگا';
  }

  @override
  String actExpense(String amount, String note) {
    return '$amount خرچ کیے: $note';
  }

  @override
  String actCashOpen(String amount) {
    return '$amount کے ساتھ کیش دراز کھولی';
  }

  @override
  String actCashClose(String amount) {
    return 'دن بند کیا، $amount گنے';
  }

  @override
  String forBarber(String name) {
    return '$name کے لیے';
  }

  @override
  String get navInbox => 'ان باکس';

  @override
  String get attendanceToday => 'آج کی حاضری';

  @override
  String get notCheckedIn => 'ابھی حاضری نہیں لگی';

  @override
  String inSince(String time) {
    return '$time سے دکان پر';
  }

  @override
  String leftAt(String time) {
    return '$time پر چلے گئے';
  }

  @override
  String get imIn => 'میں آ گیا';

  @override
  String get imLeaving => 'میں آج کے لیے جا رہا ہوں';

  @override
  String get attendanceAuto =>
      'دکان پر ایپ استعمال کرنے سے حاضری خود بھی لگ جاتی ہے۔ آپ مائیک میں \'میں آ گیا\' بھی کہہ سکتے ہیں۔';

  @override
  String get reviewHelperExplain =>
      'گاہک ایپ میں جو ریویو دیتے ہیں وہ یہاں نظر آتے ہیں۔ کسی پر ٹیپ کریں، یا گوگل یا فیس بک کا ریویو پیسٹ کریں، اور AI ایک شائستہ جواب لکھ دے گا جسے آپ کاپی کر سکتے ہیں۔';

  @override
  String get customerReviews => 'گاہکوں کے ریویو';

  @override
  String get noReviewsYet => 'ابھی کوئی ریویو نہیں۔';

  @override
  String vCheckedIn(String time) {
    return 'خوش آمدید! آپ کی حاضری $time پر لگ گئی۔';
  }

  @override
  String vCheckedOut(String time) {
    return '$time پر چھٹی لگ گئی۔ اللہ حافظ!';
  }

  @override
  String get vBreakOn => 'وقفہ شروع۔ واپس آ کر کہیں \"وقفہ ختم\"۔';

  @override
  String get vBreakOff => 'خوش آمدید۔ آپ اگلے گاہک کے لیے فارغ ہیں۔';

  @override
  String vQueue(int count, int minutes) {
    return '$count لوگ انتظار میں ہیں۔ نئے آنے والے کو تقریباً $minutes منٹ لگیں گے۔';
  }

  @override
  String get vQueueEmpty => 'کوئی انتظار میں نہیں۔ ابھی آ جائیں!';

  @override
  String vMyWait(int pos, int minutes) {
    return 'لائن میں آپ کا نمبر $pos ہے۔ تقریباً $minutes منٹ۔';
  }

  @override
  String get vNotInQueue => 'آپ لائن میں نہیں ہیں۔ کہیں \"لائن میں لگا دو\"۔';

  @override
  String vStamps(int stamps, int free) {
    return 'آپ کے $stamps سٹیمپ اور $free مفت کٹنگ ہیں۔';
  }

  @override
  String vSales(int count, String amount) {
    return 'آج اب تک: $count گاہک، $amount۔';
  }

  @override
  String vTeam(int present, int busy, int free, int away) {
    return 'دکان میں $present: $busy مصروف، $free فارغ، $away وقفے پر۔';
  }

  @override
  String vPending(int count) {
    return 'ان باکس میں $count درخواستیں آپ کی منظوری کی منتظر ہیں۔';
  }

  @override
  String vOpening(String screen) {
    return '$screen کھول رہے ہیں۔';
  }

  @override
  String get vLanguageDone => 'زبان بدل دی گئی۔';

  @override
  String get vSayYesNo => 'محفوظ کرنے کے لیے \"ہاں\" کہیں، ورنہ \"نہیں\"۔';

  @override
  String get vNoSpeech => 'اس فون پر آواز دستیاب نہیں۔ نیچے لکھ کر بتائیں۔';

  @override
  String get vYouCanSay => 'آپ یہ کہہ سکتے ہیں:';

  @override
  String get vHeard => 'میں نے سنا';

  @override
  String get vNoBooking => 'آپ کی کوئی آنے والی بکنگ نہیں۔';

  @override
  String vCancelLine(String time) {
    return '$time والی بکنگ منسوخ کریں';
  }

  @override
  String get vJoinLine => 'آج کی لائن میں نام لکھیں';

  @override
  String vWalkInLine(String name) {
    return 'نیا گاہک: $name';
  }

  @override
  String vAdvanceLine(String amount) {
    return 'مالک سے $amount ایڈوانس کی درخواست';
  }

  @override
  String get vCheckInLine => 'ابھی میری حاضری لگا دیں';

  @override
  String get vCheckOutLine => 'آج کی چھٹی لگا دیں';

  @override
  String get vBreakOnLine => 'میرا وقفہ شروع کریں';

  @override
  String get vBreakOffLine => 'میرا وقفہ ختم کریں';

  @override
  String get vSignOutLine => 'ایپ سے سائن آؤٹ کریں';

  @override
  String get vNeedName => 'گاہک کا نام بھی بتائیں۔';

  @override
  String get vNeedAmount => 'رقم بھی بتائیں، جیسے \"پانچ سو\"۔';

  @override
  String get vAskMic => 'بول کر پوچھیں';

  @override
  String get vTalk => 'استرا سے بات کریں';

  @override
  String get navInsights => 'رپورٹ';

  @override
  String get pToday => 'آج';

  @override
  String get pWeek => '7 دن';

  @override
  String get pMonth => 'اس مہینے';

  @override
  String get p30 => '30 دن';

  @override
  String get iSales => 'سیل';

  @override
  String get iBills => 'بل';

  @override
  String get iAvgBill => 'اوسط بل';

  @override
  String get iProfit => 'خرچے کے بعد';

  @override
  String get iExpenses => 'خرچے';

  @override
  String get iTips => 'ٹپ';

  @override
  String get iClients => 'گاہک';

  @override
  String iServices(int count) {
    return 'کی گئی سروسز ($count)';
  }

  @override
  String iTimes(int count) {
    return '$count بار';
  }

  @override
  String get iMethods => 'ادائیگی کیسے ہوئی';

  @override
  String get iBarbers => 'باربر';

  @override
  String iBarberLine(int clients, String sales, String avg) {
    return '$clients گاہک · $sales · اوسط $avg';
  }

  @override
  String iTopService(String name) {
    return 'سب سے زیادہ: $name';
  }

  @override
  String get iBusyHours => 'رش کے اوقات (سیل)';

  @override
  String get iBusyDays => 'مصروف دن (سیل)';

  @override
  String iNewCustomers(int count) {
    return 'نئے گاہک ($count)';
  }

  @override
  String iTotalCustomers(int count) {
    return 'کل $count گاہک رجسٹرڈ ہیں';
  }

  @override
  String get iNoNew => 'اس عرصے میں کوئی نیا گاہک نہیں۔';

  @override
  String get iCopy => 'فہرست کاپی کریں';

  @override
  String get iCopied => 'کاپی ہو گئی۔ واٹس ایپ یا شیٹ میں پیسٹ کریں۔';

  @override
  String get srcApp => 'ایپ سے رجسٹر ہوا';

  @override
  String get srcCounter => 'کاؤنٹر پر شامل کیا';

  @override
  String get srcWhatsapp => 'واٹس ایپ سے آیا';

  @override
  String get iCustomers => 'گاہک';

  @override
  String iNewVsReturning(int total, int returning, int fresh) {
    return '$total گاہک: $returning دوبارہ آئے، $fresh پہلی بار';
  }

  @override
  String get iTopCustomers => 'سب سے اچھے گاہک';

  @override
  String iVisitsSpend(int visits, String spend) {
    return '$spend · کل $visits بار آئے';
  }

  @override
  String get iMissing => '30 دن سے نہ آنے والے مستقل گاہک';

  @override
  String iLastSeen(int days) {
    return 'آخری بار $days دن پہلے آئے';
  }

  @override
  String get iBookings => 'بکنگ اور لائن';

  @override
  String get iAppBookings => 'ایپ سے بکنگ';

  @override
  String get iWalkIns => 'بغیر بکنگ آئے';

  @override
  String get iNoShows => 'بکنگ کر کے نہیں آئے';

  @override
  String get iCancelled => 'منسوخ';

  @override
  String get iAvgWait => 'لائن میں اوسط انتظار';

  @override
  String iMinutes(int m) {
    return '$m منٹ';
  }

  @override
  String get iDiscounts => 'رعایت اور مفت کٹنگ';

  @override
  String get iDiscountGiven => 'دی گئی رعایت';

  @override
  String iFreeCuts(int count) {
    return 'مفت کٹنگ ($count)';
  }

  @override
  String get iMembership => 'ممبرشپ میں شامل';

  @override
  String iVoided(int count) {
    return 'حذف شدہ بل ($count)';
  }

  @override
  String get iRatings => 'ریٹنگ';

  @override
  String iRatingLine(String avg, int count) {
    return '$count ریٹنگز سے $avg ★';
  }

  @override
  String get iNewToday => 'نئے گاہک';

  @override
  String get liveFloor => 'لائیو فلور: کرسیاں اور لائن';

  @override
  String get iEmpty => 'اس عرصے میں ابھی کوئی سیل نہیں۔';

  @override
  String get brandSubtitle => 'باربر کمپنی';

  @override
  String get boByOwner => 'مالک نے کیا';

  @override
  String boActingAs(String name, String role) {
    return '$name ($role) کی جگہ کام';
  }

  @override
  String get boBackToOwner => 'مالک پر واپس';

  @override
  String get boRoleCustomer => 'گاہک';

  @override
  String get boRoleBarber => 'باربر';

  @override
  String get boRolePartner => 'پارٹنر';

  @override
  String get boRoleOwner => 'مالک';

  @override
  String get boTitle => 'بیک آفس';

  @override
  String get boSubtitle =>
      'کسی کی جگہ کام، فیچرز آن یا آف، آواز کے جملے، برانڈ، تھیم اور الفاظ';

  @override
  String get boActAs => 'کسی کی جگہ کام کریں';

  @override
  String get boActAsHelp =>
      'ایپ بالکل ویسے کھولیں جیسے وہ دیکھتے ہیں اور ان کی جگہ کوئی بھی کام کریں۔ ان کے نام محفوظ ہو گا اور لکھا جائے گا کہ مالک نے کیا۔';

  @override
  String get boSearchCustomer => 'نام یا فون سے گاہک تلاش کریں';

  @override
  String get boFeatures => 'فیچرز آن یا آف';

  @override
  String get boFeaturesHelp =>
      'جس فیچر کی ضرورت نہیں اسے بند کریں۔ وہ ان کی سکرین سے ہٹ جائے گا۔';

  @override
  String get boVoice => '\"آپ یہ کہہ سکتے ہیں\" جملے';

  @override
  String get boVoiceHelp =>
      'مائیک کے نیچے دکھنے والے جملے انگلش اور اردو میں شامل کریں۔ ہٹانے کے لیے × دبائیں۔';

  @override
  String get boAddPhrase => 'جملہ شامل کریں';

  @override
  String get boOnlyMine => 'صرف میرے جملے دکھائیں';

  @override
  String get boBrand => 'برانڈ';

  @override
  String get boChangeLogo => 'لوگو بدلیں';

  @override
  String get boRemoveLogo => 'لوگو ہٹائیں';

  @override
  String get boBrandName => 'برانڈ کا نام';

  @override
  String get boTagline => 'ٹیگ لائن';

  @override
  String get boUnderName => 'نام کے نیچے کی لائن';

  @override
  String get boTheme => 'تھیم کے رنگ';

  @override
  String get themeBrass => 'کوئلہ اور پیتل';

  @override
  String get themeRoyal => 'نیلا اور سنہرا';

  @override
  String get themeEmerald => 'زمرد';

  @override
  String get themeCrimson => 'سرخ مٹی';

  @override
  String get themeIvory => 'ہلکا کریم';

  @override
  String get boTexts => 'عنوانات اور الفاظ';

  @override
  String get boTextsHelp =>
      'کوئی بھی عنوان یا تفصیل انگلش اور اردو میں بدلیں۔ خالی چھوڑیں تو اصل الفاظ رہیں گے۔';

  @override
  String get boSearchTexts => 'سب الفاظ میں تلاش کریں';

  @override
  String get boEnglish => 'انگلش';

  @override
  String get boUrdu => 'اردو';

  @override
  String get boReset => 'اصل پر واپس';

  @override
  String get boBraces =>
      'گھنگریالے بریکٹ والے الفاظ ویسے ہی رہنے دیں، ایپ انہیں خود بھرتی ہے۔';

  @override
  String get boMain => 'اہم عنوانات';

  @override
  String get iWebBookings => 'ویب سائٹ سے بکنگ';

  @override
  String get srcWeb => 'ویب سائٹ سے رجسٹر ہوا';

  @override
  String get webStaffTitle => 'براہ کرم فون ایپ استعمال کریں';

  @override
  String get webStaffBody =>
      'ویب پورٹل گاہکوں اور مالک کے لیے ہے۔ باربر اور پارٹنر استرا فون ایپ سے کام کرتے ہیں۔';

  @override
  String get downloadAndroid => 'اینڈرائیڈ ایپ ڈاؤن لوڈ کریں';

  @override
  String get webPortalNote => 'باربر اور پارٹنر فون ایپ پر سائن ان کرتے ہیں۔';

  @override
  String get myProfile => 'میری پروفائل';

  @override
  String get myProfileSub => 'آپ کا نام، تصویر، ای میل اور رات کی رپورٹ';

  @override
  String get emailLabel => 'ای میل';

  @override
  String get emailHint => 'name@gmail.com';

  @override
  String get emailInvalid => 'براہ کرم ای میل ایڈریس چیک کریں';

  @override
  String get aboutMe => 'آپ کے بارے میں (اختیاری)';

  @override
  String get dailyReportTitle => 'رات کی رپورٹ ای میل';

  @override
  String get dailyReportSub => 'ہر رات 11 بجے: آج، پچھلے 7 دن اور یہ مہینہ';

  @override
  String get sendReportNow => 'آج کی رپورٹ ابھی بھیجیں';

  @override
  String get reportSent => 'رپورٹ آپ کی ای میل پر بھیج دی گئی';

  @override
  String get siteProfile => 'ویب سائٹ پروفائل';

  @override
  String get siteProfileSub =>
      'ویب سائٹ پر دکان کی تفصیل، لنکس، آفر اور تصاویر';

  @override
  String get siteAboutEn => 'دکان کے بارے میں (انگریزی)';

  @override
  String get siteAboutUr => 'دکان کے بارے میں (اردو)';

  @override
  String get siteAddress => 'پتہ';

  @override
  String get siteDirections => 'ہم تک کیسے پہنچیں';

  @override
  String get siteMaps => 'گوگل میپس لنک';

  @override
  String get sitePhone => 'کال کے لیے فون';

  @override
  String get siteWhatsapp => 'واٹس ایپ نمبر';

  @override
  String get siteInstagram => 'انسٹاگرام لنک';

  @override
  String get siteTiktok => 'ٹک ٹاک لنک';

  @override
  String get siteFacebook => 'فیس بک لنک';

  @override
  String get siteGoogleReview => 'گوگل ریویو لنک';

  @override
  String get siteOfferEn => 'ویب سائٹ پر آفر (انگریزی)';

  @override
  String get siteOfferUr => 'ویب سائٹ پر آفر (اردو)';

  @override
  String get siteGallery => 'ویب سائٹ کی تصاویر';

  @override
  String get siteGalleryEmpty =>
      'ابھی کوئی تصویر نہیں۔ اصل تصاویر لگنے تک ویب سائٹ پر استرا کا ڈیزائن دکھایا جائے گا۔';

  @override
  String get addPhoto => 'تصویر شامل کریں';

  @override
  String get siteSection => 'دکان';

  @override
  String get siteLinks => 'رابطہ اور لنکس';

  @override
  String get siteOffer => 'آفر';

  @override
  String codeSentSms(String phone) {
    return 'ہم نے $phone پر ایس ایم ایس کے ذریعے 6 ہندسوں کا کوڈ بھیجا ہے۔';
  }

  @override
  String codeSentEmail(String email) {
    return 'کوڈ آپ کی ای میل $email پر بھیج دیا گیا ہے۔';
  }

  @override
  String get sendCodeByEmail =>
      'ایس ایم ایس نہیں آیا؟ کوڈ میری ای میل پر بھیجیں';

  @override
  String get resendCode => 'نیا کوڈ بھیجیں';

  @override
  String get crTitle => 'کنٹرول روم';

  @override
  String get crSubtitle =>
      'قیمتیں، اوقات، آفرز، پیغامات، ایکسل، تبدیلیوں کا ریکارڈ';

  @override
  String get servicesPrices => 'سروسز اور قیمتیں';

  @override
  String get servicesPricesSub =>
      'سروس شامل کریں، بدلیں یا چھپائیں۔ ویب سائٹ خود اپ ڈیٹ ہو جاتی ہے۔';

  @override
  String get addService => 'سروس شامل کریں';

  @override
  String get serviceNameEn => 'نام (انگریزی)';

  @override
  String get serviceNameUr => 'نام (اردو)';

  @override
  String get priceRs => 'قیمت (روپے)';

  @override
  String get minutesLabel => 'منٹ';

  @override
  String get shownToCustomers => 'گاہکوں کو دکھائیں';

  @override
  String get hiddenLabel => 'چھپی ہوئی';

  @override
  String get hoursLimits => 'اوقات، چھٹیاں اور حدیں';

  @override
  String get hoursLimitsSub =>
      'کھلنے کے اوقات، عید اور چھٹیاں، پارٹنر کی حدیں، اسٹیمپ، ایڈوانس';

  @override
  String get opensAt => 'کھلنے کا وقت';

  @override
  String get closesAt => 'بند ہونے کا وقت';

  @override
  String get holidaysTitle => 'بند دن';

  @override
  String get holidaysHint => 'ان دنوں بکنگ نہیں ہو گی۔';

  @override
  String get addClosedDay => 'بند دن شامل کریں';

  @override
  String get noClosedDays => 'کوئی بند دن نہیں';

  @override
  String get limitsTitle => 'حدیں اور اصول';

  @override
  String get limitPartnerDiscount => 'پارٹنر رعایت کی حد (روپے)';

  @override
  String get limitPartnerAdvance => 'پارٹنر ایڈوانس کی حد (روپے)';

  @override
  String get limitPartnerPurchase => 'پارٹنر خریداری کی حد (روپے)';

  @override
  String get limitCashAlert => 'کیش فرق الرٹ (روپے)';

  @override
  String get limitStamps => 'مفت کٹ کے لیے وزٹس';

  @override
  String get limitCancelHours => 'منسوخی کی مہلت (گھنٹے پہلے)';

  @override
  String get limitReferral => 'ریفرل انعام (روپے)';

  @override
  String get limitDeposit => 'نو شو ایڈوانس (روپے)';

  @override
  String get limitNoShows => 'ایڈوانس سے پہلے چھوٹی بکنگز';

  @override
  String get limitChairs => 'کرسیاں';

  @override
  String get offersTitle => 'آفر کوڈز';

  @override
  String get offersSub => 'بکنگ کرتے وقت گاہک کے لیے رعایتی کوڈ';

  @override
  String get newOffer => 'نیا آفر کوڈ';

  @override
  String get offerCode => 'کوڈ';

  @override
  String get offerName => 'نام، مثلاً عید آفر';

  @override
  String get percentOff => '% رعایت';

  @override
  String get rupeesOff => 'روپے رعایت';

  @override
  String get offerValue => 'کتنی';

  @override
  String get offerEnds => 'ختم';

  @override
  String get noEndDate => 'کوئی آخری تاریخ نہیں';

  @override
  String get maxUses => 'زیادہ سے زیادہ استعمال (0 = کوئی حد نہیں)';

  @override
  String get activeLabel => 'چالو';

  @override
  String get offerCodeField => 'آفر کوڈ (اختیاری)';

  @override
  String get applyCode => 'لگائیں';

  @override
  String get campaignTitle => 'پیغام بھیجیں';

  @override
  String get campaignSub =>
      'گاہکوں کے گروپ کو ایک پیغام، مہینے میں 2 پروموشن کی حد کے اندر';

  @override
  String get audienceLapsed => 'کافی دن سے نہیں آئے';

  @override
  String get audienceAll => 'تمام گاہک';

  @override
  String get audienceMembers => 'ممبرز';

  @override
  String get audienceNew => 'نئے گاہک';

  @override
  String get daysLabel => 'دن';

  @override
  String get messageTitle => 'عنوان';

  @override
  String get messageBody => 'پیغام';

  @override
  String get alsoSms => 'جن کے پاس ایپ نہیں انہیں شاپ فون سے ایس ایم ایس بھی';

  @override
  String get sendNow => 'ابھی بھیجیں';

  @override
  String get exportTitle => 'ایکسل ایکسپورٹ';

  @override
  String get exportSub => 'سیلز، گاہک، بکنگز، اخراجات اور حاضری اسپریڈشیٹ میں';

  @override
  String get exportSales => 'سیلز';

  @override
  String get exportCustomers => 'گاہک';

  @override
  String get exportBookings => 'بکنگز';

  @override
  String get exportExpenses => 'اخراجات';

  @override
  String get exportAttendance => 'حاضری';

  @override
  String get dateRange => 'تاریخیں';

  @override
  String get downloadFile => 'ڈاؤن لوڈ';

  @override
  String get exportCopied =>
      'کاپی ہو گیا۔ ایکسل فائل ڈاؤن لوڈ کرنے کے لیے کمپیوٹر پر ویب پورٹل کھولیں۔';

  @override
  String get auditTitle => 'تبدیلیوں کا ریکارڈ';

  @override
  String get auditSub => 'کس نے کون سی سیٹنگ کب بدلی';

  @override
  String get auditEmpty => 'ابھی کوئی تبدیلی نہیں';

  @override
  String get addToCalendar => 'گوگل کیلنڈر میں شامل کریں';

  @override
  String get shopClosedDay => 'اس دن دکان بند ہے';

  @override
  String offerUses(int uses) {
    return '$uses بار استعمال';
  }

  @override
  String campaignDone(int sent, int matched, int skipped, int none) {
    return '$matched میں سے $sent کو بھیجا گیا۔ $skipped کو اسپام سے بچاؤ کے اصولوں نے روکا، $none کے پاس ایپ یا فون نہیں۔';
  }
}
