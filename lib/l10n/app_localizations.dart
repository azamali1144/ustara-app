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
  /// **'Edit pay'**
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

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get subtotal;

  /// No description provided for @freeCut.
  ///
  /// In en, this message translates to:
  /// **'Free cut'**
  String get freeCut;

  /// No description provided for @freeCutNotYet.
  ///
  /// In en, this message translates to:
  /// **'No free cut yet'**
  String get freeCutNotYet;

  /// No description provided for @stampsToFreeCut.
  ///
  /// In en, this message translates to:
  /// **'{stamps} of {target} stamps · {left} more visits to a free cut'**
  String stampsToFreeCut(int stamps, int target, int left);

  /// No description provided for @depositPaidLine.
  ///
  /// In en, this message translates to:
  /// **'Advance already paid'**
  String get depositPaidLine;

  /// No description provided for @transactionId.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID (last digits)'**
  String get transactionId;

  /// No description provided for @cardSlipNumber.
  ///
  /// In en, this message translates to:
  /// **'Card slip number'**
  String get cardSlipNumber;

  /// No description provided for @paymentRefHelp.
  ///
  /// In en, this message translates to:
  /// **'Check the payment arrived on the shop\'s phone before tapping Take payment.'**
  String get paymentRefHelp;

  /// No description provided for @howJazzCash.
  ///
  /// In en, this message translates to:
  /// **'Customer sends the money from their JazzCash app to:'**
  String get howJazzCash;

  /// No description provided for @howEasypaisa.
  ///
  /// In en, this message translates to:
  /// **'Customer sends the money from their Easypaisa app to:'**
  String get howEasypaisa;

  /// No description provided for @howRaast.
  ///
  /// In en, this message translates to:
  /// **'Customer opens any bank app, chooses Raast, and sends to this Raast ID. It arrives in seconds, free.'**
  String get howRaast;

  /// No description provided for @howCard.
  ///
  /// In en, this message translates to:
  /// **'Swipe or tap the card on the card machine, then enter the slip number.'**
  String get howCard;

  /// No description provided for @noAccountSet.
  ///
  /// In en, this message translates to:
  /// **'The owner has not added this account yet (Owner > Me > Payment accounts).'**
  String get noAccountSet;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account title (name on the account)'**
  String get accountTitle;

  /// No description provided for @raastId.
  ///
  /// In en, this message translates to:
  /// **'Raast ID (mobile number linked to the bank account)'**
  String get raastId;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get bankName;

  /// No description provided for @cardMachine.
  ///
  /// In en, this message translates to:
  /// **'Card machine (bank)'**
  String get cardMachine;

  /// No description provided for @paymentAccounts.
  ///
  /// In en, this message translates to:
  /// **'Payment accounts'**
  String get paymentAccounts;

  /// No description provided for @paymentAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'JazzCash, Easypaisa, Raast and card details shown at the counter'**
  String get paymentAccountsHint;

  /// No description provided for @waitingInQueue.
  ///
  /// In en, this message translates to:
  /// **'Waiting in queue'**
  String get waitingInQueue;

  /// No description provided for @rejectWhy.
  ///
  /// In en, this message translates to:
  /// **'Why are you saying no?'**
  String get rejectWhy;

  /// No description provided for @rejectNoBudget.
  ///
  /// In en, this message translates to:
  /// **'Not in budget this month'**
  String get rejectNoBudget;

  /// No description provided for @rejectTooMuch.
  ///
  /// In en, this message translates to:
  /// **'Amount is too high'**
  String get rejectTooMuch;

  /// No description provided for @rejectTalkFirst.
  ///
  /// In en, this message translates to:
  /// **'Talk to me first'**
  String get rejectTalkFirst;

  /// No description provided for @rejectNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now, ask later'**
  String get rejectNotNow;

  /// No description provided for @doorCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Door camera check (today)'**
  String get doorCheckTitle;

  /// No description provided for @doorCheckExplain.
  ///
  /// In en, this message translates to:
  /// **'The door camera counts everyone who walks in. We compare it with paid bills to spot customers who were served but not billed.'**
  String get doorCheckExplain;

  /// No description provided for @doorWalkedIn.
  ///
  /// In en, this message translates to:
  /// **'People who walked in'**
  String get doorWalkedIn;

  /// No description provided for @doorPaid.
  ///
  /// In en, this message translates to:
  /// **'Customers who paid'**
  String get doorPaid;

  /// No description provided for @doorInShop.
  ///
  /// In en, this message translates to:
  /// **'In a chair or waiting now'**
  String get doorInShop;

  /// No description provided for @doorCompanions.
  ///
  /// In en, this message translates to:
  /// **'Friends or kids with them (about 15%)'**
  String get doorCompanions;

  /// No description provided for @doorUnexplained.
  ///
  /// In en, this message translates to:
  /// **'Not explained'**
  String get doorUnexplained;

  /// No description provided for @doorOk.
  ///
  /// In en, this message translates to:
  /// **'Everything adds up.'**
  String get doorOk;

  /// No description provided for @doorWarn.
  ///
  /// In en, this message translates to:
  /// **'{n} people are not explained. Check the camera recording and today\'s bills.'**
  String doorWarn(int n);

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting {m} min'**
  String waitingFor(int m);

  /// No description provided for @nobodyTookYet.
  ///
  /// In en, this message translates to:
  /// **'no barber has taken them'**
  String get nobodyTookYet;

  /// No description provided for @payRuleNow.
  ///
  /// In en, this message translates to:
  /// **'Salary + commission'**
  String get payRuleNow;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get choosePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile picture'**
  String get changePhoto;

  /// No description provided for @navTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get navTeam;

  /// No description provided for @teamInNow.
  ///
  /// In en, this message translates to:
  /// **'At the shop now'**
  String get teamInNow;

  /// No description provided for @teamWaitingTime.
  ///
  /// In en, this message translates to:
  /// **'Free time waiting for customers'**
  String get teamWaitingTime;

  /// No description provided for @teamExplain.
  ///
  /// In en, this message translates to:
  /// **'Arrival and leaving are recorded automatically from each person\'s phone (first and last use of the app at the shop), even if they forget to tap I\'m in. Tap a person to see everything they did today.'**
  String get teamExplain;

  /// No description provided for @allActivity.
  ///
  /// In en, this message translates to:
  /// **'Everything that happened today'**
  String get allActivity;

  /// No description provided for @noActivityYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet today.'**
  String get noActivityYet;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String minutesShort(int m);

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String hoursMinutes(int h, int m);

  /// No description provided for @statusNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not in yet'**
  String get statusNotIn;

  /// No description provided for @statusLeft.
  ///
  /// In en, this message translates to:
  /// **'Left at {time}'**
  String statusLeft(String time);

  /// No description provided for @statusWithClient.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String statusWithClient(String name);

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for customers'**
  String get statusWaiting;

  /// No description provided for @arrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrived;

  /// No description provided for @late.
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get late;

  /// No description provided for @lateNote.
  ///
  /// In en, this message translates to:
  /// **'Came more than 15 minutes after opening.'**
  String get lateNote;

  /// No description provided for @atShop.
  ///
  /// In en, this message translates to:
  /// **'At shop'**
  String get atShop;

  /// No description provided for @withClients.
  ///
  /// In en, this message translates to:
  /// **'With clients'**
  String get withClients;

  /// No description provided for @waitingForCustomers.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingForCustomers;

  /// No description provided for @clients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clients;

  /// No description provided for @avgPerClient.
  ///
  /// In en, this message translates to:
  /// **'Per client'**
  String get avgPerClient;

  /// No description provided for @actCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Arrived (tapped I\'m in)'**
  String get actCheckIn;

  /// No description provided for @actCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Left for the day'**
  String get actCheckOut;

  /// No description provided for @actBreakStart.
  ///
  /// In en, this message translates to:
  /// **'Started a break'**
  String get actBreakStart;

  /// No description provided for @actBreakEnd.
  ///
  /// In en, this message translates to:
  /// **'Back from break'**
  String get actBreakEnd;

  /// No description provided for @actClientStart.
  ///
  /// In en, this message translates to:
  /// **'Started {name}: {work}'**
  String actClientStart(String name, String work);

  /// No description provided for @actWaited.
  ///
  /// In en, this message translates to:
  /// **'customer waited {m} min'**
  String actWaited(int m);

  /// No description provided for @actClientDone.
  ///
  /// In en, this message translates to:
  /// **'Finished {name}: {work}'**
  String actClientDone(String name, String work);

  /// No description provided for @actPayment.
  ///
  /// In en, this message translates to:
  /// **'Took {amount} from {name} {method}'**
  String actPayment(String amount, String name, String method);

  /// No description provided for @actWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Added walk-in {name}'**
  String actWalkIn(String name);

  /// No description provided for @actNoShow.
  ///
  /// In en, this message translates to:
  /// **'{name} did not come'**
  String actNoShow(String name);

  /// No description provided for @actCancel.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled'**
  String actCancel(String name);

  /// No description provided for @actMove.
  ///
  /// In en, this message translates to:
  /// **'Moved {name} to {barber}'**
  String actMove(String name, String barber);

  /// No description provided for @actVoid.
  ///
  /// In en, this message translates to:
  /// **'Deleted bill of {name} {amount}: {reason}'**
  String actVoid(String name, String amount, String reason);

  /// No description provided for @actLowStock.
  ///
  /// In en, this message translates to:
  /// **'Reported low stock: {item}'**
  String actLowStock(String item);

  /// No description provided for @actLeave.
  ///
  /// In en, this message translates to:
  /// **'Asked for leave: {when}'**
  String actLeave(String when);

  /// No description provided for @actAdvance.
  ///
  /// In en, this message translates to:
  /// **'Asked for an advance of {amount}'**
  String actAdvance(String amount);

  /// No description provided for @actExpense.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}: {note}'**
  String actExpense(String amount, String note);

  /// No description provided for @actCashOpen.
  ///
  /// In en, this message translates to:
  /// **'Opened the cash drawer with {amount}'**
  String actCashOpen(String amount);

  /// No description provided for @actCashClose.
  ///
  /// In en, this message translates to:
  /// **'Closed the day, counted {amount}'**
  String actCashClose(String amount);

  /// No description provided for @forBarber.
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String forBarber(String name);

  /// No description provided for @navInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// No description provided for @attendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s attendance'**
  String get attendanceToday;

  /// No description provided for @notCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not marked in yet'**
  String get notCheckedIn;

  /// No description provided for @inSince.
  ///
  /// In en, this message translates to:
  /// **'At the shop since {time}'**
  String inSince(String time);

  /// No description provided for @leftAt.
  ///
  /// In en, this message translates to:
  /// **'Left at {time}'**
  String leftAt(String time);

  /// No description provided for @imIn.
  ///
  /// In en, this message translates to:
  /// **'I\'m in'**
  String get imIn;

  /// No description provided for @imLeaving.
  ///
  /// In en, this message translates to:
  /// **'I\'m leaving for today'**
  String get imLeaving;

  /// No description provided for @attendanceAuto.
  ///
  /// In en, this message translates to:
  /// **'Your attendance is also recorded automatically when you use the app at the shop. You can also say \'main aa gaya\' to the mic.'**
  String get attendanceAuto;

  /// No description provided for @reviewHelperExplain.
  ///
  /// In en, this message translates to:
  /// **'Reviews customers leave in the app appear here. Tap one, or paste a Google or Facebook review, and the AI drafts a polite reply you can copy.'**
  String get reviewHelperExplain;

  /// No description provided for @customerReviews.
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get customerReviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get noReviewsYet;

  /// No description provided for @vCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Welcome! You are marked in at {time}.'**
  String vCheckedIn(String time);

  /// No description provided for @vCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Marked out at {time}. Allah hafiz!'**
  String vCheckedOut(String time);

  /// No description provided for @vBreakOn.
  ///
  /// In en, this message translates to:
  /// **'Break started. Say \"break over\" when you are back.'**
  String get vBreakOn;

  /// No description provided for @vBreakOff.
  ///
  /// In en, this message translates to:
  /// **'Welcome back. You are free for the next client.'**
  String get vBreakOff;

  /// No description provided for @vQueue.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting. A new walk-in waits about {minutes} minutes.'**
  String vQueue(int count, int minutes);

  /// No description provided for @vQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody is waiting. Come now!'**
  String get vQueueEmpty;

  /// No description provided for @vMyWait.
  ///
  /// In en, this message translates to:
  /// **'You are number {pos} in the line. About {minutes} minutes.'**
  String vMyWait(int pos, int minutes);

  /// No description provided for @vNotInQueue.
  ///
  /// In en, this message translates to:
  /// **'You are not in the line. Say \"join the line\".'**
  String get vNotInQueue;

  /// No description provided for @vStamps.
  ///
  /// In en, this message translates to:
  /// **'You have {stamps} stamps and {free} free cuts.'**
  String vStamps(int stamps, int free);

  /// No description provided for @vSales.
  ///
  /// In en, this message translates to:
  /// **'Today so far: {count} clients, {amount}.'**
  String vSales(int count, String amount);

  /// No description provided for @vTeam.
  ///
  /// In en, this message translates to:
  /// **'{present} in the shop: {busy} busy, {free} free, {away} on break.'**
  String vTeam(int present, int busy, int free, int away);

  /// No description provided for @vPending.
  ///
  /// In en, this message translates to:
  /// **'{count} requests are waiting for you in the Inbox.'**
  String vPending(int count);

  /// No description provided for @vOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening {screen}.'**
  String vOpening(String screen);

  /// No description provided for @vLanguageDone.
  ///
  /// In en, this message translates to:
  /// **'Language changed.'**
  String get vLanguageDone;

  /// No description provided for @vSayYesNo.
  ///
  /// In en, this message translates to:
  /// **'Say \"yes\" to save or \"no\" to cancel.'**
  String get vSayYesNo;

  /// No description provided for @vNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Voice is not available on this phone. Please type below.'**
  String get vNoSpeech;

  /// No description provided for @vYouCanSay.
  ///
  /// In en, this message translates to:
  /// **'You can say:'**
  String get vYouCanSay;

  /// No description provided for @vHeard.
  ///
  /// In en, this message translates to:
  /// **'I heard'**
  String get vHeard;

  /// No description provided for @vNoBooking.
  ///
  /// In en, this message translates to:
  /// **'You have no upcoming booking.'**
  String get vNoBooking;

  /// No description provided for @vCancelLine.
  ///
  /// In en, this message translates to:
  /// **'Cancel your booking at {time}'**
  String vCancelLine(String time);

  /// No description provided for @vJoinLine.
  ///
  /// In en, this message translates to:
  /// **'Join today\'s line'**
  String get vJoinLine;

  /// No description provided for @vWalkInLine.
  ///
  /// In en, this message translates to:
  /// **'New walk-in: {name}'**
  String vWalkInLine(String name);

  /// No description provided for @vAdvanceLine.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner for an advance of {amount}'**
  String vAdvanceLine(String amount);

  /// No description provided for @vCheckInLine.
  ///
  /// In en, this message translates to:
  /// **'Mark me in now'**
  String get vCheckInLine;

  /// No description provided for @vCheckOutLine.
  ///
  /// In en, this message translates to:
  /// **'Mark me out for today'**
  String get vCheckOutLine;

  /// No description provided for @vBreakOnLine.
  ///
  /// In en, this message translates to:
  /// **'Start my break'**
  String get vBreakOnLine;

  /// No description provided for @vBreakOffLine.
  ///
  /// In en, this message translates to:
  /// **'End my break'**
  String get vBreakOffLine;

  /// No description provided for @vSignOutLine.
  ///
  /// In en, this message translates to:
  /// **'Sign out of the app'**
  String get vSignOutLine;

  /// No description provided for @vNeedName.
  ///
  /// In en, this message translates to:
  /// **'Say the customer\'s name too.'**
  String get vNeedName;

  /// No description provided for @vNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Say the amount too, for example \"500\".'**
  String get vNeedAmount;

  /// No description provided for @vAskMic.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice'**
  String get vAskMic;

  /// No description provided for @vTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk to USTARA'**
  String get vTalk;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @pToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get pToday;

  /// No description provided for @pWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get pWeek;

  /// No description provided for @pMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get pMonth;

  /// No description provided for @p30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get p30;

  /// No description provided for @iSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get iSales;

  /// No description provided for @iBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get iBills;

  /// No description provided for @iAvgBill.
  ///
  /// In en, this message translates to:
  /// **'Average bill'**
  String get iAvgBill;

  /// No description provided for @iProfit.
  ///
  /// In en, this message translates to:
  /// **'After expenses'**
  String get iProfit;

  /// No description provided for @iExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get iExpenses;

  /// No description provided for @iTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get iTips;

  /// No description provided for @iClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get iClients;

  /// No description provided for @iServices.
  ///
  /// In en, this message translates to:
  /// **'Services done ({count})'**
  String iServices(int count);

  /// No description provided for @iTimes.
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String iTimes(int count);

  /// No description provided for @iMethods.
  ///
  /// In en, this message translates to:
  /// **'How customers paid'**
  String get iMethods;

  /// No description provided for @iBarbers.
  ///
  /// In en, this message translates to:
  /// **'Barbers'**
  String get iBarbers;

  /// No description provided for @iBarberLine.
  ///
  /// In en, this message translates to:
  /// **'{clients} clients · {sales} · average {avg}'**
  String iBarberLine(int clients, String sales, String avg);

  /// No description provided for @iTopService.
  ///
  /// In en, this message translates to:
  /// **'Most done: {name}'**
  String iTopService(String name);

  /// No description provided for @iBusyHours.
  ///
  /// In en, this message translates to:
  /// **'Busy hours (sales)'**
  String get iBusyHours;

  /// No description provided for @iBusyDays.
  ///
  /// In en, this message translates to:
  /// **'Busy days (sales)'**
  String get iBusyDays;

  /// No description provided for @iNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'New customers ({count})'**
  String iNewCustomers(int count);

  /// No description provided for @iTotalCustomers.
  ///
  /// In en, this message translates to:
  /// **'{count} customers registered in total'**
  String iTotalCustomers(int count);

  /// No description provided for @iNoNew.
  ///
  /// In en, this message translates to:
  /// **'No new customers in this period.'**
  String get iNoNew;

  /// No description provided for @iCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy list'**
  String get iCopy;

  /// No description provided for @iCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it in WhatsApp or a sheet.'**
  String get iCopied;

  /// No description provided for @srcApp.
  ///
  /// In en, this message translates to:
  /// **'Signed up in the app'**
  String get srcApp;

  /// No description provided for @srcCounter.
  ///
  /// In en, this message translates to:
  /// **'Added at the counter'**
  String get srcCounter;

  /// No description provided for @srcWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Came through WhatsApp'**
  String get srcWhatsapp;

  /// No description provided for @iCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get iCustomers;

  /// No description provided for @iNewVsReturning.
  ///
  /// In en, this message translates to:
  /// **'{total} clients: {returning} came back, {fresh} first visit'**
  String iNewVsReturning(int total, int returning, int fresh);

  /// No description provided for @iTopCustomers.
  ///
  /// In en, this message translates to:
  /// **'Top customers'**
  String get iTopCustomers;

  /// No description provided for @iVisitsSpend.
  ///
  /// In en, this message translates to:
  /// **'{spend} · {visits} visits in all'**
  String iVisitsSpend(int visits, String spend);

  /// No description provided for @iMissing.
  ///
  /// In en, this message translates to:
  /// **'Regulars not seen for 30+ days'**
  String get iMissing;

  /// No description provided for @iLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last visit {days} days ago'**
  String iLastSeen(int days);

  /// No description provided for @iBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings and queue'**
  String get iBookings;

  /// No description provided for @iAppBookings.
  ///
  /// In en, this message translates to:
  /// **'Booked in the app'**
  String get iAppBookings;

  /// No description provided for @iWalkIns.
  ///
  /// In en, this message translates to:
  /// **'Walk-ins'**
  String get iWalkIns;

  /// No description provided for @iNoShows.
  ///
  /// In en, this message translates to:
  /// **'No-shows'**
  String get iNoShows;

  /// No description provided for @iCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get iCancelled;

  /// No description provided for @iAvgWait.
  ///
  /// In en, this message translates to:
  /// **'Average wait in the queue'**
  String get iAvgWait;

  /// No description provided for @iMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String iMinutes(int m);

  /// No description provided for @iDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Discounts and free cuts'**
  String get iDiscounts;

  /// No description provided for @iDiscountGiven.
  ///
  /// In en, this message translates to:
  /// **'Discounts given'**
  String get iDiscountGiven;

  /// No description provided for @iFreeCuts.
  ///
  /// In en, this message translates to:
  /// **'Free cuts ({count})'**
  String iFreeCuts(int count);

  /// No description provided for @iMembership.
  ///
  /// In en, this message translates to:
  /// **'Covered by memberships'**
  String get iMembership;

  /// No description provided for @iVoided.
  ///
  /// In en, this message translates to:
  /// **'Deleted bills ({count})'**
  String iVoided(int count);

  /// No description provided for @iRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get iRatings;

  /// No description provided for @iRatingLine.
  ///
  /// In en, this message translates to:
  /// **'{avg} ★ from {count} ratings'**
  String iRatingLine(String avg, int count);

  /// No description provided for @iNewToday.
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get iNewToday;

  /// No description provided for @liveFloor.
  ///
  /// In en, this message translates to:
  /// **'Live floor: chairs and queue'**
  String get liveFloor;

  /// No description provided for @iEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period yet.'**
  String get iEmpty;

  /// No description provided for @brandSubtitle.
  ///
  /// In en, this message translates to:
  /// **'BARBER CO.'**
  String get brandSubtitle;

  /// No description provided for @boByOwner.
  ///
  /// In en, this message translates to:
  /// **'by owner'**
  String get boByOwner;

  /// No description provided for @boActingAs.
  ///
  /// In en, this message translates to:
  /// **'Working as {name} ({role})'**
  String boActingAs(String name, String role);

  /// No description provided for @boBackToOwner.
  ///
  /// In en, this message translates to:
  /// **'Back to owner'**
  String get boBackToOwner;

  /// No description provided for @boRoleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get boRoleCustomer;

  /// No description provided for @boRoleBarber.
  ///
  /// In en, this message translates to:
  /// **'Barber'**
  String get boRoleBarber;

  /// No description provided for @boRolePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get boRolePartner;

  /// No description provided for @boRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get boRoleOwner;

  /// No description provided for @boTitle.
  ///
  /// In en, this message translates to:
  /// **'Backoffice'**
  String get boTitle;

  /// No description provided for @boSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Act for anyone, turn features on or off, voice phrases, brand, theme and texts'**
  String get boSubtitle;

  /// No description provided for @boActAs.
  ///
  /// In en, this message translates to:
  /// **'Act as someone'**
  String get boActAs;

  /// No description provided for @boActAsHelp.
  ///
  /// In en, this message translates to:
  /// **'Open the app exactly as they see it and do anything for them. It is saved for them and marked as done by you.'**
  String get boActAsHelp;

  /// No description provided for @boSearchCustomer.
  ///
  /// In en, this message translates to:
  /// **'Search customer by name or phone'**
  String get boSearchCustomer;

  /// No description provided for @boFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features on or off'**
  String get boFeatures;

  /// No description provided for @boFeaturesHelp.
  ///
  /// In en, this message translates to:
  /// **'Turn off what a mode does not need. It disappears from their screens.'**
  String get boFeaturesHelp;

  /// No description provided for @boVoice.
  ///
  /// In en, this message translates to:
  /// **'\"You can say\" phrases'**
  String get boVoice;

  /// No description provided for @boVoiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Add phrases people see under the mic, in English and Urdu. Tap × to remove one.'**
  String get boVoiceHelp;

  /// No description provided for @boAddPhrase.
  ///
  /// In en, this message translates to:
  /// **'Add a phrase'**
  String get boAddPhrase;

  /// No description provided for @boOnlyMine.
  ///
  /// In en, this message translates to:
  /// **'Show only my phrases'**
  String get boOnlyMine;

  /// No description provided for @boBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get boBrand;

  /// No description provided for @boChangeLogo.
  ///
  /// In en, this message translates to:
  /// **'Change logo'**
  String get boChangeLogo;

  /// No description provided for @boRemoveLogo.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get boRemoveLogo;

  /// No description provided for @boBrandName.
  ///
  /// In en, this message translates to:
  /// **'Brand name'**
  String get boBrandName;

  /// No description provided for @boTagline.
  ///
  /// In en, this message translates to:
  /// **'Tagline'**
  String get boTagline;

  /// No description provided for @boUnderName.
  ///
  /// In en, this message translates to:
  /// **'Line under the name'**
  String get boUnderName;

  /// No description provided for @boTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme colours'**
  String get boTheme;

  /// No description provided for @themeBrass.
  ///
  /// In en, this message translates to:
  /// **'Charcoal and brass'**
  String get themeBrass;

  /// No description provided for @themeRoyal.
  ///
  /// In en, this message translates to:
  /// **'Navy and gold'**
  String get themeRoyal;

  /// No description provided for @themeEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get themeEmerald;

  /// No description provided for @themeCrimson.
  ///
  /// In en, this message translates to:
  /// **'Clay red'**
  String get themeCrimson;

  /// No description provided for @themeIvory.
  ///
  /// In en, this message translates to:
  /// **'Light ivory'**
  String get themeIvory;

  /// No description provided for @boTexts.
  ///
  /// In en, this message translates to:
  /// **'Headings and texts'**
  String get boTexts;

  /// No description provided for @boTextsHelp.
  ///
  /// In en, this message translates to:
  /// **'Change any heading or description in English and Urdu. Leave a box empty to keep the built-in text.'**
  String get boTextsHelp;

  /// No description provided for @boSearchTexts.
  ///
  /// In en, this message translates to:
  /// **'Search all texts'**
  String get boSearchTexts;

  /// No description provided for @boEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get boEnglish;

  /// No description provided for @boUrdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get boUrdu;

  /// No description provided for @boReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get boReset;

  /// No description provided for @boBraces.
  ///
  /// In en, this message translates to:
  /// **'Keep words in curly brackets as they are: the app fills them in.'**
  String get boBraces;

  /// No description provided for @boMain.
  ///
  /// In en, this message translates to:
  /// **'Main headings'**
  String get boMain;

  /// No description provided for @iWebBookings.
  ///
  /// In en, this message translates to:
  /// **'Website bookings'**
  String get iWebBookings;

  /// No description provided for @srcWeb.
  ///
  /// In en, this message translates to:
  /// **'Signed up on the website'**
  String get srcWeb;

  /// No description provided for @webStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Please use the phone app'**
  String get webStaffTitle;

  /// No description provided for @webStaffBody.
  ///
  /// In en, this message translates to:
  /// **'The web portal is for customers and the owner. Barbers and the partner work from the USTARA phone app.'**
  String get webStaffBody;

  /// No description provided for @downloadAndroid.
  ///
  /// In en, this message translates to:
  /// **'Download the Android app'**
  String get downloadAndroid;

  /// No description provided for @webPortalNote.
  ///
  /// In en, this message translates to:
  /// **'Barbers and the partner sign in on the phone app.'**
  String get webPortalNote;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @myProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Your name, photo, email and the nightly report'**
  String get myProfileSub;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@gmail.com'**
  String get emailHint;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please check the email address'**
  String get emailInvalid;

  /// No description provided for @aboutMe.
  ///
  /// In en, this message translates to:
  /// **'About you (optional)'**
  String get aboutMe;

  /// No description provided for @dailyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Nightly report email'**
  String get dailyReportTitle;

  /// No description provided for @dailyReportSub.
  ///
  /// In en, this message translates to:
  /// **'Every night at 11 pm: today, the last 7 days and this month'**
  String get dailyReportSub;

  /// No description provided for @sendReportNow.
  ///
  /// In en, this message translates to:
  /// **'Send today\'s report now'**
  String get sendReportNow;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent to your email'**
  String get reportSent;

  /// No description provided for @siteProfile.
  ///
  /// In en, this message translates to:
  /// **'Website profile'**
  String get siteProfile;

  /// No description provided for @siteProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Shop details, links, offer and photos on the website'**
  String get siteProfileSub;

  /// No description provided for @siteAboutEn.
  ///
  /// In en, this message translates to:
  /// **'About the shop (English)'**
  String get siteAboutEn;

  /// No description provided for @siteAboutUr.
  ///
  /// In en, this message translates to:
  /// **'About the shop (Urdu)'**
  String get siteAboutUr;

  /// No description provided for @siteAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get siteAddress;

  /// No description provided for @siteDirections.
  ///
  /// In en, this message translates to:
  /// **'How to find us'**
  String get siteDirections;

  /// No description provided for @siteMaps.
  ///
  /// In en, this message translates to:
  /// **'Google Maps link'**
  String get siteMaps;

  /// No description provided for @sitePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone for calls'**
  String get sitePhone;

  /// No description provided for @siteWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get siteWhatsapp;

  /// No description provided for @siteInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram link'**
  String get siteInstagram;

  /// No description provided for @siteTiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok link'**
  String get siteTiktok;

  /// No description provided for @siteFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook link'**
  String get siteFacebook;

  /// No description provided for @siteGoogleReview.
  ///
  /// In en, this message translates to:
  /// **'Google review link'**
  String get siteGoogleReview;

  /// No description provided for @siteOfferEn.
  ///
  /// In en, this message translates to:
  /// **'Offer on the website (English)'**
  String get siteOfferEn;

  /// No description provided for @siteOfferUr.
  ///
  /// In en, this message translates to:
  /// **'Offer on the website (Urdu)'**
  String get siteOfferUr;

  /// No description provided for @siteGallery.
  ///
  /// In en, this message translates to:
  /// **'Website photos'**
  String get siteGallery;

  /// No description provided for @siteGalleryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos yet. The website shows USTARA artwork until you add real photos.'**
  String get siteGalleryEmpty;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @siteSection.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get siteSection;

  /// No description provided for @siteLinks.
  ///
  /// In en, this message translates to:
  /// **'Contact and links'**
  String get siteLinks;

  /// No description provided for @siteOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get siteOffer;

  /// No description provided for @codeSentSms.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code by SMS to {phone}.'**
  String codeSentSms(String phone);

  /// No description provided for @codeSentEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent the code to your email {email}.'**
  String codeSentEmail(String email);

  /// No description provided for @sendCodeByEmail.
  ///
  /// In en, this message translates to:
  /// **'No SMS? Send the code to my email'**
  String get sendCodeByEmail;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @crTitle.
  ///
  /// In en, this message translates to:
  /// **'Control room'**
  String get crTitle;

  /// No description provided for @crSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prices, hours, offers, messages, Excel export, change log'**
  String get crSubtitle;

  /// No description provided for @servicesPrices.
  ///
  /// In en, this message translates to:
  /// **'Services and prices'**
  String get servicesPrices;

  /// No description provided for @servicesPricesSub.
  ///
  /// In en, this message translates to:
  /// **'Add, change or hide a service. The website updates by itself.'**
  String get servicesPricesSub;

  /// No description provided for @addService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get addService;

  /// No description provided for @serviceNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get serviceNameEn;

  /// No description provided for @serviceNameUr.
  ///
  /// In en, this message translates to:
  /// **'Name (Urdu)'**
  String get serviceNameUr;

  /// No description provided for @priceRs.
  ///
  /// In en, this message translates to:
  /// **'Price (Rs)'**
  String get priceRs;

  /// No description provided for @minutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutesLabel;

  /// No description provided for @shownToCustomers.
  ///
  /// In en, this message translates to:
  /// **'Shown to customers'**
  String get shownToCustomers;

  /// No description provided for @hiddenLabel.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenLabel;

  /// No description provided for @hoursLimits.
  ///
  /// In en, this message translates to:
  /// **'Hours, holidays and limits'**
  String get hoursLimits;

  /// No description provided for @hoursLimitsSub.
  ///
  /// In en, this message translates to:
  /// **'Opening hours, Eid and holiday closures, partner limits, stamps, deposit'**
  String get hoursLimitsSub;

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at'**
  String get opensAt;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes at'**
  String get closesAt;

  /// No description provided for @holidaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Closed days'**
  String get holidaysTitle;

  /// No description provided for @holidaysHint.
  ///
  /// In en, this message translates to:
  /// **'Bookings are blocked on these days.'**
  String get holidaysHint;

  /// No description provided for @addClosedDay.
  ///
  /// In en, this message translates to:
  /// **'Add closed day'**
  String get addClosedDay;

  /// No description provided for @noClosedDays.
  ///
  /// In en, this message translates to:
  /// **'No closed days'**
  String get noClosedDays;

  /// No description provided for @limitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Limits and rules'**
  String get limitsTitle;

  /// No description provided for @limitPartnerDiscount.
  ///
  /// In en, this message translates to:
  /// **'Partner discount limit (Rs)'**
  String get limitPartnerDiscount;

  /// No description provided for @limitPartnerAdvance.
  ///
  /// In en, this message translates to:
  /// **'Partner advance limit (Rs)'**
  String get limitPartnerAdvance;

  /// No description provided for @limitPartnerPurchase.
  ///
  /// In en, this message translates to:
  /// **'Partner purchase limit (Rs)'**
  String get limitPartnerPurchase;

  /// No description provided for @limitCashAlert.
  ///
  /// In en, this message translates to:
  /// **'Cash difference alert (Rs)'**
  String get limitCashAlert;

  /// No description provided for @limitStamps.
  ///
  /// In en, this message translates to:
  /// **'Visits for a free cut'**
  String get limitStamps;

  /// No description provided for @limitCancelHours.
  ///
  /// In en, this message translates to:
  /// **'Cancel up to (hours before)'**
  String get limitCancelHours;

  /// No description provided for @limitReferral.
  ///
  /// In en, this message translates to:
  /// **'Referral reward (Rs)'**
  String get limitReferral;

  /// No description provided for @limitDeposit.
  ///
  /// In en, this message translates to:
  /// **'No-show deposit (Rs)'**
  String get limitDeposit;

  /// No description provided for @limitNoShows.
  ///
  /// In en, this message translates to:
  /// **'Missed bookings before a deposit'**
  String get limitNoShows;

  /// No description provided for @limitChairs.
  ///
  /// In en, this message translates to:
  /// **'Chairs'**
  String get limitChairs;

  /// No description provided for @offersTitle.
  ///
  /// In en, this message translates to:
  /// **'Offer codes'**
  String get offersTitle;

  /// No description provided for @offersSub.
  ///
  /// In en, this message translates to:
  /// **'Discount codes customers type when booking'**
  String get offersSub;

  /// No description provided for @newOffer.
  ///
  /// In en, this message translates to:
  /// **'New offer code'**
  String get newOffer;

  /// No description provided for @offerCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get offerCode;

  /// No description provided for @offerName.
  ///
  /// In en, this message translates to:
  /// **'Name, e.g. Eid offer'**
  String get offerName;

  /// No description provided for @percentOff.
  ///
  /// In en, this message translates to:
  /// **'% off'**
  String get percentOff;

  /// No description provided for @rupeesOff.
  ///
  /// In en, this message translates to:
  /// **'Rs off'**
  String get rupeesOff;

  /// No description provided for @offerValue.
  ///
  /// In en, this message translates to:
  /// **'How much'**
  String get offerValue;

  /// No description provided for @offerEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get offerEnds;

  /// No description provided for @noEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get noEndDate;

  /// No description provided for @maxUses.
  ///
  /// In en, this message translates to:
  /// **'Max uses (0 = no limit)'**
  String get maxUses;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get activeLabel;

  /// No description provided for @offerCodeField.
  ///
  /// In en, this message translates to:
  /// **'Offer code (optional)'**
  String get offerCodeField;

  /// No description provided for @applyCode.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyCode;

  /// No description provided for @campaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a message'**
  String get campaignTitle;

  /// No description provided for @campaignSub.
  ///
  /// In en, this message translates to:
  /// **'One message to a group of customers, within the 2-a-month promotion limit'**
  String get campaignSub;

  /// No description provided for @audienceLapsed.
  ///
  /// In en, this message translates to:
  /// **'Not seen lately'**
  String get audienceLapsed;

  /// No description provided for @audienceAll.
  ///
  /// In en, this message translates to:
  /// **'All customers'**
  String get audienceAll;

  /// No description provided for @audienceMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get audienceMembers;

  /// No description provided for @audienceNew.
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get audienceNew;

  /// No description provided for @daysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysLabel;

  /// No description provided for @messageTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get messageTitle;

  /// No description provided for @messageBody.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageBody;

  /// No description provided for @alsoSms.
  ///
  /// In en, this message translates to:
  /// **'Also by SMS from the shop phone to people without the app'**
  String get alsoSms;

  /// No description provided for @sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Excel export'**
  String get exportTitle;

  /// No description provided for @exportSub.
  ///
  /// In en, this message translates to:
  /// **'Sales, customers, bookings, expenses and attendance as a spreadsheet'**
  String get exportSub;

  /// No description provided for @exportSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get exportSales;

  /// No description provided for @exportCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get exportCustomers;

  /// No description provided for @exportBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get exportBookings;

  /// No description provided for @exportExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get exportExpenses;

  /// No description provided for @exportAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get exportAttendance;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dateRange;

  /// No description provided for @downloadFile.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadFile;

  /// No description provided for @exportCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Open the web portal on a computer to download Excel files.'**
  String get exportCopied;

  /// No description provided for @auditTitle.
  ///
  /// In en, this message translates to:
  /// **'Change log'**
  String get auditTitle;

  /// No description provided for @auditSub.
  ///
  /// In en, this message translates to:
  /// **'Who changed which setting, and when'**
  String get auditSub;

  /// No description provided for @auditEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes yet'**
  String get auditEmpty;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to Google Calendar'**
  String get addToCalendar;

  /// No description provided for @shopClosedDay.
  ///
  /// In en, this message translates to:
  /// **'The shop is closed this day'**
  String get shopClosedDay;

  /// No description provided for @offerUses.
  ///
  /// In en, this message translates to:
  /// **'{uses} used'**
  String offerUses(int uses);

  /// No description provided for @campaignDone.
  ///
  /// In en, this message translates to:
  /// **'Sent to {sent} of {matched}. {skipped} held back by the no-spam rules, {none} have no app or phone.'**
  String campaignDone(int sent, int matched, int skipped, int none);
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
