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
  String get editPay => 'Edit pay';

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

  @override
  String get back => 'Back';

  @override
  String get subtotal => 'Price';

  @override
  String get freeCut => 'Free cut';

  @override
  String get freeCutNotYet => 'No free cut yet';

  @override
  String stampsToFreeCut(int stamps, int target, int left) {
    return '$stamps of $target stamps · $left more visits to a free cut';
  }

  @override
  String get depositPaidLine => 'Advance already paid';

  @override
  String get transactionId => 'Transaction ID (last digits)';

  @override
  String get cardSlipNumber => 'Card slip number';

  @override
  String get paymentRefHelp =>
      'Check the payment arrived on the shop\'s phone before tapping Take payment.';

  @override
  String get howJazzCash =>
      'Customer sends the money from their JazzCash app to:';

  @override
  String get howEasypaisa =>
      'Customer sends the money from their Easypaisa app to:';

  @override
  String get howRaast =>
      'Customer opens any bank app, chooses Raast, and sends to this Raast ID. It arrives in seconds, free.';

  @override
  String get howCard =>
      'Swipe or tap the card on the card machine, then enter the slip number.';

  @override
  String get noAccountSet =>
      'The owner has not added this account yet (Owner > Me > Payment accounts).';

  @override
  String get accountTitle => 'Account title (name on the account)';

  @override
  String get raastId => 'Raast ID (mobile number linked to the bank account)';

  @override
  String get bankName => 'Bank name';

  @override
  String get cardMachine => 'Card machine (bank)';

  @override
  String get paymentAccounts => 'Payment accounts';

  @override
  String get paymentAccountsHint =>
      'JazzCash, Easypaisa, Raast and card details shown at the counter';

  @override
  String get waitingInQueue => 'Waiting in queue';

  @override
  String get rejectWhy => 'Why are you saying no?';

  @override
  String get rejectNoBudget => 'Not in budget this month';

  @override
  String get rejectTooMuch => 'Amount is too high';

  @override
  String get rejectTalkFirst => 'Talk to me first';

  @override
  String get rejectNotNow => 'Not now, ask later';

  @override
  String get doorCheckTitle => 'Door camera check (today)';

  @override
  String get doorCheckExplain =>
      'The door camera counts everyone who walks in. We compare it with paid bills to spot customers who were served but not billed.';

  @override
  String get doorWalkedIn => 'People who walked in';

  @override
  String get doorPaid => 'Customers who paid';

  @override
  String get doorInShop => 'In a chair or waiting now';

  @override
  String get doorCompanions => 'Friends or kids with them (about 15%)';

  @override
  String get doorUnexplained => 'Not explained';

  @override
  String get doorOk => 'Everything adds up.';

  @override
  String doorWarn(int n) {
    return '$n people are not explained. Check the camera recording and today\'s bills.';
  }

  @override
  String waitingFor(int m) {
    return 'Waiting $m min';
  }

  @override
  String get nobodyTookYet => 'no barber has taken them';

  @override
  String get payRuleNow => 'Salary + commission';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get choosePhoto => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get changePhoto => 'Change profile picture';

  @override
  String get navTeam => 'Team';

  @override
  String get teamInNow => 'At the shop now';

  @override
  String get teamWaitingTime => 'Free time waiting for customers';

  @override
  String get teamExplain =>
      'Arrival and leaving are recorded automatically from each person\'s phone (first and last use of the app at the shop), even if they forget to tap I\'m in. Tap a person to see everything they did today.';

  @override
  String get allActivity => 'Everything that happened today';

  @override
  String get noActivityYet => 'Nothing recorded yet today.';

  @override
  String minutesShort(int m) {
    return '$m min';
  }

  @override
  String hoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get statusNotIn => 'Not in yet';

  @override
  String statusLeft(String time) {
    return 'Left at $time';
  }

  @override
  String statusWithClient(String name) {
    return 'With $name';
  }

  @override
  String get statusWaiting => 'Waiting for customers';

  @override
  String get arrived => 'Arrived';

  @override
  String get late => 'late';

  @override
  String get lateNote => 'Came more than 15 minutes after opening.';

  @override
  String get atShop => 'At shop';

  @override
  String get withClients => 'With clients';

  @override
  String get waitingForCustomers => 'Waiting';

  @override
  String get clients => 'Clients';

  @override
  String get avgPerClient => 'Per client';

  @override
  String get actCheckIn => 'Arrived (tapped I\'m in)';

  @override
  String get actCheckOut => 'Left for the day';

  @override
  String get actBreakStart => 'Started a break';

  @override
  String get actBreakEnd => 'Back from break';

  @override
  String actClientStart(String name, String work) {
    return 'Started $name: $work';
  }

  @override
  String actWaited(int m) {
    return 'customer waited $m min';
  }

  @override
  String actClientDone(String name, String work) {
    return 'Finished $name: $work';
  }

  @override
  String actPayment(String amount, String name, String method) {
    return 'Took $amount from $name $method';
  }

  @override
  String actWalkIn(String name) {
    return 'Added walk-in $name';
  }

  @override
  String actNoShow(String name) {
    return '$name did not come';
  }

  @override
  String actCancel(String name) {
    return '$name cancelled';
  }

  @override
  String actMove(String name, String barber) {
    return 'Moved $name to $barber';
  }

  @override
  String actVoid(String name, String amount, String reason) {
    return 'Deleted bill of $name $amount: $reason';
  }

  @override
  String actLowStock(String item) {
    return 'Reported low stock: $item';
  }

  @override
  String actLeave(String when) {
    return 'Asked for leave: $when';
  }

  @override
  String actAdvance(String amount) {
    return 'Asked for an advance of $amount';
  }

  @override
  String actExpense(String amount, String note) {
    return 'Spent $amount: $note';
  }

  @override
  String actCashOpen(String amount) {
    return 'Opened the cash drawer with $amount';
  }

  @override
  String actCashClose(String amount) {
    return 'Closed the day, counted $amount';
  }

  @override
  String forBarber(String name) {
    return 'for $name';
  }

  @override
  String get navInbox => 'Inbox';

  @override
  String get attendanceToday => 'Today\'s attendance';

  @override
  String get notCheckedIn => 'Not marked in yet';

  @override
  String inSince(String time) {
    return 'At the shop since $time';
  }

  @override
  String leftAt(String time) {
    return 'Left at $time';
  }

  @override
  String get imIn => 'I\'m in';

  @override
  String get imLeaving => 'I\'m leaving for today';

  @override
  String get attendanceAuto =>
      'Your attendance is also recorded automatically when you use the app at the shop. You can also say \'main aa gaya\' to the mic.';

  @override
  String get reviewHelperExplain =>
      'Reviews customers leave in the app appear here. Tap one, or paste a Google or Facebook review, and the AI drafts a polite reply you can copy.';

  @override
  String get customerReviews => 'Customer reviews';

  @override
  String get noReviewsYet => 'No reviews yet.';

  @override
  String vCheckedIn(String time) {
    return 'Welcome! You are marked in at $time.';
  }

  @override
  String vCheckedOut(String time) {
    return 'Marked out at $time. Allah hafiz!';
  }

  @override
  String get vBreakOn => 'Break started. Say \"break over\" when you are back.';

  @override
  String get vBreakOff => 'Welcome back. You are free for the next client.';

  @override
  String vQueue(int count, int minutes) {
    return '$count waiting. A new walk-in waits about $minutes minutes.';
  }

  @override
  String get vQueueEmpty => 'Nobody is waiting. Come now!';

  @override
  String vMyWait(int pos, int minutes) {
    return 'You are number $pos in the line. About $minutes minutes.';
  }

  @override
  String get vNotInQueue => 'You are not in the line. Say \"join the line\".';

  @override
  String vStamps(int stamps, int free) {
    return 'You have $stamps stamps and $free free cuts.';
  }

  @override
  String vSales(int count, String amount) {
    return 'Today so far: $count clients, $amount.';
  }

  @override
  String vTeam(int present, int busy, int free, int away) {
    return '$present in the shop: $busy busy, $free free, $away on break.';
  }

  @override
  String vPending(int count) {
    return '$count requests are waiting for you in the Inbox.';
  }

  @override
  String vOpening(String screen) {
    return 'Opening $screen.';
  }

  @override
  String get vLanguageDone => 'Language changed.';

  @override
  String get vSayYesNo => 'Say \"yes\" to save or \"no\" to cancel.';

  @override
  String get vNoSpeech =>
      'Voice is not available on this phone. Please type below.';

  @override
  String get vYouCanSay => 'You can say:';

  @override
  String get vHeard => 'I heard';

  @override
  String get vNoBooking => 'You have no upcoming booking.';

  @override
  String vCancelLine(String time) {
    return 'Cancel your booking at $time';
  }

  @override
  String get vJoinLine => 'Join today\'s line';

  @override
  String vWalkInLine(String name) {
    return 'New walk-in: $name';
  }

  @override
  String vAdvanceLine(String amount) {
    return 'Ask the owner for an advance of $amount';
  }

  @override
  String get vCheckInLine => 'Mark me in now';

  @override
  String get vCheckOutLine => 'Mark me out for today';

  @override
  String get vBreakOnLine => 'Start my break';

  @override
  String get vBreakOffLine => 'End my break';

  @override
  String get vSignOutLine => 'Sign out of the app';

  @override
  String get vNeedName => 'Say the customer\'s name too.';

  @override
  String get vNeedAmount => 'Say the amount too, for example \"500\".';

  @override
  String get vAskMic => 'Ask by voice';

  @override
  String get vTalk => 'Talk to USTARA';

  @override
  String get navInsights => 'Insights';

  @override
  String get pToday => 'Today';

  @override
  String get pWeek => '7 days';

  @override
  String get pMonth => 'This month';

  @override
  String get p30 => '30 days';

  @override
  String get iSales => 'Sales';

  @override
  String get iBills => 'Bills';

  @override
  String get iAvgBill => 'Average bill';

  @override
  String get iProfit => 'After expenses';

  @override
  String get iExpenses => 'Expenses';

  @override
  String get iTips => 'Tips';

  @override
  String get iClients => 'Clients';

  @override
  String iServices(int count) {
    return 'Services done ($count)';
  }

  @override
  String iTimes(int count) {
    return '$count×';
  }

  @override
  String get iMethods => 'How customers paid';

  @override
  String get iBarbers => 'Barbers';

  @override
  String iBarberLine(int clients, String sales, String avg) {
    return '$clients clients · $sales · average $avg';
  }

  @override
  String iTopService(String name) {
    return 'Most done: $name';
  }

  @override
  String get iBusyHours => 'Busy hours (sales)';

  @override
  String get iBusyDays => 'Busy days (sales)';

  @override
  String iNewCustomers(int count) {
    return 'New customers ($count)';
  }

  @override
  String iTotalCustomers(int count) {
    return '$count customers registered in total';
  }

  @override
  String get iNoNew => 'No new customers in this period.';

  @override
  String get iCopy => 'Copy list';

  @override
  String get iCopied => 'Copied. Paste it in WhatsApp or a sheet.';

  @override
  String get srcApp => 'Signed up in the app';

  @override
  String get srcCounter => 'Added at the counter';

  @override
  String get srcWhatsapp => 'Came through WhatsApp';

  @override
  String get iCustomers => 'Customers';

  @override
  String iNewVsReturning(int total, int returning, int fresh) {
    return '$total clients: $returning came back, $fresh first visit';
  }

  @override
  String get iTopCustomers => 'Top customers';

  @override
  String iVisitsSpend(int visits, String spend) {
    return '$spend · $visits visits in all';
  }

  @override
  String get iMissing => 'Regulars not seen for 30+ days';

  @override
  String iLastSeen(int days) {
    return 'Last visit $days days ago';
  }

  @override
  String get iBookings => 'Bookings and queue';

  @override
  String get iAppBookings => 'Booked in the app';

  @override
  String get iWalkIns => 'Walk-ins';

  @override
  String get iNoShows => 'No-shows';

  @override
  String get iCancelled => 'Cancelled';

  @override
  String get iAvgWait => 'Average wait in the queue';

  @override
  String iMinutes(int m) {
    return '$m min';
  }

  @override
  String get iDiscounts => 'Discounts and free cuts';

  @override
  String get iDiscountGiven => 'Discounts given';

  @override
  String iFreeCuts(int count) {
    return 'Free cuts ($count)';
  }

  @override
  String get iMembership => 'Covered by memberships';

  @override
  String iVoided(int count) {
    return 'Deleted bills ($count)';
  }

  @override
  String get iRatings => 'Ratings';

  @override
  String iRatingLine(String avg, int count) {
    return '$avg ★ from $count ratings';
  }

  @override
  String get iNewToday => 'New customers';

  @override
  String get liveFloor => 'Live floor: chairs and queue';

  @override
  String get iEmpty => 'No sales in this period yet.';

  @override
  String get brandSubtitle => 'BARBER CO.';

  @override
  String get boByOwner => 'by owner';

  @override
  String boActingAs(String name, String role) {
    return 'Working as $name ($role)';
  }

  @override
  String get boBackToOwner => 'Back to owner';

  @override
  String get boRoleCustomer => 'Customer';

  @override
  String get boRoleBarber => 'Barber';

  @override
  String get boRolePartner => 'Partner';

  @override
  String get boRoleOwner => 'Owner';

  @override
  String get boTitle => 'Backoffice';

  @override
  String get boSubtitle =>
      'Act for anyone, turn features on or off, voice phrases, brand, theme and texts';

  @override
  String get boActAs => 'Act as someone';

  @override
  String get boActAsHelp =>
      'Open the app exactly as they see it and do anything for them. It is saved for them and marked as done by you.';

  @override
  String get boSearchCustomer => 'Search customer by name or phone';

  @override
  String get boFeatures => 'Features on or off';

  @override
  String get boFeaturesHelp =>
      'Turn off what a mode does not need. It disappears from their screens.';

  @override
  String get boVoice => '\"You can say\" phrases';

  @override
  String get boVoiceHelp =>
      'Add phrases people see under the mic, in English and Urdu. Tap × to remove one.';

  @override
  String get boAddPhrase => 'Add a phrase';

  @override
  String get boOnlyMine => 'Show only my phrases';

  @override
  String get boBrand => 'Brand';

  @override
  String get boChangeLogo => 'Change logo';

  @override
  String get boRemoveLogo => 'Remove logo';

  @override
  String get boBrandName => 'Brand name';

  @override
  String get boTagline => 'Tagline';

  @override
  String get boUnderName => 'Line under the name';

  @override
  String get boTheme => 'Theme colours';

  @override
  String get themeBrass => 'Charcoal and brass';

  @override
  String get themeRoyal => 'Navy and gold';

  @override
  String get themeEmerald => 'Emerald';

  @override
  String get themeCrimson => 'Clay red';

  @override
  String get themeIvory => 'Light ivory';

  @override
  String get boTexts => 'Headings and texts';

  @override
  String get boTextsHelp =>
      'Change any heading or description in English and Urdu. Leave a box empty to keep the built-in text.';

  @override
  String get boSearchTexts => 'Search all texts';

  @override
  String get boEnglish => 'English';

  @override
  String get boUrdu => 'Urdu';

  @override
  String get boReset => 'Reset';

  @override
  String get boBraces =>
      'Keep words in curly brackets as they are: the app fills them in.';

  @override
  String get boMain => 'Main headings';

  @override
  String get iWebBookings => 'Website bookings';

  @override
  String get srcWeb => 'Signed up on the website';

  @override
  String get webStaffTitle => 'Please use the phone app';

  @override
  String get webStaffBody =>
      'The web portal is for customers and the owner. Barbers and the partner work from the USTARA phone app.';

  @override
  String get downloadAndroid => 'Download the Android app';

  @override
  String get webPortalNote =>
      'Barbers and the partner sign in on the phone app.';

  @override
  String get myProfile => 'My profile';

  @override
  String get myProfileSub => 'Your name, photo, email and the nightly report';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'name@gmail.com';

  @override
  String get emailInvalid => 'Please check the email address';

  @override
  String get aboutMe => 'About you (optional)';

  @override
  String get dailyReportTitle => 'Nightly report email';

  @override
  String get dailyReportSub =>
      'Every night at 11 pm: today, the last 7 days and this month';

  @override
  String get sendReportNow => 'Send today\'s report now';

  @override
  String get reportSent => 'Report sent to your email';

  @override
  String get siteProfile => 'Website profile';

  @override
  String get siteProfileSub =>
      'Shop details, links, offer and photos on the website';

  @override
  String get siteAboutEn => 'About the shop (English)';

  @override
  String get siteAboutUr => 'About the shop (Urdu)';

  @override
  String get siteAddress => 'Address';

  @override
  String get siteDirections => 'How to find us';

  @override
  String get siteMaps => 'Google Maps link';

  @override
  String get sitePhone => 'Phone for calls';

  @override
  String get siteWhatsapp => 'WhatsApp number';

  @override
  String get siteInstagram => 'Instagram link';

  @override
  String get siteTiktok => 'TikTok link';

  @override
  String get siteFacebook => 'Facebook link';

  @override
  String get siteGoogleReview => 'Google review link';

  @override
  String get siteOfferEn => 'Offer on the website (English)';

  @override
  String get siteOfferUr => 'Offer on the website (Urdu)';

  @override
  String get siteGallery => 'Website photos';

  @override
  String get siteGalleryEmpty =>
      'No photos yet. The website shows USTARA artwork until you add real photos.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get siteSection => 'Shop';

  @override
  String get siteLinks => 'Contact and links';

  @override
  String get siteOffer => 'Offer';

  @override
  String codeSentSms(String phone) {
    return 'We sent a 6-digit code by SMS to $phone.';
  }

  @override
  String codeSentEmail(String email) {
    return 'We sent the code to your email $email.';
  }

  @override
  String get sendCodeByEmail => 'No SMS? Send the code to my email';

  @override
  String get resendCode => 'Send a new code';

  @override
  String get crTitle => 'Control room';

  @override
  String get crSubtitle =>
      'Prices, hours, offers, messages, Excel export, change log';

  @override
  String get servicesPrices => 'Services and prices';

  @override
  String get servicesPricesSub =>
      'Add, change or hide a service. The website updates by itself.';

  @override
  String get addService => 'Add service';

  @override
  String get serviceNameEn => 'Name (English)';

  @override
  String get serviceNameUr => 'Name (Urdu)';

  @override
  String get priceRs => 'Price (Rs)';

  @override
  String get minutesLabel => 'Minutes';

  @override
  String get shownToCustomers => 'Shown to customers';

  @override
  String get hiddenLabel => 'Hidden';

  @override
  String get hoursLimits => 'Hours, holidays and limits';

  @override
  String get hoursLimitsSub =>
      'Opening hours, Eid and holiday closures, partner limits, stamps, deposit';

  @override
  String get opensAt => 'Opens at';

  @override
  String get closesAt => 'Closes at';

  @override
  String get holidaysTitle => 'Closed days';

  @override
  String get holidaysHint => 'Bookings are blocked on these days.';

  @override
  String get addClosedDay => 'Add closed day';

  @override
  String get noClosedDays => 'No closed days';

  @override
  String get limitsTitle => 'Limits and rules';

  @override
  String get limitPartnerDiscount => 'Partner discount limit (Rs)';

  @override
  String get limitPartnerAdvance => 'Partner advance limit (Rs)';

  @override
  String get limitPartnerPurchase => 'Partner purchase limit (Rs)';

  @override
  String get limitCashAlert => 'Cash difference alert (Rs)';

  @override
  String get limitStamps => 'Visits for a free cut';

  @override
  String get limitCancelHours => 'Cancel up to (hours before)';

  @override
  String get limitReferral => 'Referral reward (Rs)';

  @override
  String get limitDeposit => 'No-show deposit (Rs)';

  @override
  String get limitNoShows => 'Missed bookings before a deposit';

  @override
  String get limitChairs => 'Chairs';

  @override
  String get offersTitle => 'Offer codes';

  @override
  String get offersSub => 'Discount codes customers type when booking';

  @override
  String get newOffer => 'New offer code';

  @override
  String get offerCode => 'Code';

  @override
  String get offerName => 'Name, e.g. Eid offer';

  @override
  String get percentOff => '% off';

  @override
  String get rupeesOff => 'Rs off';

  @override
  String get offerValue => 'How much';

  @override
  String get offerEnds => 'Ends';

  @override
  String get noEndDate => 'No end date';

  @override
  String get maxUses => 'Max uses (0 = no limit)';

  @override
  String get activeLabel => 'On';

  @override
  String get offerCodeField => 'Offer code (optional)';

  @override
  String get applyCode => 'Apply';

  @override
  String get campaignTitle => 'Send a message';

  @override
  String get campaignSub =>
      'One message to a group of customers, within the 2-a-month promotion limit';

  @override
  String get audienceLapsed => 'Not seen lately';

  @override
  String get audienceAll => 'All customers';

  @override
  String get audienceMembers => 'Members';

  @override
  String get audienceNew => 'New customers';

  @override
  String get daysLabel => 'Days';

  @override
  String get messageTitle => 'Title';

  @override
  String get messageBody => 'Message';

  @override
  String get alsoSms =>
      'Also by SMS from the shop phone to people without the app';

  @override
  String get sendNow => 'Send now';

  @override
  String get exportTitle => 'Excel export';

  @override
  String get exportSub =>
      'Sales, customers, bookings, expenses and attendance as a spreadsheet';

  @override
  String get exportSales => 'Sales';

  @override
  String get exportCustomers => 'Customers';

  @override
  String get exportBookings => 'Bookings';

  @override
  String get exportExpenses => 'Expenses';

  @override
  String get exportAttendance => 'Attendance';

  @override
  String get dateRange => 'Dates';

  @override
  String get downloadFile => 'Download';

  @override
  String get exportCopied =>
      'Copied. Open the web portal on a computer to download Excel files.';

  @override
  String get auditTitle => 'Change log';

  @override
  String get auditSub => 'Who changed which setting, and when';

  @override
  String get auditEmpty => 'No changes yet';

  @override
  String get addToCalendar => 'Add to Google Calendar';

  @override
  String get shopClosedDay => 'The shop is closed this day';

  @override
  String offerUses(int uses) {
    return '$uses used';
  }

  @override
  String campaignDone(int sent, int matched, int skipped, int none) {
    return 'Sent to $sent of $matched. $skipped held back by the no-spam rules, $none have no app or phone.';
  }
}
