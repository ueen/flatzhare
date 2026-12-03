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
  String get tabComingSoon => 'Coming soon';

  @override
  String get tabComingSoonBody =>
      'This tab arrives in a later build. Pull down to refresh the flat.';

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
  String get createCodeExpired =>
      'That code ran out. Here is a new one, tap Create flat again.';

  @override
  String get joinTitle => 'Join a flat';

  @override
  String get joinBody =>
      'Ask a flatmate for the invitation code. It\'s four words, like tulip-otter-maple-crane.';

  @override
  String get flatCodeLabel => 'Invitation code';

  @override
  String get flatCodeHint => 'tulip-otter-maple-crane';

  @override
  String get flatCodeInvalid => 'An invitation code is four words.';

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
  String get inviteCopied => 'Invitation code copied';

  @override
  String inviteShareText(String code, String link) {
    return 'Join our flat on Flatzhare with the code $code or this link $link';
  }

  @override
  String inviteShareTextNoLink(String code) {
    return 'Join our flat on Flatzhare with the code $code';
  }

  @override
  String get done => 'Done';

  @override
  String get settingsTitle => 'Flat settings';

  @override
  String get settingsFlat => 'Flat';

  @override
  String get settingsMe => 'You';

  @override
  String get settingsMembers => 'Members';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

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
  String get rotated => 'New invitation code is active';

  @override
  String get memberYou => 'you';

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
  String get awayNoDates => 'Until I\'m back';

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
      'This device loses access. You can join again with the invitation code.';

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
  String get todoDeleted => 'To-do deleted';

  @override
  String get undo => 'Undo';

  @override
  String todoMetaAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get todoMetaAddedByMe => 'Added by you';

  @override
  String todoMetaDoneBy(String name) {
    return 'Done by $name';
  }

  @override
  String get todoMetaDoneByMe => 'Done by you';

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
  String get cleaningWhoIsHomeHint =>
      'Away members get no cleaning tasks. Anyone can set this for anyone, e.g. when a flatmate forgot.';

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
  String get expenseDate => 'Date';

  @override
  String get expenseBookedHint =>
      'Booked automatically from a fixed cost. Changes here only affect this period.';

  @override
  String get expenseDeleted => 'Expense deleted';

  @override
  String expensePaidByName(String name) {
    return 'paid by $name';
  }

  @override
  String expenseYourShare(String amount) {
    return 'your share $amount';
  }

  @override
  String get paymentDeleted => 'Payment deleted';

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
  String get moneyAllSquare => 'All square, nobody owes anything.';

  @override
  String get moneyExpensesAndPayments => 'Expenses and payments';

  @override
  String get moneyHistoryTitle => 'History';

  @override
  String get moneyHistoryHint => 'Who added, changed or deleted what';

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
  String transferYouPay(String name, String amount) {
    return 'You pay $name $amount';
  }

  @override
  String transferPaysYou(String name, String amount) {
    return '$name pays you $amount';
  }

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
  String get settleDone => 'Payment recorded';

  @override
  String get fixedCostsTitle => 'Fixed costs';

  @override
  String get fixedCostsIntro =>
      'Rent, internet and the like. They\'re kept apart from the balances: each month everyone pays their part to whoever pays the bill.';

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
  String get fixedCostActive => 'Active';

  @override
  String get fixedCostActiveHint => 'Counted every month.';

  @override
  String get fixedCostPausedHint =>
      'Left out of everyone\'s monthly amount while paused.';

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
  String get historyYou => 'You';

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
  String get cleaningYou => 'You';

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
  String get cleaningSomeoneElseDidIt => 'Someone else did it';

  @override
  String get cleaningWhoDidIt => 'Who did it?';

  @override
  String get cleaningTakeOver => 'Take it over';

  @override
  String get cleaningTakeOverHint => 'It\'s assigned to you instead.';

  @override
  String get cleaningHandOver => 'Hand over to someone else';

  @override
  String get cleaningHandOverTo => 'Hand over to';

  @override
  String get cleaningUndoDone => 'Undo “done”';

  @override
  String get cleaningNeverDone => 'Not done yet';

  @override
  String get cleaningNobodyHome => 'Nobody at home';

  @override
  String cleaningDoneSnack(String task) {
    return '$task done';
  }

  @override
  String cleaningDoneBy(String name, String day) {
    return 'Done by $name, $day';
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
  String cleaningScheduleWeekdays(int n, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n weeks on $days',
      one: 'Weekly on $days',
    );
    return '$_temp0';
  }

  @override
  String get cleaningEffort1 => 'Very light';

  @override
  String get cleaningEffort2 => 'Light';

  @override
  String get cleaningEffort3 => 'Medium';

  @override
  String get cleaningEffort4 => 'Heavy';

  @override
  String get cleaningEffort5 => 'Very heavy';

  @override
  String cleaningEffortLabel(String effort) {
    return 'Effort $effort';
  }

  @override
  String cleaningEffortShort(String effort) {
    return 'effort $effort';
  }

  @override
  String get cleaningEffortHelp =>
      'Heavier tasks count more. Over time everyone at home ends up with about the same total effort. Days away don\'t count.';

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
  String get cleaningScheduleIntervalLabel => 'Every N days';

  @override
  String get cleaningScheduleWeekdaysLabel => 'On weekdays';

  @override
  String get cleaningIntervalLabel => 'Every';

  @override
  String get cleaningIntervalSuffix => 'days';

  @override
  String get cleaningIntervalHelp => 'Counted from the day it was last done.';

  @override
  String get cleaningIntervalInvalid => 'Enter a number from 1 to 365.';

  @override
  String get cleaningWeekdaysMissing => 'Pick at least one day.';

  @override
  String get cleaningRepeatLabel => 'Repeat';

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
  String get cleaningNextDue => 'Next due';

  @override
  String get cleaningChangeDate => 'Change';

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
  String get tallyHint => 'Tap + when someone did it.';

  @override
  String get tallyEmpty => 'No tally yet';

  @override
  String get tallyHelp =>
      'Add a mark each time someone does a small chore, like emptying the dishwasher. The count starts again every week or month.';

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
  String tallyMarked(String tally, String name) {
    return '+1 for $name in $tally';
  }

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
  String get todoMoveOnlyInGroup =>
      'Priority items stay on top. Tap the ! icon to change that.';

  @override
  String get flatmatesLabel => 'Who else lives here?';

  @override
  String get flatmatesHint => 'A flatmate\'s name';

  @override
  String get flatmatesHelper =>
      'They count in money and cleaning right away, and pick their name when they join.';

  @override
  String get flatmateAdd => 'Add';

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
  String get joinAlreadyJoined =>
      'Someone already joined with that name. Pick again.';

  @override
  String get memberNotJoined => 'Hasn\'t joined yet';

  @override
  String get addFlatmate => 'Add flatmate';

  @override
  String flatmateAdded(String name) {
    return '$name added. Send them the invitation code.';
  }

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
  String get splitAreaHint =>
      'Part of it is shared equally for the kitchen, bathroom and hall. The rest goes by the size of each person\'s room.';

  @override
  String get splitPercentHint =>
      'Set each person\'s share yourselves. It has to add up to 100 %.';

  @override
  String get splitIncomeHint =>
      'Whoever earns more pays more, in proportion to their net income.';

  @override
  String get splitEqualShareLabel => 'Shared equally';

  @override
  String get splitEqualShareHint =>
      'For the rooms everyone uses. 50 % is common; set 0 % to go by room size only.';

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
      'Share and amount show what each person pays. Type in one of them to set it by hand, for a balcony or a room that\'s also an office. The others share the rest by room size.';

  @override
  String get splitAreaLeaveEmpty =>
      'Leave all of a person\'s fields empty to leave them out. People who join later aren\'t included until you add them here.';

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
  String get fixedCostsCosts => 'Costs';

  @override
  String get fixedCostsEachMonth => 'Each month';

  @override
  String fixedCostsPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String fixedCostsYouPay(String amount) {
    return 'You pay $amount a month';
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
  String get splitCommonHint =>
      'Kitchen, bathroom and hall are shared equally. Give their part as a percent, or enter the size of the whole flat and it\'s worked out from the rooms.';

  @override
  String get splitTotalAreaLabel => 'Whole flat';

  @override
  String get splitTotalAreaInvalid => 'A size up to 9,999.9';

  @override
  String splitCommonFromArea(String area, String pct) {
    return 'Common space $area m², so $pct % is shared equally.';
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
}
