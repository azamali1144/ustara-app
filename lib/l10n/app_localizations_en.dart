// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'USTARA';

  @override
  String get tagline => 'Sharp. Every time.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get yourName => 'Your name';

  @override
  String get sendCode => 'Send code';

  @override
  String get enterCode => 'Enter the 6-digit code';

  @override
  String get verify => 'Continue';

  @override
  String get demoMode => 'Demo mode: sample data, nothing is saved online';

  @override
  String get tryAs => 'Try the app as';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get roleBarber => 'Barber';

  @override
  String get rolePartner => 'Partner';

  @override
  String get roleAdmin => 'Owner';

  @override
  String get navHome => 'Home';

  @override
  String get navBook => 'Book';

  @override
  String get navQueue => 'Queue';

  @override
  String get navRewards => 'Rewards';

  @override
  String get navProfile => 'Profile';

  @override
  String get navToday => 'Today';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get navMe => 'Me';

  @override
  String get navFloor => 'Floor';

  @override
  String get navCounter => 'Counter';

  @override
  String get navCash => 'Cash';

  @override
  String get navApprovals => 'Approvals';

  @override
  String get navAlerts => 'Alerts';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get bookAgain => 'Book again';

  @override
  String bookAgainHint(String services, String barber) {
    return '$services with $barber';
  }

  @override
  String nextFreeSlot(String time) {
    return 'Next free slot: $time';
  }

  @override
  String get noPastVisits => 'Book your first visit';

  @override
  String get liveWait => 'Live wait time';

  @override
  String minutes(int n) {
    return '$n min';
  }

  @override
  String get joinQueue => 'Join the queue';

  @override
  String inQueue(int n) {
    return 'You are number $n in the queue';
  }

  @override
  String get upcoming => 'Upcoming';

  @override
  String get cancel => 'Cancel';

  @override
  String get chooseServices => '1. Choose services';

  @override
  String get chooseBarber => '2. Choose barber';

  @override
  String get anyBarber => 'Any barber, fastest';

  @override
  String get chooseTime => '3. Choose time';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get noSlots => 'No free slots this day';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String bookingConfirmed(String time) {
    return 'Booked for $time';
  }

  @override
  String get forFamily => 'Booking for a family member (optional)';

  @override
  String get stampCard => 'Stamp card';

  @override
  String stampsLeft(int n) {
    return '$n more visits to a free cut';
  }

  @override
  String freeCutsReady(int n) {
    return '$n free cut ready';
  }

  @override
  String get visits => 'Visits';

  @override
  String get history => 'History';

  @override
  String get receipt => 'Receipt';

  @override
  String get rateVisit => 'How was your visit?';

  @override
  String get rateLowPrompt =>
      'Sorry. Tell us what went wrong; it goes straight to the owner.';

  @override
  String get rateHighPrompt => 'Thank you! Would you leave us a Google review?';

  @override
  String get send => 'Send';

  @override
  String get language => 'Language';

  @override
  String get promotions => 'Offers and promotions (max 2 a month)';

  @override
  String get bookingMessages => 'Booking messages and receipts are always on';

  @override
  String get helpWhatsApp => 'Help on WhatsApp';

  @override
  String get signOut => 'Sign out';

  @override
  String get myClients => 'My clients today';

  @override
  String get nextClient => 'Next client';

  @override
  String get inChair => 'In chair';

  @override
  String get done => 'Done';

  @override
  String get noClients => 'No clients waiting';

  @override
  String get holdToSpeak => 'Tap and speak';

  @override
  String get listening => 'Listening… tap to stop';

  @override
  String get orType => 'Or type what you would say';

  @override
  String get confirmTitle => 'Save this?';

  @override
  String get notUnderstood => 'Sorry, I did not understand. Please try again.';

  @override
  String get saved => 'Saved';

  @override
  String get todayEarnings => 'Today';

  @override
  String get weekEarnings => 'This week';

  @override
  String get monthEarnings => 'This month';

  @override
  String get cuts => 'Cuts';

  @override
  String get tips => 'Tips';

  @override
  String get onBreak => 'On break';

  @override
  String get backToWork => 'Back to work';

  @override
  String get rating => 'Rating';

  @override
  String chair(int n) {
    return 'Chair $n';
  }

  @override
  String get free => 'Free';

  @override
  String busyLeft(int n) {
    return 'Busy, $n min left';
  }

  @override
  String get walkIn => 'Add walk-in';

  @override
  String get noShow => 'No-show';

  @override
  String get moveTo => 'Move to';

  @override
  String get openBills => 'Ready to bill';

  @override
  String get takePayment => 'Take payment';

  @override
  String get discount => 'Discount (Rs)';

  @override
  String get discountReason => 'Reason for discount';

  @override
  String get useFreeCut => 'Use free cut from stamp card';

  @override
  String get total => 'Total';

  @override
  String get paymentMethod => 'Payment';

  @override
  String get todaysBills => 'Today\'s bills';

  @override
  String get deleteBill => 'Delete bill';

  @override
  String get openingCash => 'Opening cash';

  @override
  String get openDrawer => 'Open drawer';

  @override
  String get expectedCash => 'Expected in drawer';

  @override
  String get countedCash => 'Cash counted';

  @override
  String get closeDrawer => 'Close the day';

  @override
  String get difference => 'Difference';

  @override
  String drawerClosed(String name) {
    return 'Day closed by $name';
  }

  @override
  String get sales => 'Sales';

  @override
  String get chairsBusy => 'Chairs busy';

  @override
  String get cashInDrawer => 'Cash in drawer';

  @override
  String get newCustomers => 'New customers';

  @override
  String get waitingForYou => 'Waiting for you';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get nothingPending => 'Nothing waiting';

  @override
  String get noAlerts => 'No alerts';

  @override
  String get dailySummary => 'Today so far';

  @override
  String get byBarber => 'By barber';

  @override
  String get byPayment => 'By payment';

  @override
  String get requestSent => 'Request sent to the owner';

  @override
  String get reason => 'Reason';

  @override
  String get customerName => 'Customer name';

  @override
  String get add => 'Add';

  @override
  String get queueEmpty => 'Queue is empty';

  @override
  String get close => 'Close';

  @override
  String get freeCutsLabel => 'Free cuts';

  @override
  String get staff => 'Staff';

  @override
  String get inviteStaff => 'Add staff member';

  @override
  String get inviteHint =>
      'They get access when they sign in with this phone number.';

  @override
  String get staffAdded => 'Staff member added';

  @override
  String get name => 'Name';

  @override
  String get tierMember => 'Member';

  @override
  String get tierRegular => 'Regular';

  @override
  String get tierGold => 'Gold';

  @override
  String get tierBrass => 'Brass';

  @override
  String get yourTier => 'Your level';

  @override
  String visitsToTier(int n) {
    return '$n more visits to the next level';
  }

  @override
  String get topTier => 'You are at the top level. Thank you!';

  @override
  String get perkStamp => 'Stamp card: 10th cut free';

  @override
  String get perkPriority => 'Priority slots when booking';

  @override
  String get perkTowel => 'Free hot towel every visit';

  @override
  String get perkBirthday => 'Birthday shave on us';

  @override
  String get referFriend => 'Invite a friend';

  @override
  String referHint(String amount) {
    return 'You both get $amount off. Share your code:';
  }

  @override
  String get haveCode => 'Have a friend\'s code?';

  @override
  String get apply => 'Apply';

  @override
  String creditReady(String amount) {
    return '$amount credit on your next visit';
  }

  @override
  String get navStock => 'Stock';

  @override
  String get stockLow => 'Low';

  @override
  String get addItem => 'Add item';

  @override
  String get quantity => 'Quantity';

  @override
  String get reorderAt => 'Reorder at';

  @override
  String get expensesToday => 'Expenses today';

  @override
  String get addExpense => 'Add expense';

  @override
  String get amount => 'Amount (Rs)';

  @override
  String get note => 'Note';

  @override
  String get pending => 'Waiting for owner';

  @override
  String get whatsappChats => 'WhatsApp chats for you';

  @override
  String get markHandled => 'Handled';

  @override
  String get payroll => 'Payroll this month';

  @override
  String get salary => 'Salary';

  @override
  String get commission => 'Commission';

  @override
  String get advances => 'Advances';

  @override
  String get net => 'To pay';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get paid => 'Paid';

  @override
  String get editPay => 'Pay rule';

  @override
  String get commissionPercent => 'Commission %';

  @override
  String get save => 'Save';

  @override
  String get reviewHelper => 'Review reply helper';

  @override
  String get pasteReview => 'Paste a customer review';

  @override
  String get draftReply => 'Draft a reply';

  @override
  String get copied => 'Copied';

  @override
  String get requestAdvance => 'Request an advance';

  @override
  String get openTv => 'Open shop TV screen';

  @override
  String get tvWait => 'Wait now';

  @override
  String get tvScan => 'Scan to book or join the queue';

  @override
  String get credit => 'Credit';

  @override
  String get copy => 'Copy';

  @override
  String get membership => 'Membership';

  @override
  String perMonth(String amount) {
    return '$amount a month';
  }

  @override
  String planCuts(int n) {
    return '$n cuts a month and unlimited beard trims';
  }

  @override
  String get join => 'Join';

  @override
  String get membershipRequested =>
      'Requested. Pay at the counter to start it.';

  @override
  String membershipActive(int n, String date) {
    return '$n cuts left this month, until $date';
  }

  @override
  String get membershipRequests => 'Membership requests';

  @override
  String get activate => 'Paid, start it';

  @override
  String depositDue(String amount) {
    return 'Deposit $amount needed to hold this booking';
  }

  @override
  String get depositNote =>
      'Because of missed bookings, send the deposit on JazzCash or Easypaisa. It comes off your bill.';

  @override
  String get depositsToConfirm => 'Deposits to confirm';

  @override
  String get depositReceived => 'Received';

  @override
  String get depositPaidLabel => 'Deposit paid';

  @override
  String get packages => 'Groom and event packages';

  @override
  String get requestQuote => 'Request a quote';

  @override
  String get people => 'People';

  @override
  String get date => 'Date';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get packageRequests => 'Package requests';

  @override
  String quoteSent(String amount) {
    return 'Quote: $amount';
  }

  @override
  String get sendQuote => 'Send quote';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get statusRequested => 'Waiting for a quote';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get askShop => 'Ask the shop';

  @override
  String get askHint => 'e.g. Which barber has the most repeat customers?';

  @override
  String get ask => 'Ask';

  @override
  String get cameIn => 'Came in (door camera)';

  @override
  String footfallGap(int n) {
    return '$n more people came in than were billed. Worth checking the cameras.';
  }

  @override
  String get branches => 'Branches';

  @override
  String get addBranch => 'Add branch';

  @override
  String get allBranches => 'All branches today';

  @override
  String get address => 'Address';

  @override
  String get payCash => 'Cash';

  @override
  String get payJazzCash => 'JazzCash';

  @override
  String get payEasypaisa => 'Easypaisa';

  @override
  String get payRaast => 'Raast';

  @override
  String get payCard => 'Card';

  @override
  String perPerson(String price) {
    return '$price / person';
  }
}
