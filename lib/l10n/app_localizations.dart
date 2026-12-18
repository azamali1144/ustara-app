import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'USTARA'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Sharp. Every time.'**
  String get tagline;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get enterCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get verify;

  /// No description provided for @demoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: sample data, nothing is saved online'**
  String get demoMode;

  /// No description provided for @tryAs.
  ///
  /// In en, this message translates to:
  /// **'Try the app as'**
  String get tryAs;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// No description provided for @roleBarber.
  ///
  /// In en, this message translates to:
  /// **'Barber'**
  String get roleBarber;

  /// No description provided for @rolePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get rolePartner;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleAdmin;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get navBook;

  /// No description provided for @navQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get navQueue;

  /// No description provided for @navRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get navRewards;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @navFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get navFloor;

  /// No description provided for @navCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get navCounter;

  /// No description provided for @navCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get navCash;

  /// No description provided for @navApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get navApprovals;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// No description provided for @bookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get bookAgain;

  /// No description provided for @bookAgainHint.
  ///
  /// In en, this message translates to:
  /// **'{services} with {barber}'**
  String bookAgainHint(String services, String barber);

  /// No description provided for @nextFreeSlot.
  ///
  /// In en, this message translates to:
  /// **'Next free slot: {time}'**
  String nextFreeSlot(String time);

  /// No description provided for @noPastVisits.
  ///
  /// In en, this message translates to:
  /// **'Book your first visit'**
  String get noPastVisits;

  /// No description provided for @liveWait.
  ///
  /// In en, this message translates to:
  /// **'Live wait time'**
  String get liveWait;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutes(int n);

  /// No description provided for @joinQueue.
  ///
  /// In en, this message translates to:
  /// **'Join the queue'**
  String get joinQueue;

  /// No description provided for @inQueue.
  ///
  /// In en, this message translates to:
  /// **'You are number {n} in the queue'**
  String inQueue(int n);

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @chooseServices.
  ///
  /// In en, this message translates to:
  /// **'1. Choose services'**
  String get chooseServices;

  /// No description provided for @chooseBarber.
  ///
  /// In en, this message translates to:
  /// **'2. Choose barber'**
  String get chooseBarber;

  /// No description provided for @anyBarber.
  ///
  /// In en, this message translates to:
  /// **'Any barber, fastest'**
  String get anyBarber;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'3. Choose time'**
  String get chooseTime;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @noSlots.
  ///
  /// In en, this message translates to:
  /// **'No free slots this day'**
  String get noSlots;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booked for {time}'**
  String bookingConfirmed(String time);

  /// No description provided for @forFamily.
  ///
  /// In en, this message translates to:
  /// **'Booking for a family member (optional)'**
  String get forFamily;

  /// No description provided for @stampCard.
  ///
  /// In en, this message translates to:
  /// **'Stamp card'**
  String get stampCard;

  /// No description provided for @stampsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} more visits to a free cut'**
  String stampsLeft(int n);

  /// No description provided for @freeCutsReady.
  ///
  /// In en, this message translates to:
  /// **'{n} free cut ready'**
  String freeCutsReady(int n);

  /// No description provided for @visits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @rateVisit.
  ///
  /// In en, this message translates to:
  /// **'How was your visit?'**
  String get rateVisit;

  /// No description provided for @rateLowPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sorry. Tell us what went wrong; it goes straight to the owner.'**
  String get rateLowPrompt;

  /// No description provided for @rateHighPrompt.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Would you leave us a Google review?'**
  String get rateHighPrompt;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @promotions.
  ///
  /// In en, this message translates to:
  /// **'Offers and promotions (max 2 a month)'**
  String get promotions;

  /// No description provided for @bookingMessages.
  ///
  /// In en, this message translates to:
  /// **'Booking messages and receipts are always on'**
  String get bookingMessages;

  /// No description provided for @helpWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Help on WhatsApp'**
  String get helpWhatsApp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @myClients.
  ///
  /// In en, this message translates to:
  /// **'My clients today'**
  String get myClients;

  /// No description provided for @nextClient.
  ///
  /// In en, this message translates to:
  /// **'Next client'**
  String get nextClient;

  /// No description provided for @inChair.
  ///
  /// In en, this message translates to:
  /// **'In chair'**
  String get inChair;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @noClients.
  ///
  /// In en, this message translates to:
  /// **'No clients waiting'**
  String get noClients;

  /// No description provided for @holdToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap and speak'**
  String get holdToSpeak;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening… tap to stop'**
  String get listening;

  /// No description provided for @orType.
  ///
  /// In en, this message translates to:
  /// **'Or type what you would say'**
  String get orType;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this?'**
  String get confirmTitle;

  /// No description provided for @notUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Sorry, I did not understand. Please try again.'**
  String get notUnderstood;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @todayEarnings.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayEarnings;

  /// No description provided for @weekEarnings.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekEarnings;

  /// No description provided for @monthEarnings.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get monthEarnings;

  /// No description provided for @cuts.
  ///
  /// In en, this message translates to:
  /// **'Cuts'**
  String get cuts;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @onBreak.
  ///
  /// In en, this message translates to:
  /// **'On break'**
  String get onBreak;

  /// No description provided for @backToWork.
  ///
  /// In en, this message translates to:
  /// **'Back to work'**
  String get backToWork;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @chair.
  ///
  /// In en, this message translates to:
  /// **'Chair {n}'**
  String chair(int n);

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @busyLeft.
  ///
  /// In en, this message translates to:
  /// **'Busy, {n} min left'**
  String busyLeft(int n);

  /// No description provided for @walkIn.
  ///
  /// In en, this message translates to:
  /// **'Add walk-in'**
  String get walkIn;

  /// No description provided for @noShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get noShow;

  /// No description provided for @moveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get moveTo;

  /// No description provided for @openBills.
  ///
  /// In en, this message translates to:
  /// **'Ready to bill'**
  String get openBills;

  /// No description provided for @takePayment.
  ///
  /// In en, this message translates to:
  /// **'Take payment'**
  String get takePayment;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount (Rs)'**
  String get discount;

  /// No description provided for @discountReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for discount'**
  String get discountReason;

  /// No description provided for @useFreeCut.
  ///
  /// In en, this message translates to:
  /// **'Use free cut from stamp card'**
  String get useFreeCut;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentMethod;

  /// No description provided for @todaysBills.
  ///
  /// In en, this message translates to:
  /// **'Today\'s bills'**
  String get todaysBills;

  /// No description provided for @deleteBill.
  ///
  /// In en, this message translates to:
  /// **'Delete bill'**
  String get deleteBill;

  /// No description provided for @openingCash.
  ///
  /// In en, this message translates to:
  /// **'Opening cash'**
  String get openingCash;

  /// No description provided for @openDrawer.
  ///
  /// In en, this message translates to:
  /// **'Open drawer'**
  String get openDrawer;

  /// No description provided for @expectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected in drawer'**
  String get expectedCash;

  /// No description provided for @countedCash.
  ///
  /// In en, this message translates to:
  /// **'Cash counted'**
  String get countedCash;

  /// No description provided for @closeDrawer.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get closeDrawer;

  /// No description provided for @difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get difference;

  /// No description provided for @drawerClosed.
  ///
  /// In en, this message translates to:
  /// **'Day closed by {name}'**
  String drawerClosed(String name);

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @chairsBusy.
  ///
  /// In en, this message translates to:
  /// **'Chairs busy'**
  String get chairsBusy;

  /// No description provided for @cashInDrawer.
  ///
  /// In en, this message translates to:
  /// **'Cash in drawer'**
  String get cashInDrawer;

  /// No description provided for @newCustomers.
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get newCustomers;

  /// No description provided for @waitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get waitingForYou;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @nothingPending.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get nothingPending;

  /// No description provided for @noAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts'**
  String get noAlerts;

  /// No description provided for @dailySummary.
  ///
  /// In en, this message translates to:
  /// **'Today so far'**
  String get dailySummary;

  /// No description provided for @byBarber.
  ///
  /// In en, this message translates to:
  /// **'By barber'**
  String get byBarber;

  /// No description provided for @byPayment.
  ///
  /// In en, this message translates to:
  /// **'By payment'**
  String get byPayment;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to the owner'**
  String get requestSent;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @queueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Queue is empty'**
  String get queueEmpty;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @freeCutsLabel.
  ///
  /// In en, this message translates to:
  /// **'Free cuts'**
  String get freeCutsLabel;

  /// No description provided for @staff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get staff;

  /// No description provided for @inviteStaff.
  ///
  /// In en, this message translates to:
  /// **'Add staff member'**
  String get inviteStaff;

  /// No description provided for @inviteHint.
  ///
  /// In en, this message translates to:
  /// **'They get access when they sign in with this phone number.'**
  String get inviteHint;

  /// No description provided for @staffAdded.
  ///
  /// In en, this message translates to:
  /// **'Staff member added'**
  String get staffAdded;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @tierMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get tierMember;

  /// No description provided for @tierRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get tierRegular;

  /// No description provided for @tierGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get tierGold;

  /// No description provided for @tierBrass.
  ///
  /// In en, this message translates to:
  /// **'Brass'**
  String get tierBrass;

  /// No description provided for @yourTier.
  ///
  /// In en, this message translates to:
  /// **'Your level'**
  String get yourTier;

  /// No description provided for @visitsToTier.
  ///
  /// In en, this message translates to:
  /// **'{n} more visits to the next level'**
  String visitsToTier(int n);

  /// No description provided for @topTier.
  ///
  /// In en, this message translates to:
  /// **'You are at the top level. Thank you!'**
  String get topTier;

  /// No description provided for @perkStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamp card: 10th cut free'**
  String get perkStamp;

  /// No description provided for @perkPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority slots when booking'**
  String get perkPriority;

  /// No description provided for @perkTowel.
  ///
  /// In en, this message translates to:
  /// **'Free hot towel every visit'**
  String get perkTowel;

  /// No description provided for @perkBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday shave on us'**
  String get perkBirthday;

  /// No description provided for @referFriend.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get referFriend;

  /// No description provided for @referHint.
  ///
  /// In en, this message translates to:
  /// **'You both get {amount} off. Share your code:'**
  String referHint(String amount);

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'Have a friend\'s code?'**
  String get haveCode;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @creditReady.
  ///
  /// In en, this message translates to:
  /// **'{amount} credit on your next visit'**
  String creditReady(String amount);

  /// No description provided for @navStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @stockLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get stockLow;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @reorderAt.
  ///
  /// In en, this message translates to:
  /// **'Reorder at'**
  String get reorderAt;

  /// No description provided for @expensesToday.
  ///
  /// In en, this message translates to:
  /// **'Expenses today'**
  String get expensesToday;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount (Rs)'**
  String get amount;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for owner'**
  String get pending;

  /// No description provided for @whatsappChats.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp chats for you'**
  String get whatsappChats;

  /// No description provided for @markHandled.
  ///
  /// In en, this message translates to:
  /// **'Handled'**
  String get markHandled;

  /// No description provided for @payroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll this month'**
  String get payroll;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @commission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get commission;

  /// No description provided for @advances.
  ///
  /// In en, this message translates to:
  /// **'Advances'**
  String get advances;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get net;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get markPaid;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @editPay.
  ///
  /// In en, this message translates to:
  /// **'Pay rule'**
  String get editPay;

  /// No description provided for @commissionPercent.
  ///
  /// In en, this message translates to:
  /// **'Commission %'**
  String get commissionPercent;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @reviewHelper.
  ///
  /// In en, this message translates to:
  /// **'Review reply helper'**
  String get reviewHelper;

  /// No description provided for @pasteReview.
  ///
  /// In en, this message translates to:
  /// **'Paste a customer review'**
  String get pasteReview;

  /// No description provided for @draftReply.
  ///
  /// In en, this message translates to:
  /// **'Draft a reply'**
  String get draftReply;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @requestAdvance.
  ///
  /// In en, this message translates to:
  /// **'Request an advance'**
  String get requestAdvance;

  /// No description provided for @openTv.
  ///
  /// In en, this message translates to:
  /// **'Open shop TV screen'**
  String get openTv;

  /// No description provided for @tvWait.
  ///
  /// In en, this message translates to:
  /// **'Wait now'**
  String get tvWait;

  /// No description provided for @tvScan.
  ///
  /// In en, this message translates to:
  /// **'Scan to book or join the queue'**
  String get tvScan;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @membership.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get membership;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String perMonth(String amount);

  /// No description provided for @planCuts.
  ///
  /// In en, this message translates to:
  /// **'{n} cuts a month and unlimited beard trims'**
  String planCuts(int n);

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @membershipRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested. Pay at the counter to start it.'**
  String get membershipRequested;

  /// No description provided for @membershipActive.
  ///
  /// In en, this message translates to:
  /// **'{n} cuts left this month, until {date}'**
  String membershipActive(int n, String date);

  /// No description provided for @membershipRequests.
  ///
  /// In en, this message translates to:
  /// **'Membership requests'**
  String get membershipRequests;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Paid, start it'**
  String get activate;

  /// No description provided for @depositDue.
  ///
  /// In en, this message translates to:
  /// **'Deposit {amount} needed to hold this booking'**
  String depositDue(String amount);

  /// No description provided for @depositNote.
  ///
  /// In en, this message translates to:
  /// **'Because of missed bookings, send the deposit on JazzCash or Easypaisa. It comes off your bill.'**
  String get depositNote;

  /// No description provided for @depositsToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deposits to confirm'**
  String get depositsToConfirm;

  /// No description provided for @depositReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get depositReceived;

  /// No description provided for @depositPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Deposit paid'**
  String get depositPaidLabel;

  /// No description provided for @packages.
  ///
  /// In en, this message translates to:
  /// **'Groom and event packages'**
  String get packages;

  /// No description provided for @requestQuote.
  ///
  /// In en, this message translates to:
  /// **'Request a quote'**
  String get requestQuote;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @packageRequests.
  ///
  /// In en, this message translates to:
  /// **'Package requests'**
  String get packageRequests;

  /// No description provided for @quoteSent.
  ///
  /// In en, this message translates to:
  /// **'Quote: {amount}'**
  String quoteSent(String amount);

  /// No description provided for @sendQuote.
  ///
  /// In en, this message translates to:
  /// **'Send quote'**
  String get sendQuote;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @statusRequested.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a quote'**
  String get statusRequested;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @askShop.
  ///
  /// In en, this message translates to:
  /// **'Ask the shop'**
  String get askShop;

  /// No description provided for @askHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Which barber has the most repeat customers?'**
  String get askHint;

  /// No description provided for @ask.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get ask;

  /// No description provided for @cameIn.
  ///
  /// In en, this message translates to:
  /// **'Came in (door camera)'**
  String get cameIn;

  /// No description provided for @footfallGap.
  ///
  /// In en, this message translates to:
  /// **'{n} more people came in than were billed. Worth checking the cameras.'**
  String footfallGap(int n);

  /// No description provided for @branches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branches;

  /// No description provided for @addBranch.
  ///
  /// In en, this message translates to:
  /// **'Add branch'**
  String get addBranch;

  /// No description provided for @allBranches.
  ///
  /// In en, this message translates to:
  /// **'All branches today'**
  String get allBranches;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payCash;

  /// No description provided for @payJazzCash.
  ///
  /// In en, this message translates to:
  /// **'JazzCash'**
  String get payJazzCash;

  /// No description provided for @payEasypaisa.
  ///
  /// In en, this message translates to:
  /// **'Easypaisa'**
  String get payEasypaisa;

  /// No description provided for @payRaast.
  ///
  /// In en, this message translates to:
  /// **'Raast'**
  String get payRaast;

  /// No description provided for @payCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get payCard;

  /// No description provided for @perPerson.
  ///
  /// In en, this message translates to:
  /// **'{price} / person'**
  String perPerson(String price);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'ur':
      return L10nUr();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
