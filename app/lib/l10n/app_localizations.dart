import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Flatzhare'**
  String get appTitle;

  /// No description provided for @tabTodos.
  ///
  /// In en, this message translates to:
  /// **'To-dos'**
  String get tabTodos;

  /// No description provided for @tabCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get tabCleaning;

  /// No description provided for @tabMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get tabMoney;

  /// No description provided for @tabInfo.
  ///
  /// In en, this message translates to:
  /// **'Flat info'**
  String get tabInfo;

  /// No description provided for @tabComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get tabComingSoon;

  /// No description provided for @tabComingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This tab arrives in a later build. Pull down to refresh the flat.'**
  String get tabComingSoonBody;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'To-dos, cleaning plan, money and shared flat info (Wi-Fi, codes, contacts) for your flat. No accounts, no fuss.'**
  String get welcomeTagline;

  /// No description provided for @welcomeCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a flat'**
  String get welcomeCreate;

  /// No description provided for @welcomeJoin.
  ///
  /// In en, this message translates to:
  /// **'Join with a flat code'**
  String get welcomeJoin;

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a flat'**
  String get createTitle;

  /// No description provided for @createBody.
  ///
  /// In en, this message translates to:
  /// **'Flatzhare picks a 4-word code for your flat. It\'s the flat\'s name, and your flatmates join with it.'**
  String get createBody;

  /// No description provided for @yourNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourNameLabel;

  /// No description provided for @yourNameHint.
  ///
  /// In en, this message translates to:
  /// **'How your flatmates know you'**
  String get yourNameHint;

  /// No description provided for @createAction.
  ///
  /// In en, this message translates to:
  /// **'Create flat'**
  String get createAction;

  /// No description provided for @createCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your flat code'**
  String get createCodeLabel;

  /// No description provided for @createCodeNew.
  ///
  /// In en, this message translates to:
  /// **'Other words'**
  String get createCodeNew;

  /// No description provided for @createCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'That code ran out. Here is a new one, tap Create flat again.'**
  String get createCodeExpired;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a flat'**
  String get joinTitle;

  /// No description provided for @joinBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a flatmate for the flat code: four words, like tulip-otter-maple-crane.'**
  String get joinBody;

  /// No description provided for @flatCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Flat code'**
  String get flatCodeLabel;

  /// No description provided for @flatCodeHint.
  ///
  /// In en, this message translates to:
  /// **'tulip-otter-maple-crane'**
  String get flatCodeHint;

  /// No description provided for @flatCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'A flat code is four words.'**
  String get flatCodeInvalid;

  /// No description provided for @joinAction.
  ///
  /// In en, this message translates to:
  /// **'Join flat'**
  String get joinAction;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in.'**
  String get fieldRequired;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite flatmates'**
  String get inviteTitle;

  /// No description provided for @inviteWelcome.
  ///
  /// In en, this message translates to:
  /// **'Your flat is ready'**
  String get inviteWelcome;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this code can join the flat. Share it only with your flatmates.'**
  String get inviteBody;

  /// No description provided for @inviteShare.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get inviteShare;

  /// No description provided for @inviteCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get inviteCopy;

  /// No description provided for @inviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Flat code copied'**
  String get inviteCopied;

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'Join our flat on Flatzhare with the code {code}: {link}'**
  String inviteShareText(String code, String link);

  /// No description provided for @inviteShareTextNoLink.
  ///
  /// In en, this message translates to:
  /// **'Join our flat on Flatzhare with the code {code}'**
  String inviteShareTextNoLink(String code);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Flat settings'**
  String get settingsTitle;

  /// No description provided for @settingsFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get settingsFlat;

  /// No description provided for @settingsMe.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get settingsMe;

  /// No description provided for @settingsMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get settingsMembers;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @inviteAction.
  ///
  /// In en, this message translates to:
  /// **'Invite flatmates'**
  String get inviteAction;

  /// No description provided for @rotateAction.
  ///
  /// In en, this message translates to:
  /// **'New flat code'**
  String get rotateAction;

  /// No description provided for @rotateHint.
  ///
  /// In en, this message translates to:
  /// **'Old invite links stop working. Members stay in the flat.'**
  String get rotateHint;

  /// No description provided for @rotateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a new flat code?'**
  String get rotateConfirmTitle;

  /// No description provided for @rotateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The current code and invite links stop working right away. Nobody is removed from the flat.'**
  String get rotateConfirmBody;

  /// No description provided for @rotateConfirm.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get rotateConfirm;

  /// No description provided for @rotated.
  ///
  /// In en, this message translates to:
  /// **'New flat code is active'**
  String get rotated;

  /// No description provided for @memberYou.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get memberYou;

  /// No description provided for @memberAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get memberAway;

  /// No description provided for @memberAwayUntil.
  ///
  /// In en, this message translates to:
  /// **'Away until {date}'**
  String memberAwayUntil(String date);

  /// No description provided for @memberAwayRange.
  ///
  /// In en, this message translates to:
  /// **'Away {from} – {until}'**
  String memberAwayRange(String from, String until);

  /// No description provided for @memberAwayFrom.
  ///
  /// In en, this message translates to:
  /// **'Away from {date}'**
  String memberAwayFrom(String date);

  /// No description provided for @memberRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from flat'**
  String get memberRemove;

  /// No description provided for @removeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeConfirmTitle(String name);

  /// No description provided for @removeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Their device loses access to the flat. They can rejoin with the flat code, so make a new code if needed.'**
  String get removeConfirmBody;

  /// No description provided for @removeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeConfirm;

  /// No description provided for @awayTitle.
  ///
  /// In en, this message translates to:
  /// **'I\'m out of the flat'**
  String get awayTitle;

  /// No description provided for @awaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No cleaning tasks while you\'re away.'**
  String get awaySubtitle;

  /// No description provided for @awayPickDates.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get awayPickDates;

  /// No description provided for @awayNoDates.
  ///
  /// In en, this message translates to:
  /// **'Until I\'m back'**
  String get awayNoDates;

  /// No description provided for @awayDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'How long are you away?'**
  String get awayDialogTitle;

  /// No description provided for @awayDialogBody.
  ///
  /// In en, this message translates to:
  /// **'With an end date, you\'re back automatically on that day.'**
  String get awayDialogBody;

  /// No description provided for @leaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave flat'**
  String get leaveAction;

  /// No description provided for @leaveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this flat?'**
  String get leaveConfirmTitle;

  /// No description provided for @leaveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This device loses access. You can join again with the flat code.'**
  String get leaveConfirmBody;

  /// No description provided for @leaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveConfirm;

  /// No description provided for @todosEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do'**
  String get todosEmptyTitle;

  /// No description provided for @todosEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add the first to-do for the flat.'**
  String get todosEmptyBody;

  /// No description provided for @todoNew.
  ///
  /// In en, this message translates to:
  /// **'New to-do'**
  String get todoNew;

  /// No description provided for @todoEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit to-do'**
  String get todoEdit;

  /// No description provided for @todoTextLabel.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get todoTextLabel;

  /// No description provided for @todoPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get todoPriority;

  /// No description provided for @todoMarkPriority.
  ///
  /// In en, this message translates to:
  /// **'Mark as priority'**
  String get todoMarkPriority;

  /// No description provided for @todoUnmarkPriority.
  ///
  /// In en, this message translates to:
  /// **'Remove priority'**
  String get todoUnmarkPriority;

  /// No description provided for @todoFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get todoFor;

  /// No description provided for @todoForAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get todoForAnyone;

  /// No description provided for @todoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get todoAdd;

  /// No description provided for @todoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get todoDelete;

  /// No description provided for @todoDeleted.
  ///
  /// In en, this message translates to:
  /// **'To-do deleted'**
  String get todoDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @todoMetaFor.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String todoMetaFor(String name);

  /// No description provided for @todoMetaForMe.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get todoMetaForMe;

  /// No description provided for @todoMetaAddedBy.
  ///
  /// In en, this message translates to:
  /// **'added by {name}'**
  String todoMetaAddedBy(String name);

  /// No description provided for @todoMetaAddedByMe.
  ///
  /// In en, this message translates to:
  /// **'added by you'**
  String get todoMetaAddedByMe;

  /// No description provided for @todoMetaDoneBy.
  ///
  /// In en, this message translates to:
  /// **'Done by {name}'**
  String todoMetaDoneBy(String name);

  /// No description provided for @todoMetaDoneByMe.
  ///
  /// In en, this message translates to:
  /// **'Done by you'**
  String get todoMetaDoneByMe;

  /// No description provided for @todosDone.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String todosDone(int count);

  /// No description provided for @todosDoneHint.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Done to-dos are cleared after 1 day.} other{Done to-dos are cleared after {days} days.}}'**
  String todosDoneHint(int days);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'This device is no longer a member of the flat.'**
  String get errorUnauthorized;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'No flat with this code. Check the four words.'**
  String get errorCodeNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this just now. It has been refreshed, please try again.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check your input.'**
  String get errorValidation;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get errorRateLimited;

  /// No description provided for @errorUpdateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please update Flatzhare to keep using it.'**
  String get errorUpdateRequired;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server.'**
  String get errorServer;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing the last saved state.'**
  String get offlineBanner;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
