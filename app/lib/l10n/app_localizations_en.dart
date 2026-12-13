// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flatzhare';

  @override
  String get tabTodos => 'To-dos';

  @override
  String get tabCleaning => 'Cleaning';

  @override
  String get tabMoney => 'Money';

  @override
  String get tabInfo => 'Flat info';

  @override
  String get welcomeTagline =>
      'Share to-dos, the cleaning plan, money and flat info like the Wi-Fi password with your flatmates. You don\'t need an account.';

  @override
  String get welcomeCreate => 'Create a flat';

  @override
  String get welcomeJoin => 'Join with an invitation code';

  @override
  String get createTitle => 'Create a flat';

  @override
  String get yourNameLabel => 'Your name';

  @override
  String get yourNameHint => 'How your flatmates know you';

  @override
  String get createAction => 'Create flat';

  @override
  String get createCodeLabel => 'Your invitation code';

  @override
  String get createCodeNew => 'Other words';

  @override
  String get createCodeTaken =>
      'Another flat already has these words. Here are new ones, tap Create flat again.';

  @override
  String get joinTitle => 'Join a flat';

  @override
  String get joinBody =>
      'Ask a flatmate for the invitation code. It\'s four words, like tulip-otter-mango-crane.';

  @override
  String get flatCodeLabel => 'Invitation code';

  @override
  String get flatCodeHint => 'tulip-otter-mango-crane';

  @override
  String get flatCodeInvalid => 'An invitation code is four words.';

  @override
  String flatCodeUnknownWords(String words) {
    return 'Not in the word list: $words. Check the spelling.';
  }

  @override
  String get inviteSecuring => 'Securing the invitation code…';

  @override
  String get inviteChecking => 'Checking the invitation code…';

  @override
  String get joinAction => 'Join flat';

  @override
  String get fieldRequired => 'Please fill this in.';

  @override
  String get inviteTitle => 'Invite flatmates';

  @override
  String get inviteWelcome => 'Your flat is ready';

  @override
  String get inviteBody =>
      'Anyone with this code can join the flat. Share it only with your flatmates.';

  @override
  String get inviteShare => 'Share invite';

  @override
  String get inviteCopy => 'Copy code';

  @override
  String get inviteCopyLink => 'Copy link';

  @override
  String inviteShareText(String code, String link) {
    return 'Join our flat on Flatzhare with the code $code or this link $link';
  }

  @override
  String inviteShareTextNoLink(String code) {
    return 'Join our flat on Flatzhare with the code $code';
  }

  @override
  String get inviteUnknownTitle => 'This device doesn\'t know the code';

  @override
  String get inviteUnknownBody =>
      'The invitation code is only kept on your devices, never on the server. Ask a flatmate for it, or make a new one. The old code then stops working.';

  @override
  String get inviteUnknownShort => 'Invitation code not on this device';

  @override
  String get done => 'Done';

  @override
  String get settingsTitle => 'Flat settings';

  @override
  String get settingsFlat => 'Flat';

  @override
  String get settingsMembers => 'Members';

  @override
  String get settingsDevice => 'This device';

  @override
  String get settingsDeviceHint =>
      'Only on this device. Your flatmates keep their own.';

  @override
  String get languageLabel => 'Language';

  @override
  String languageDevice(String language) {
    return 'Device language ($language)';
  }

  @override
  String get colorLabel => 'Colour';

  @override
  String get paletteTeal => 'Teal';

  @override
  String get paletteBlue => 'Blue';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get palettePink => 'Pink';

  @override
  String get paletteCoral => 'Coral';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get inviteAction => 'Invite flatmates';

  @override
  String get rotateAction => 'New invitation code';

  @override
  String get rotateHint =>
      'Old invite links stop working. Members stay in the flat.';

  @override
  String get rotateConfirmTitle => 'Make a new invitation code?';

  @override
  String get rotateConfirmBody =>
      'The current code and invite links stop working right away. Nobody is removed from the flat.';

  @override
  String get rotateConfirm => 'New code';

  @override
  String get memberAway => 'Away';

  @override
  String memberAwayUntil(String date) {
    return 'Away until $date';
  }

  @override
  String memberAwayRange(String from, String until) {
    return 'Away from $from to $until';
  }

  @override
  String memberAwayFrom(String date) {
    return 'Away from $date';
  }

  @override
  String get memberRemove => 'Remove from flat';

  @override
  String removeConfirmTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeConfirmBody =>
      'Their device loses access to the flat. They can rejoin with the invitation code, so make a new code if needed.';

  @override
  String get removeConfirm => 'Remove';

  @override
  String get awayPickDates => 'Pick dates';

  @override
  String get awayNoDates => 'Until back';

  @override
  String get awayDialogTitle => 'How long are you away?';

  @override
  String get awayDialogBody =>
      'With an end date, you\'re back automatically on that day.';

  @override
  String get leaveAction => 'Leave flat';

  @override
  String get leaveConfirmTitle => 'Leave this flat?';

  @override
  String get leaveConfirmBody =>
      'You leave the flat on all your devices. You can join again with the invitation code.';

  @override
  String get leaveConfirm => 'Leave';

  @override
  String get todosEmptyTitle => 'Nothing to do';

  @override
  String get todosEmptyBody => 'Tap + to add the first to-do for the flat.';

  @override
  String get todoNew => 'New to-do';

  @override
  String get todoTextLabel => 'What needs doing?';

  @override
  String get todoPriority => 'Priority';

  @override
  String get todoMarkPriority => 'Mark as priority';

  @override
  String get todoUnmarkPriority => 'Remove priority';

  @override
  String todoMetaAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String todoMetaDoneBy(String name) {
    return 'Done by $name';
  }

  @override
  String todosDoneHint(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Done, cleared after $days days',
      one: 'Done, cleared after a day',
    );
    return '$_temp0';
  }

  @override
  String get retry => 'Try again';

  @override
  String get splashSlow => 'This is taking longer than usual.';

  @override
  String get splashReload => 'Reload';

  @override
  String get errorNetwork => 'Can\'t reach the server. Check your connection.';

  @override
  String get errorUnauthorized =>
      'This device is no longer a member of the flat.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorCodeNotFound =>
      'No flat with this code. Check the four words.';

  @override
  String get errorConflict =>
      'Someone else changed this just now. It has been refreshed, please try again.';

  @override
  String get errorValidation => 'Please check your input.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a minute and try again.';

  @override
  String get errorUpdateRequired => 'Please update Flatzhare to keep using it.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorServer => 'Something went wrong on the server.';

  @override
  String get offlineBanner => 'You\'re offline. This is the last saved state.';

  @override
  String awayDialogTitleOther(String name) {
    return 'How long is $name away?';
  }

  @override
  String awayDialogBodyOther(String name) {
    return 'With an end date, $name is back automatically on that day.';
  }

  @override
  String get cleaningWhoIsHome => 'Who\'s in the flat';

  @override
  String get cleaningPresent => 'In the flat';

  @override
  String get cleaningAwayToggle => 'Away';

  @override
  String get flatNameLabel => 'Flat name';

  @override
  String get flatNameHint => 'e.g. Sunny Side';

  @override
  String get flatNameHelper =>
      'Shown at the top of every screen. Please don\'t use your address, it protects your flat info.';

  @override
  String inviteFlatName(String name) {
    return 'Invite to $name';
  }

  @override
  String get moneyFormerMember => 'Former member';

  @override
  String get moneyLeftFlat => 'left';

  @override
  String get intervalMonthly => 'Monthly';

  @override
  String get intervalQuarterly => 'Quarterly';

  @override
  String get intervalYearly => 'Yearly';

  @override
  String get amountInvalid => 'Enter an amount like 12.50 (up to 1,000,000).';

  @override
  String get delete => 'Delete';

  @override
  String get expenseNew => 'Add expense';

  @override
  String get expenseEdit => 'Edit expense';

  @override
  String get expenseTitleLabel => 'What for?';

  @override
  String get expenseTitleHint => 'e.g. groceries';

  @override
  String get amountLabel => 'Amount';

  @override
  String get expensePaidBy => 'Paid by';

  @override
  String get expenseSplitBetween => 'Split between';

  @override
  String get expenseSplitNobody => 'Pick at least one person.';

  @override
  String expenseSplitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String expenseSplitEach(String amount) {
    return '$amount each';
  }

  @override
  String expenseSplitAbout(String amount) {
    return 'About $amount each (whole cents)';
  }

  @override
  String get expenseSplitCustom => 'Split unequally';

  @override
  String get expenseSplitEqual => 'Split equally';

  @override
  String get expenseSplitByAmount => 'Amounts';

  @override
  String expenseSplitTogether(String sum, String total) {
    return 'Together $sum of $total';
  }

  @override
  String expenseSplitMissing(String amount) {
    return '$amount missing';
  }

  @override
  String expenseSplitOver(String amount) {
    return '$amount too much';
  }

  @override
  String get expenseDate => 'Date';

  @override
  String get expenseBookedHint =>
      'Booked automatically from a fixed cost. Changes here only affect this period.';

  @override
  String expensePaidByName(String name) {
    return 'paid by $name';
  }

  @override
  String expenseYourShare(String amount) {
    return 'your share $amount';
  }

  @override
  String paymentText(String from, String to) {
    return '$from paid $to';
  }

  @override
  String get moneyEmptyTitle => 'No expenses yet';

  @override
  String get moneyEmptyBody =>
      'Add what you paid for the flat, and Flatzhare works out who owes whom.';

  @override
  String get moneyBalances => 'Balances';

  @override
  String get moneySettleUp => 'Settle up';

  @override
  String get moneyExpensesAndPayments => 'Expenses and payments';

  @override
  String get moneyHistoryTitle => 'History';

  @override
  String get moneyHistoryEmpty => 'No changes yet.';

  @override
  String balanceGetsBack(String amount) {
    return 'gets back $amount';
  }

  @override
  String balanceOwes(String amount) {
    return 'owes $amount';
  }

  @override
  String get balanceSettled => 'settled up';

  @override
  String transferPays(String from, String to, String amount) {
    return '$from pays $to $amount';
  }

  @override
  String get settleMarkPaid => 'Mark as paid';

  @override
  String get settleConfirmTitle => 'Mark as paid?';

  @override
  String settleConfirmBody(String from, String to, String amount) {
    return '$from paid $to $amount outside the app, in cash or by bank transfer. It\'s kept in the history.';
  }

  @override
  String get fixedCostsTitle => 'Fixed costs';

  @override
  String get fixedCostsIntro =>
      'Rent, internet and the like. They\'re kept apart from the balances: each month everyone pays their part to whoever pays the bill, or into the flat account.';

  @override
  String get fixedCostsNone => 'No fixed costs yet';

  @override
  String get fixedCostsNoneHint => 'Tap + to add rent or internet.';

  @override
  String get fixedCostNew => 'Add fixed cost';

  @override
  String get fixedCostEdit => 'Edit fixed cost';

  @override
  String get fixedCostTitleHint => 'e.g. rent';

  @override
  String get fixedCostAmountLabel => 'Amount per period';

  @override
  String get fixedCostPaidBy => 'Who pays the landlord or provider';

  @override
  String get fixedCostPaidByHint =>
      'This person gets the others\' shares back.';

  @override
  String get fixedCostNoPayer => 'Nobody, a flat account';

  @override
  String get fixedCostNoPayerHint =>
      'Everyone pays their part into the flat account.';

  @override
  String get fixedCostPaused => 'paused';

  @override
  String fixedCostDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get fixedCostDeleteBody =>
      'It\'s taken out of everyone\'s monthly amount.';

  @override
  String get historyServer => 'Automatically';

  @override
  String historyExpenseCreated(String who, String title, String amount) {
    return '$who added “$title” ($amount)';
  }

  @override
  String historyExpenseAmountChanged(
    String who,
    String title,
    String from,
    String to,
  ) {
    return '$who changed “$title” from $from to $to';
  }

  @override
  String historyExpenseUpdated(String who, String title) {
    return '$who edited “$title”';
  }

  @override
  String historyExpenseDeleted(String who, String title, String amount) {
    return '$who deleted “$title” ($amount)';
  }

  @override
  String historyExpenseBooked(String title, String amount) {
    return 'Booked “$title” ($amount)';
  }

  @override
  String historyFixedCostCreated(String who, String title, String amount) {
    return '$who added fixed cost “$title” ($amount)';
  }

  @override
  String historyFixedCostUpdated(String who, String title) {
    return '$who edited fixed cost “$title”';
  }

  @override
  String historyFixedCostDeleted(String who, String title) {
    return '$who deleted fixed cost “$title”';
  }

  @override
  String historySettlementCreated(
    String who,
    String from,
    String to,
    String amount,
  ) {
    return '$who recorded that $from paid $to $amount';
  }

  @override
  String historySettlementDeleted(
    String who,
    String from,
    String to,
    String amount,
  ) {
    return '$who removed the payment from $from to $to ($amount)';
  }

  @override
  String historyUnknown(String who) {
    return '$who changed something (update the app to see what)';
  }

  @override
  String get edit => 'Edit';

  @override
  String get dayToday => 'today';

  @override
  String get dayYesterday => 'yesterday';

  @override
  String get cleaningPlansTitle => 'Plans';

  @override
  String get cleaningPlanAdd => 'Add another plan';

  @override
  String get cleaningSetupTitle => 'Set up your cleaning plan';

  @override
  String get cleaningSetupBody =>
      'Pick your flat\'s chores and how to share them. The app can take turns for you, or everyone picks freely. You can change all of it later.';

  @override
  String get cleaningSetupAction => 'Set up plan';

  @override
  String get cleaningDone => 'Done';

  @override
  String get cleaningMarkDone => 'Mark as done';

  @override
  String get cleaningTakeOver => 'Take over';

  @override
  String cleaningTakeOverHint(String assignee) {
    return 'Done instead of $assignee, you pick by whom';
  }

  @override
  String get cleaningTakeOverMineHint =>
      'Done instead of you, you pick by whom';

  @override
  String get cleaningUndoDone => 'Undo “done”';

  @override
  String get cleaningNeverDone => 'Not done yet';

  @override
  String get cleaningNobodyHome => 'Nobody at home';

  @override
  String cleaningDoneOn(String day) {
    return 'Done $day';
  }

  @override
  String cleaningLastDone(String name, String day) {
    return 'Last done by $name, $day';
  }

  @override
  String cleaningRoundProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String cleaningOverdueBy(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Overdue by $n days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String get cleaningDueToday => 'Due today';

  @override
  String get cleaningDueTomorrow => 'Due tomorrow';

  @override
  String cleaningDueOn(String date) {
    return 'Due $date';
  }

  @override
  String cleaningScheduleInterval(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get cleaningModeLabel => 'How tasks are shared';

  @override
  String get cleaningModeRotation => 'Rotation';

  @override
  String get cleaningModePool => 'Pool';

  @override
  String get cleaningModeRotationHelp =>
      'When a task is due, the app gives it to whoever is at home and has done the least so far. Heavier tasks count more, days away don\'t count. You can always hand a task over or take it over.';

  @override
  String get cleaningModePoolHelp =>
      'Everyone sees all tasks. Whoever does one ticks it off, so nobody does it twice. When everything is done, a new round starts. A task also comes back on its own when its time is up.';

  @override
  String get cleaningTaskNew => 'New task';

  @override
  String get cleaningTaskEdit => 'Edit task';

  @override
  String get cleaningTaskName => 'Task';

  @override
  String get cleaningTaskNameHint => 'e.g. Clean the bathroom';

  @override
  String get cleaningTaskNameMissing => 'Give the task a name.';

  @override
  String get cleaningScheduleLabel => 'When';

  @override
  String get cleaningIntervalLabel => 'Every';

  @override
  String get cleaningIntervalSuffix => 'days';

  @override
  String cleaningIntervalInvalid(int max) {
    return 'Enter a number from 1 to $max.';
  }

  @override
  String get cleaningSuggestBathroom => 'Clean the bathroom';

  @override
  String get cleaningSuggestKitchen => 'Clean the kitchen';

  @override
  String get cleaningSuggestTrash => 'Take out the trash';

  @override
  String get cleaningSuggestVacuum => 'Vacuum';

  @override
  String get cleaningSuggestFloors => 'Mop the floors';

  @override
  String get cleaningSuggestionsHint =>
      'Untick what you don\'t need. Tap a task to change it.';

  @override
  String get cleaningPlanDefaultName => 'Cleaning plan';

  @override
  String get cleaningPlanNew => 'New plan';

  @override
  String get cleaningPlanEdit => 'Edit plan';

  @override
  String get cleaningPlanName => 'Plan name';

  @override
  String get cleaningPlanNameHint => 'e.g. Weekly cleaning';

  @override
  String get cleaningPlanNameMissing => 'Give the plan a name.';

  @override
  String get cleaningPlanNeedsTask => 'Tick at least one task.';

  @override
  String cleaningPlanDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get cleaningPlanDeleteBody =>
      'Its tasks and their history are deleted for everyone.';

  @override
  String get cleaningTasksLabel => 'Tasks';

  @override
  String cleaningTasksChosen(int n) {
    return '$n chosen';
  }

  @override
  String get cleaningTaskAdd => 'Add task';

  @override
  String get cleaningTaskRemovedOnSave => 'Will be removed when you save';

  @override
  String get tallyTitle => 'Tally';

  @override
  String get tallyEmpty => 'No tally yet';

  @override
  String get tallyHelp =>
      'Add a mark each time someone does a small chore, like emptying the dishwasher, and see who did it how often lately.';

  @override
  String get tallyNew => 'New tally';

  @override
  String get tallyEdit => 'Edit tally';

  @override
  String get tallyName => 'What is counted';

  @override
  String get tallyNameHint => 'e.g. Empty the dishwasher';

  @override
  String get tallyNameMissing => 'Give the list a name.';

  @override
  String get tallyPeriodLabel => 'Count per';

  @override
  String get tallyPeriodWeek => 'Week';

  @override
  String get tallyPeriodMonth => 'Month';

  @override
  String tallyDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get tallyDeleteBody => 'All its marks are deleted for everyone.';

  @override
  String tallyThisWeek(String start, String end) {
    return 'This week, $start to $end';
  }

  @override
  String tallyThisMonth(String end) {
    return 'This month, until $end';
  }

  @override
  String tallyLastWeek(String list) {
    return 'Last week $list';
  }

  @override
  String tallyLastMonth(String list) {
    return 'Last month $list';
  }

  @override
  String tallyAddFor(String name) {
    return '+1 for $name';
  }

  @override
  String get tallyRolling => 'Rolling';

  @override
  String get tallyRollingHintWeek =>
      'Always the last 7 days: each day, the same weekday a week ago drops out.';

  @override
  String get tallyRollingHintMonth =>
      'Always the last 4 weeks: each Monday, the week a month ago drops out.';

  @override
  String get tallyCalendarHintWeek => 'Starts again at zero every Monday.';

  @override
  String get tallyCalendarHintMonth =>
      'Starts again at zero on the 1st of every month.';

  @override
  String tallyRollingWeek(String start) {
    return 'Last 7 days, since $start';
  }

  @override
  String tallyRollingMonth(String start) {
    return 'Last 4 weeks, since $start';
  }

  @override
  String tallySinceReset(String start) {
    return 'Since the reset on $start';
  }

  @override
  String tallyBefore(String list) {
    return 'Before that $list';
  }

  @override
  String get tallyReset => 'Reset to zero';

  @override
  String tallyResetTitle(String name) {
    return 'Reset “$name” to zero?';
  }

  @override
  String get tallyResetBody =>
      'Everyone starts again at zero now. Earlier marks no longer count.';

  @override
  String todoAge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String todoMetaWithAge(String who, String age) {
    return '$who $age';
  }

  @override
  String todoMetaAddedAge(String age) {
    return 'Added $age';
  }

  @override
  String get todoReorderHint => 'Long-press to move';

  @override
  String get flatmatesHint => 'A flatmate\'s name';

  @override
  String joinFlatName(String flat) {
    return 'You\'re joining $flat';
  }

  @override
  String get joinWhoAreYou => 'Who are you?';

  @override
  String get joinSomeoneNew => 'Someone new';

  @override
  String get joinPickYourself => 'Pick your name, or Someone new.';

  @override
  String get joinMemberGone =>
      'That flatmate is no longer in the flat. Pick again.';

  @override
  String get memberNotJoined => 'Hasn\'t joined yet';

  @override
  String get addFlatmate => 'Add flatmate';

  @override
  String get splitTitle => 'How it\'s split';

  @override
  String get splitModeEqual => 'Equally';

  @override
  String get splitModeArea => 'By room size';

  @override
  String get splitModePercent => 'By percent';

  @override
  String get splitModeIncome => 'By income';

  @override
  String get splitEqualHint => 'Everyone pays the same.';

  @override
  String get splitAreaHint => 'Common space equally, the rest by room size.';

  @override
  String get splitPercentHint =>
      'Set each person\'s share yourselves. It has to add up to 100 %.';

  @override
  String get splitIncomeHint =>
      'Whoever earns more pays more, in proportion to their net income.';

  @override
  String get splitEqualShareLabel => 'Shared equally';

  @override
  String get splitEqualShareHint => 'Usually 50 %. 0 % goes by room size only.';

  @override
  String get splitEqualShareInvalid => '0 to 100';

  @override
  String get splitRoomLabel => 'Room';

  @override
  String get splitRoomInvalid => 'A size up to 999.9';

  @override
  String get splitPercentLabel => 'Share';

  @override
  String get splitPercentInvalid => '0 to 100, two decimals at most';

  @override
  String splitPercentLeft(String left) {
    return '$left % missing';
  }

  @override
  String splitPercentOver(String over) {
    return '$over % too much';
  }

  @override
  String splitPercentSum(String total) {
    return 'Together: $total %';
  }

  @override
  String get splitPercentTotal => 'The percentages must add up to 100.';

  @override
  String get splitIncomeLabel => 'Net income per month';

  @override
  String get splitIncomeInvalid => 'Up to 500,000';

  @override
  String get splitIncomePrivacy =>
      'Everyone in the flat sees these amounts, and they\'re stored on the server. Rounded numbers are fine.';

  @override
  String get splitLeaveEmpty =>
      'Leave a field empty to leave that person out. People who join later aren\'t included until you add them here.';

  @override
  String get splitNobody => 'Fill in at least one person.';

  @override
  String get splitAmountLabel => 'Amount';

  @override
  String get splitSetByHand => 'set by hand';

  @override
  String get splitHandSetHint =>
      'Type a share to fix it by hand (e.g. a balcony). The rest goes by room size.';

  @override
  String get splitAreaLeaveEmpty =>
      'Leave a row empty to leave someone out. New flatmates count once you add them here.';

  @override
  String get splitHandSetTooMuch =>
      'The shares set by hand are more than the amount.';

  @override
  String get splitHandSetAll =>
      'When everyone is set by hand, the shares must add up to the amount.';

  @override
  String get fixedCostBufferLabel => 'Buffer per person and month';

  @override
  String get fixedCostBufferHint =>
      'Added for everyone who pays something, for example to put money aside for the yearly utilities bill. Leave it empty for none.';

  @override
  String fixedCostBufferEach(String amount) {
    return '+ $amount buffer each';
  }

  @override
  String get fixedCostSplitEqually => 'Split equally';

  @override
  String get fixedCostSplitEquallyHint =>
      'For utilities or internet: everyone pays the same, whatever the flat\'s split says.';

  @override
  String get fixedCostSplitEquallyTag => 'split equally';

  @override
  String get fixedCostsMonthTotal => 'Per month';

  @override
  String get fixedCostsCosts => 'Costs';

  @override
  String fixedCostsPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String fixedCostsNamePays(String name, String amount) {
    return '$name pays $amount a month';
  }

  @override
  String fixedCostsTogether(String amount) {
    return '$amount a month together';
  }

  @override
  String fixedTotalPayTo(String amount, String name) {
    return '$amount to $name';
  }

  @override
  String fixedTotalGets(String amount) {
    return 'gets $amount from the others';
  }

  @override
  String fixedTotalBuffer(String amount) {
    return 'incl. $amount buffer';
  }

  @override
  String fixedSplitIntro(String amount) {
    return 'The costs not marked “split equally” add up to $amount a month. This is how that\'s divided.';
  }

  @override
  String fixedSplitEqualPreview(String amount) {
    return '$amount each a month';
  }

  @override
  String get splitCommonByPercent => 'As a percent';

  @override
  String get splitCommonByArea => 'From flat size';

  @override
  String get splitCommonHint => 'Kitchen, bathroom, hall: shared equally.';

  @override
  String get splitTotalAreaLabel => 'Whole flat';

  @override
  String get splitTotalAreaInvalid => 'A size up to 9,999.9';

  @override
  String splitCommonFromArea(String area, String pct) {
    return '$area m² common space, so $pct % is shared equally.';
  }

  @override
  String splitSummaryCommonPct(String pct) {
    return '$pct % shared equally';
  }

  @override
  String splitSummaryFlatArea(String area) {
    return 'flat $area m²';
  }

  @override
  String historyFixedSplitUpdated(String who) {
    return '$who changed how fixed costs are split';
  }

  @override
  String cleaningScheduleAfterDone(String span) {
    return 'Due again $span after it\'s done';
  }

  @override
  String cleaningScheduleWeekday(String day) {
    return 'Every $day';
  }

  @override
  String cleaningScheduleEveryOn(String every, String day) {
    return '$every on $day';
  }

  @override
  String cleaningScheduleEveryFrom(String every, String day) {
    return '$every, starting on a $day';
  }

  @override
  String cleaningEveryWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String cleaningEveryMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String cleaningSpanDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String cleaningSpanWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String cleaningSpanMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get cleaningIntervalWeeks => 'weeks';

  @override
  String get cleaningIntervalMonths => 'months';

  @override
  String get cleaningIntervalUnitHint =>
      'Tap to switch between days, weeks and months';

  @override
  String get cleaningWeekdayBox => 'On a weekday';

  @override
  String get cleaningIntervalBox => 'Interval';

  @override
  String get cleaningScheduleMissing => 'Pick a weekday, an interval, or both.';

  @override
  String get cleaningSmallTask => 'Small task';

  @override
  String get cleaningSmallTaskHint =>
      'Counts a third in the rotation, e.g. taking out the trash.';

  @override
  String get cleaningDidYouDoIt => 'Did you do it?';

  @override
  String get cleaningYesMe => 'Yes, I did';

  @override
  String get cleaningNoItWas => 'No, it was';

  @override
  String get cleaningWasUp => 'was up';

  @override
  String get splitCommonTitle => 'Common space';

  @override
  String get splitRoomsTitle => 'Rooms';

  @override
  String get ok => 'OK';

  @override
  String tallyRemoveFor(String name) {
    return '−1 for $name';
  }

  @override
  String expenseDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get expenseDeleteBody => 'The balances change for everyone.';

  @override
  String get paymentDeleteTitle => 'Delete this payment?';

  @override
  String paymentDeleteBody(String from, String to, String amount) {
    return '$from paid $to $amount. Without it, the debt is open again.';
  }

  @override
  String get memberNameTitle => 'Name';

  @override
  String get flatmateRemove => 'Remove';

  @override
  String get infoNew => 'New entry';

  @override
  String get infoNoteLabel => 'Note';

  @override
  String get infoNoteHint =>
      'The first line is the title. Links and e-mail addresses can be tapped.';

  @override
  String infoDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get infoDeleteBody =>
      'It is removed on every device that gets the flat info from you.';

  @override
  String get infoEmptyTitle => 'Nothing here yet';

  @override
  String get infoEmptyBody =>
      'Keep the Wi-Fi, door codes and the landlord\'s number here, for everyone in the flat.';

  @override
  String get infoAddNote => 'Add note';

  @override
  String get infoCopy => 'Copy';

  @override
  String infoImportSummary(int added, int changed, int removed) {
    return 'New: $added Changed: $changed Removed: $removed';
  }

  @override
  String get infoImportNothing => 'Nothing new in this file.';

  @override
  String get infoPrivacyWeb =>
      'In the browser this protection is weaker than in the app.';

  @override
  String get vaultAskButton => 'Get the flat info from flatmates';

  @override
  String get vaultAskTitle => 'Enter the address';

  @override
  String get vaultAskBody =>
      'Type the flat\'s address. A flatmate checks it and sends you the flat info.';

  @override
  String get vaultAskNobody =>
      'None of your flatmates has the app yet. Once one has, ask again.';

  @override
  String get vaultWaitingTitle => 'Waiting for a flatmate';

  @override
  String vaultWaitingBody(String fingerprint) {
    return 'A flatmate needs to confirm. If they ask, your device code is $fingerprint.';
  }

  @override
  String get vaultDeclinedTitle => 'A flatmate declined';

  @override
  String get vaultDeclinedBody =>
      'Check the address with your flatmates and try again.';

  @override
  String get vaultTryAgain => 'Try again';

  @override
  String vaultRequestTitle(String name) {
    return '$name asks for the flat info';
  }

  @override
  String vaultRequestTyped(String address) {
    return 'Address typed: $address';
  }

  @override
  String vaultRequestDevice(String fingerprint) {
    return 'Device code: $fingerprint. It should match the one on their screen.';
  }

  @override
  String get vaultSend => 'Send';

  @override
  String get vaultDecline => 'Decline';

  @override
  String get vaultSomeone => 'A flatmate';

  @override
  String vaultReceived(int added, int changed, int removed) {
    return 'Updated from flatmates. New: $added Changed: $changed Removed: $removed';
  }

  @override
  String get vaultStaleTitle => 'New invitation code';

  @override
  String get vaultStaleBody =>
      'A flatmate made a new invitation code. Type it here to keep the flat info in sync with everyone.';

  @override
  String get vaultStaleUse => 'Use code';

  @override
  String get vaultStaleWrong =>
      'That isn\'t this flat\'s current invitation code.';

  @override
  String get cleaningHistoryTitle => 'Who did what';

  @override
  String get cleaningHistoryOpen => 'History';

  @override
  String get cleaningHistory4Weeks => '4 weeks';

  @override
  String get cleaningHistory3Months => '3 months';

  @override
  String get cleaningHistoryYear => '1 year';

  @override
  String get cleaningHistoryEmpty => 'Nothing done in this period yet.';

  @override
  String cleaningHistoryTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String cleaningHistoryHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'helped out $count×',
      one: 'helped out once',
    );
    return '$_temp0';
  }

  @override
  String cleaningHistoryShare(String share, String fair) {
    return '$share fair $fair';
  }

  @override
  String cleaningHistoryFor(String name) {
    return 'for $name';
  }

  @override
  String get cleaningHistoryOthers => 'Others';

  @override
  String get cleaningHistoryInfo => 'How tasks are shared';

  @override
  String get cleaningHistoryInfoAssign =>
      'Each task goes to whoever has done the least compared with their fair share over the last 4 weeks.';

  @override
  String get cleaningHistoryInfoFair =>
      'Fair share: every task done is split equally among everyone who was home that day. Days you\'re away count neither way.';

  @override
  String get cleaningHistoryInfoSmall =>
      'A small task counts a third of a normal one.';

  @override
  String get cleaningHistoryInfoTie =>
      'On a tie, it goes to whoever did that task longest ago, so every task takes turns.';

  @override
  String get cleaningHistoryInfoForget =>
      'Anything older than 4 weeks no longer counts. A missed or covered month evens out, then everyone starts fresh.';

  @override
  String get cleaningHistoryInfoChart =>
      'This chart can look further back: it shows how much each person did next to their fair share, and who helped out for others. Pool plans have no assignments, but they count here too.';

  @override
  String get flatDeletedTitle => 'Flat deleted';

  @override
  String get flatDeletedBody =>
      'The flat and everything in it is gone. You can create a new flat or join another one.';

  @override
  String get errorFlatDeleted => 'This flat was deleted.';

  @override
  String get deleteFlatAction => 'Delete flat';

  @override
  String get deleteFlatAskAction => 'Ask to delete the flat';

  @override
  String deleteFlatConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteFlatConfirmBody =>
      'Everything in it is deleted: to-dos, money, Putzplan and flat info.';

  @override
  String get deleteFlatContinue => 'Continue';

  @override
  String get deleteFlatPermanentTitle => 'This is permanent';

  @override
  String get deleteFlatPermanentBody =>
      'The flat is deleted for everyone and can\'t be restored. Export the flat info first if you want to keep it.';

  @override
  String get deleteFlatForGood => 'Delete for good';

  @override
  String get deleteFlatAskTitle => 'Ask your flatmates?';

  @override
  String get deleteFlatAskBody =>
      'The flat is deleted as soon as one flatmate confirms. If nobody does within 7 days, the request lapses.';

  @override
  String get deleteFlatAsk => 'Ask';

  @override
  String deletionTheirsTitle(String name) {
    return '$name wants to delete the flat';
  }

  @override
  String deletionTheirsBody(String date) {
    return 'Everything is deleted for everyone: to-dos, money, Putzplan and flat info. If nobody confirms, the request lapses on $date.';
  }

  @override
  String get deletionMineTitle => 'You asked to delete the flat';

  @override
  String deletionMineBody(String date) {
    return 'It is deleted as soon as a flatmate confirms. Otherwise the request lapses on $date.';
  }

  @override
  String get deletionKeep => 'Keep';

  @override
  String get deletionWithdraw => 'Withdraw';

  @override
  String get deletionConfirm => 'Delete';

  @override
  String get deletionSomeone => 'A flatmate';

  @override
  String nameTaken(String name) {
    return 'Someone is already called $name. Add an initial or a nickname so you can be told apart.';
  }

  @override
  String get nameIsYours =>
      'That\'s your own name. Enter another flatmate here.';

  @override
  String nameUnclaimed(String name) {
    return '$name is already on the list. If that\'s you, pick your name above; otherwise add an initial or a nickname.';
  }

  @override
  String get errorNameTaken =>
      'Someone in the flat already has this name. Add an initial or a nickname so you can be told apart.';

  @override
  String get fairGuessTitle => 'Before you look';

  @override
  String get fairGuessQuestion =>
      'Over the last 4 weeks, how much of the cleaning do you think you did?';

  @override
  String get fairGuessMore => 'More than my share';

  @override
  String get fairGuessFair => 'About my fair share';

  @override
  String get fairGuessLess => 'Less than my share';

  @override
  String get fairGuessNote =>
      'Only this phone keeps your guess. We\'ll ask again in about a month.';

  @override
  String get fairGuessSkip => 'Skip';

  @override
  String fairGuessYours(String guess) {
    return 'Your guess: $guess';
  }

  @override
  String get fairGuessRight => 'Spot on';

  @override
  String fairGuessWrong(String actual) {
    return 'Not quite: $actual';
  }

  @override
  String get fairActualMore => 'you did more than your share';

  @override
  String get fairActualFair => 'you did about your fair share';

  @override
  String get fairActualLess => 'you did less than your share';

  @override
  String joinSignInHint(String name) {
    return 'This device signs in as $name. You stay signed in on your other devices.';
  }

  @override
  String get signOutAction => 'Sign out on this device';

  @override
  String get signOutHint => 'You stay in the flat and on your other devices.';

  @override
  String get signOutConfirmTitle => 'Sign out on this device?';

  @override
  String get signOutConfirmBody =>
      'This device forgets the flat and its flat info. You stay in the flat and signed in on your other devices. To sign in here again, open the invitation and pick your name.';

  @override
  String get signOutConfirm => 'Sign out';

  @override
  String memberLogins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Signed in on $count devices',
      one: 'Signed in on 1 device',
    );
    return '$_temp0';
  }

  @override
  String get fixedChartTitle => 'How it adds up';

  @override
  String get fixedChartIntro =>
      'Each bar is one person\'s month. The costs are in the same order in every bar.';

  @override
  String get fixedChartBuffer => 'Buffer';

  @override
  String fixedChartCommonPart(String amount) {
    return '$amount shared equally';
  }

  @override
  String fixedChartRoomPart(String amount, String size) {
    return '$amount for the room ($size m²)';
  }

  @override
  String fixedChartPercent(String pct) {
    return '$pct % share';
  }

  @override
  String fixedChartIncome(String pct) {
    return '$pct % by income';
  }

  @override
  String fixedChartSegment(String cost, String amount) {
    return '$cost: $amount';
  }

  @override
  String get notifySetting => 'Notifications';

  @override
  String get notifySettingHint =>
      'In the morning: Putzplan tasks due today or tomorrow, or running late, and new important to-dos. Plus a thank-you when someone else finishes a task.';

  @override
  String get notifySettingHintWeb =>
      'A thank-you when someone else finishes a task, and new important to-dos, while this tab is open. Morning reminders work in the Android and iOS app.';

  @override
  String get notifyDenied =>
      'Notifications are blocked. Allow them in your device or browser settings.';

  @override
  String get notifyChannel => 'Reminders';

  @override
  String get notifyReminderTitle => 'Putzplan tasks are up';

  @override
  String get notifyReminderTitleTomorrow => 'Putzplan tasks tomorrow';

  @override
  String notifyTomorrow(String tasks) {
    return 'Tomorrow: $tasks';
  }

  @override
  String notifyDueToday(String tasks) {
    return 'Your turn today: $tasks';
  }

  @override
  String notifyOverdue(String tasks) {
    return 'Still open: $tasks';
  }

  @override
  String notifyUpForGrabs(String tasks) {
    return 'Up for grabs: $tasks';
  }

  @override
  String notifyDoneTitle(String task) {
    return '$task is done';
  }

  @override
  String notifyThanks1(String name) {
    return 'Thanks to $name, that\'s off the list.';
  }

  @override
  String notifyThanks2(String name) {
    return '$name took care of it. Nice teamwork!';
  }

  @override
  String notifyThanks3(String name) {
    return 'Done by $name. The flat says thank you.';
  }

  @override
  String notifyThanks4(String name) {
    return '$name did it. One less thing for everyone.';
  }

  @override
  String notifyThanks5(String name) {
    return 'Big thanks to $name!';
  }

  @override
  String notifyThanks6(String name) {
    return '$name did it, so the flat is a bit cleaner.';
  }

  @override
  String get notifyDoneManyTitle => 'The flat is a bit cleaner';

  @override
  String notifyDoneBy(String name, String tasks) {
    return '$name did $tasks';
  }

  @override
  String notifyTodoTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New important to-dos',
      one: 'New important to-do',
    );
    return '$_temp0';
  }

  @override
  String notifyDidItForYou(String name) {
    return '$name did it for you. Maybe say thanks?';
  }

  @override
  String get vaultRequestCheck =>
      'Is that your flat\'s address? Only send if you know it\'s them.';

  @override
  String get cleaningClearWeekday => 'Clear the weekday';

  @override
  String get cleaningClearInterval => 'Clear the interval';

  @override
  String get cleaningScheduleAll => 'When, for all';

  @override
  String get cleaningScheduleAllTitle => 'When, for all tasks';

  @override
  String get cleaningScheduleAllHint =>
      'Sets the weekday and interval of every ticked task at once. You can still change single tasks afterwards.';

  @override
  String get cleaningDoneByWho => 'Done by';

  @override
  String get awayLeaves => 'Leaves';

  @override
  String get awayToday => 'Today';

  @override
  String get awayBackOn => 'Back on';

  @override
  String get awayPickDay => 'Pick a day';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get backupExportAction => 'Export a backup';

  @override
  String get backupExportHint =>
      'The whole flat as a file: to-dos, cleaning, money and flat info. Not encrypted.';

  @override
  String get backupExportTitle => 'Export a backup?';

  @override
  String get backupExportBody =>
      'The file holds this flat’s to-dos, cleaning plans, tallies, money and flat info. It is not encrypted: anyone who gets it can read the passwords in the flat info.';

  @override
  String get backupExport => 'Export';

  @override
  String get backupImportAction => 'Restore a backup';

  @override
  String get backupImportHint =>
      'Replaces the to-dos, cleaning and money here. Also for moving the flat to another server.';

  @override
  String get backupImportTitle => 'Restore this backup?';

  @override
  String backupImportBody(String date) {
    return 'It replaces the to-dos, cleaning plans, tallies and money here with the backup from $date. Flatmates are matched by name and nobody is removed. The flat info is merged with the notes here.';
  }

  @override
  String get backupImport => 'Restore';

  @override
  String get backupImportInvalid => 'This is not a Flatzhare backup.';

  @override
  String get backupInfoTitle => 'Import flat info?';

  @override
  String backupRestored(
    int todos,
    int plans,
    int tallies,
    int expenses,
    int fixedCosts,
  ) {
    return 'Backup restored.\n\nTo-dos: $todos\nCleaning plans: $plans\nTallies: $tallies\nExpenses: $expenses\nFixed costs: $fixedCosts';
  }

  @override
  String backupMembersAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flatmates were added by name.',
      one: '1 flatmate was added by name.',
    );
    return '$_temp0';
  }

  @override
  String serverLabel(String host) {
    return 'Server: $host';
  }

  @override
  String get serverTitle => 'Server';

  @override
  String get serverBody =>
      'Flatzhare can run on your own server. Enter the address of its API. Everyone in a flat uses the same server; invite links bring flatmates to it.';

  @override
  String get serverFieldLabel => 'API address';

  @override
  String get serverFieldHelper => 'Leave empty for the default server.';

  @override
  String get serverUse => 'Use';

  @override
  String get serverInvalid => 'Enter an https:// address.';

  @override
  String get serverUnreachable =>
      'No Flatzhare server answers at this address. A self-hosted server must also allow this app\'s web address (CORS).';

  @override
  String inviteServerNote(String host) {
    return 'This flat is on the server $host. Invite links lead there; whoever types the code picks this server under \"Server\" first.';
  }

  @override
  String vaultOfferTitle(String name) {
    return '$name sent you the flat info';
  }

  @override
  String vaultOfferEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String vaultOfferCheck(String name) {
    return 'Is $name one of your flatmates? Only take it if you\'re sure: from now on, your device trusts updates from their devices.';
  }

  @override
  String get vaultOfferTake => 'Take it';

  @override
  String get vaultOfferRefuse => 'Not my flatmate';

  @override
  String vaultOfferDevice(String fingerprint) {
    return 'Device code: $fingerprint. It should match the one in their Flat info tab.';
  }

  @override
  String infoSyncedWith(String names) {
    return 'Synced with $names';
  }

  @override
  String get infoNotSynced => 'Not synced';

  @override
  String infoDeviceCode(String code) {
    return 'Only on devices. Your device code: $code';
  }

  @override
  String get infoAboutTooltip => 'About flat info';

  @override
  String get infoAboutTitle => 'How flat info stays private';

  @override
  String get infoAboutDevices =>
      'Flat info is encrypted and kept only on your devices. The server never sees it.';

  @override
  String get infoAboutSync =>
      'Changes go to every synced device on their own. The server only passes on sealed copies and deletes them within a day.';

  @override
  String get infoAboutJoin =>
      'A new flatmate asks with the flat\'s address. Someone whose device is synced checks it and sends the info by hand.';

  @override
  String get infoAboutCode =>
      'Each device has a code. Compare it on both screens before you send or take the flat info.';

  @override
  String get tallyShortWeek => 'This week';

  @override
  String get tallyShortMonth => 'This month';

  @override
  String get tallyShortRollingWeek => 'Last 7 days';

  @override
  String get tallyShortRollingMonth => 'Last 4 weeks';

  @override
  String tallyShortSinceReset(String start) {
    return 'Since $start';
  }

  @override
  String get tallyHint => 'Tap a box to add a mark, hold it to take one back.';

  @override
  String get tallyShares => 'Who did how much';

  @override
  String get tallySharesFair => 'Fair means the same for everyone in the flat.';

  @override
  String tallyMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks',
      one: '1 mark',
    );
    return '$_temp0';
  }
}
