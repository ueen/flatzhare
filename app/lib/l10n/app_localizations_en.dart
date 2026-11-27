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
      'To-dos, cleaning plan, money and shared flat info (Wi-Fi, codes, contacts) for your flat. No accounts, no fuss.';

  @override
  String get welcomeCreate => 'Create a flat';

  @override
  String get welcomeJoin => 'Join with a flat code';

  @override
  String get createTitle => 'Create a flat';

  @override
  String get createBody =>
      'Flatzhare picks a 4-word code for your flat. It\'s the flat\'s name, and your flatmates join with it.';

  @override
  String get yourNameLabel => 'Your name';

  @override
  String get yourNameHint => 'How your flatmates know you';

  @override
  String get createAction => 'Create flat';

  @override
  String get createCodeLabel => 'Your flat code';

  @override
  String get createCodeNew => 'Other words';

  @override
  String get createCodeExpired =>
      'That code ran out. Here is a new one, tap Create flat again.';

  @override
  String get joinTitle => 'Join a flat';

  @override
  String get joinBody =>
      'Ask a flatmate for the flat code: four words, like tulip-otter-maple-crane.';

  @override
  String get flatCodeLabel => 'Flat code';

  @override
  String get flatCodeHint => 'tulip-otter-maple-crane';

  @override
  String get flatCodeInvalid => 'A flat code is four words.';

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
  String get inviteCopied => 'Flat code copied';

  @override
  String inviteShareText(String code, String link) {
    return 'Join our flat on Flatzhare with the code $code: $link';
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
  String get rotateAction => 'New flat code';

  @override
  String get rotateHint =>
      'Old invite links stop working. Members stay in the flat.';

  @override
  String get rotateConfirmTitle => 'Make a new flat code?';

  @override
  String get rotateConfirmBody =>
      'The current code and invite links stop working right away. Nobody is removed from the flat.';

  @override
  String get rotateConfirm => 'New code';

  @override
  String get rotated => 'New flat code is active';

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
    return 'Away $from – $until';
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
      'Their device loses access to the flat. They can rejoin with the flat code, so make a new code if needed.';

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
      'This device loses access. You can join again with the flat code.';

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
      other: 'Done · cleared after $days days',
      one: 'Done · cleared after 1 day',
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
  String get offlineBanner => 'Offline: showing the last saved state.';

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
  String get cleaningPlanSoon =>
      'The cleaning plan itself arrives in a later build.';
}
