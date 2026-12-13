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

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Share to-dos, the cleaning plan, money and flat info like the Wi-Fi password with your flatmates. You don\'t need an account.'**
  String get welcomeTagline;

  /// No description provided for @welcomeCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a flat'**
  String get welcomeCreate;

  /// No description provided for @welcomeJoin.
  ///
  /// In en, this message translates to:
  /// **'Join with an invitation code'**
  String get welcomeJoin;

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a flat'**
  String get createTitle;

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
  /// **'Your invitation code'**
  String get createCodeLabel;

  /// No description provided for @createCodeNew.
  ///
  /// In en, this message translates to:
  /// **'Other words'**
  String get createCodeNew;

  /// No description provided for @createCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'Another flat already has these words. Here are new ones, tap Create flat again.'**
  String get createCodeTaken;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a flat'**
  String get joinTitle;

  /// No description provided for @joinBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a flatmate for the invitation code. It\'s four words, like tulip-otter-mango-crane.'**
  String get joinBody;

  /// No description provided for @flatCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get flatCodeLabel;

  /// No description provided for @flatCodeHint.
  ///
  /// In en, this message translates to:
  /// **'tulip-otter-mango-crane'**
  String get flatCodeHint;

  /// No description provided for @flatCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'An invitation code is four words.'**
  String get flatCodeInvalid;

  /// No description provided for @flatCodeUnknownWords.
  ///
  /// In en, this message translates to:
  /// **'Not in the word list: {words}. Check the spelling.'**
  String flatCodeUnknownWords(String words);

  /// No description provided for @inviteSecuring.
  ///
  /// In en, this message translates to:
  /// **'Securing the invitation code…'**
  String get inviteSecuring;

  /// No description provided for @inviteChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the invitation code…'**
  String get inviteChecking;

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

  /// No description provided for @inviteCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get inviteCopyLink;

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'Join our flat on Flatzhare with the code {code} or this link {link}'**
  String inviteShareText(String code, String link);

  /// No description provided for @inviteShareTextNoLink.
  ///
  /// In en, this message translates to:
  /// **'Join our flat on Flatzhare with the code {code}'**
  String inviteShareTextNoLink(String code);

  /// No description provided for @inviteUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'This device doesn\'t know the code'**
  String get inviteUnknownTitle;

  /// No description provided for @inviteUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'The invitation code is only kept on your devices, never on the server. Ask a flatmate for it, or make a new one. The old code then stops working.'**
  String get inviteUnknownBody;

  /// No description provided for @inviteUnknownShort.
  ///
  /// In en, this message translates to:
  /// **'Invitation code not on this device'**
  String get inviteUnknownShort;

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

  /// No description provided for @settingsMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get settingsMembers;

  /// No description provided for @settingsDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get settingsDevice;

  /// No description provided for @settingsDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Only on this device. Your flatmates keep their own.'**
  String get settingsDeviceHint;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageDevice.
  ///
  /// In en, this message translates to:
  /// **'Device language ({language})'**
  String languageDevice(String language);

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colorLabel;

  /// No description provided for @paletteTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get paletteTeal;

  /// No description provided for @paletteBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get paletteBlue;

  /// No description provided for @paletteViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get paletteViolet;

  /// No description provided for @palettePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get palettePink;

  /// No description provided for @paletteCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get paletteCoral;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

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
  /// **'New invitation code'**
  String get rotateAction;

  /// No description provided for @rotateHint.
  ///
  /// In en, this message translates to:
  /// **'Old invite links stop working. Members stay in the flat.'**
  String get rotateHint;

  /// No description provided for @rotateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a new invitation code?'**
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
  /// **'Away from {from} to {until}'**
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
  /// **'Their device loses access to the flat. They can rejoin with the invitation code, so make a new code if needed.'**
  String get removeConfirmBody;

  /// No description provided for @removeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeConfirm;

  /// No description provided for @awayPickDates.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get awayPickDates;

  /// No description provided for @awayNoDates.
  ///
  /// In en, this message translates to:
  /// **'Until back'**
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
  /// **'You leave the flat on all your devices. You can join again with the invitation code.'**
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

  /// No description provided for @todoMetaAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String todoMetaAddedBy(String name);

  /// No description provided for @todoMetaDoneBy.
  ///
  /// In en, this message translates to:
  /// **'Done by {name}'**
  String todoMetaDoneBy(String name);

  /// No description provided for @todosDoneHint.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Done, cleared after a day} other{Done, cleared after {days} days}}'**
  String todosDoneHint(int days);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @splashSlow.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual.'**
  String get splashSlow;

  /// No description provided for @splashReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get splashReload;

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

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server.'**
  String get errorServer;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. This is the last saved state.'**
  String get offlineBanner;

  /// No description provided for @awayDialogTitleOther.
  ///
  /// In en, this message translates to:
  /// **'How long is {name} away?'**
  String awayDialogTitleOther(String name);

  /// No description provided for @awayDialogBodyOther.
  ///
  /// In en, this message translates to:
  /// **'With an end date, {name} is back automatically on that day.'**
  String awayDialogBodyOther(String name);

  /// No description provided for @cleaningWhoIsHome.
  ///
  /// In en, this message translates to:
  /// **'Who\'s in the flat'**
  String get cleaningWhoIsHome;

  /// No description provided for @cleaningPresent.
  ///
  /// In en, this message translates to:
  /// **'In the flat'**
  String get cleaningPresent;

  /// No description provided for @cleaningAwayToggle.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get cleaningAwayToggle;

  /// No description provided for @flatNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Flat name'**
  String get flatNameLabel;

  /// No description provided for @flatNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sunny Side'**
  String get flatNameHint;

  /// No description provided for @flatNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown at the top of every screen. Please don\'t use your address, it protects your flat info.'**
  String get flatNameHelper;

  /// No description provided for @inviteFlatName.
  ///
  /// In en, this message translates to:
  /// **'Invite to {name}'**
  String inviteFlatName(String name);

  /// No description provided for @moneyFormerMember.
  ///
  /// In en, this message translates to:
  /// **'Former member'**
  String get moneyFormerMember;

  /// No description provided for @moneyLeftFlat.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get moneyLeftFlat;

  /// No description provided for @intervalMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get intervalMonthly;

  /// No description provided for @intervalQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get intervalQuarterly;

  /// No description provided for @intervalYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get intervalYearly;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 12.50 (up to 1,000,000).'**
  String get amountInvalid;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @expenseNew.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseNew;

  /// No description provided for @expenseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseEdit;

  /// No description provided for @expenseTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get expenseTitleLabel;

  /// No description provided for @expenseTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. groceries'**
  String get expenseTitleHint;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @expensePaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get expensePaidBy;

  /// No description provided for @expenseSplitBetween.
  ///
  /// In en, this message translates to:
  /// **'Split between'**
  String get expenseSplitBetween;

  /// No description provided for @expenseSplitNobody.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one person.'**
  String get expenseSplitNobody;

  /// No description provided for @expenseSplitCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String expenseSplitCount(int count);

  /// No description provided for @expenseSplitEach.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String expenseSplitEach(String amount);

  /// No description provided for @expenseSplitAbout.
  ///
  /// In en, this message translates to:
  /// **'About {amount} each (whole cents)'**
  String expenseSplitAbout(String amount);

  /// No description provided for @expenseSplitCustom.
  ///
  /// In en, this message translates to:
  /// **'Split unequally'**
  String get expenseSplitCustom;

  /// No description provided for @expenseSplitEqual.
  ///
  /// In en, this message translates to:
  /// **'Split equally'**
  String get expenseSplitEqual;

  /// Split unequally: the fields hold amounts (the other choice is %).
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get expenseSplitByAmount;

  /// No description provided for @expenseSplitTogether.
  ///
  /// In en, this message translates to:
  /// **'Together {sum} of {total}'**
  String expenseSplitTogether(String sum, String total);

  /// No description provided for @expenseSplitMissing.
  ///
  /// In en, this message translates to:
  /// **'{amount} missing'**
  String expenseSplitMissing(String amount);

  /// No description provided for @expenseSplitOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} too much'**
  String expenseSplitOver(String amount);

  /// No description provided for @expenseDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseDate;

  /// No description provided for @expenseBookedHint.
  ///
  /// In en, this message translates to:
  /// **'Booked automatically from a fixed cost. Changes here only affect this period.'**
  String get expenseBookedHint;

  /// No description provided for @expensePaidByName.
  ///
  /// In en, this message translates to:
  /// **'paid by {name}'**
  String expensePaidByName(String name);

  /// No description provided for @expenseYourShare.
  ///
  /// In en, this message translates to:
  /// **'your share {amount}'**
  String expenseYourShare(String amount);

  /// No description provided for @paymentText.
  ///
  /// In en, this message translates to:
  /// **'{from} paid {to}'**
  String paymentText(String from, String to);

  /// No description provided for @moneyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get moneyEmptyTitle;

  /// No description provided for @moneyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add what you paid for the flat, and Flatzhare works out who owes whom.'**
  String get moneyEmptyBody;

  /// No description provided for @moneyBalances.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get moneyBalances;

  /// No description provided for @moneySettleUp.
  ///
  /// In en, this message translates to:
  /// **'Settle up'**
  String get moneySettleUp;

  /// No description provided for @moneyExpensesAndPayments.
  ///
  /// In en, this message translates to:
  /// **'Expenses and payments'**
  String get moneyExpensesAndPayments;

  /// No description provided for @moneyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get moneyHistoryTitle;

  /// No description provided for @moneyHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes yet.'**
  String get moneyHistoryEmpty;

  /// No description provided for @balanceGetsBack.
  ///
  /// In en, this message translates to:
  /// **'gets back {amount}'**
  String balanceGetsBack(String amount);

  /// No description provided for @balanceOwes.
  ///
  /// In en, this message translates to:
  /// **'owes {amount}'**
  String balanceOwes(String amount);

  /// No description provided for @balanceSettled.
  ///
  /// In en, this message translates to:
  /// **'settled up'**
  String get balanceSettled;

  /// No description provided for @transferPays.
  ///
  /// In en, this message translates to:
  /// **'{from} pays {to} {amount}'**
  String transferPays(String from, String to, String amount);

  /// No description provided for @settleMarkPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get settleMarkPaid;

  /// No description provided for @settleConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid?'**
  String get settleConfirmTitle;

  /// No description provided for @settleConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{from} paid {to} {amount} outside the app, in cash or by bank transfer. It\'s kept in the history.'**
  String settleConfirmBody(String from, String to, String amount);

  /// No description provided for @fixedCostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed costs'**
  String get fixedCostsTitle;

  /// No description provided for @fixedCostsIntro.
  ///
  /// In en, this message translates to:
  /// **'Rent, internet and the like. They\'re kept apart from the balances: each month everyone pays their part to whoever pays the bill, or into the flat account.'**
  String get fixedCostsIntro;

  /// No description provided for @fixedCostsNone.
  ///
  /// In en, this message translates to:
  /// **'No fixed costs yet'**
  String get fixedCostsNone;

  /// No description provided for @fixedCostsNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add rent or internet.'**
  String get fixedCostsNoneHint;

  /// No description provided for @fixedCostNew.
  ///
  /// In en, this message translates to:
  /// **'Add fixed cost'**
  String get fixedCostNew;

  /// No description provided for @fixedCostEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit fixed cost'**
  String get fixedCostEdit;

  /// No description provided for @fixedCostTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. rent'**
  String get fixedCostTitleHint;

  /// No description provided for @fixedCostAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount per period'**
  String get fixedCostAmountLabel;

  /// No description provided for @fixedCostPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Who pays the landlord or provider'**
  String get fixedCostPaidBy;

  /// No description provided for @fixedCostPaidByHint.
  ///
  /// In en, this message translates to:
  /// **'This person gets the others\' shares back.'**
  String get fixedCostPaidByHint;

  /// Who pays a fixed cost: nobody in particular, it is paid from a shared account.
  ///
  /// In en, this message translates to:
  /// **'Nobody, a flat account'**
  String get fixedCostNoPayer;

  /// No description provided for @fixedCostNoPayerHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone pays their part into the flat account.'**
  String get fixedCostNoPayerHint;

  /// No description provided for @fixedCostPaused.
  ///
  /// In en, this message translates to:
  /// **'paused'**
  String get fixedCostPaused;

  /// No description provided for @fixedCostDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String fixedCostDeleteTitle(String title);

  /// No description provided for @fixedCostDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s taken out of everyone\'s monthly amount.'**
  String get fixedCostDeleteBody;

  /// No description provided for @historyServer.
  ///
  /// In en, this message translates to:
  /// **'Automatically'**
  String get historyServer;

  /// No description provided for @historyExpenseCreated.
  ///
  /// In en, this message translates to:
  /// **'{who} added “{title}” ({amount})'**
  String historyExpenseCreated(String who, String title, String amount);

  /// No description provided for @historyExpenseAmountChanged.
  ///
  /// In en, this message translates to:
  /// **'{who} changed “{title}” from {from} to {to}'**
  String historyExpenseAmountChanged(
    String who,
    String title,
    String from,
    String to,
  );

  /// No description provided for @historyExpenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'{who} edited “{title}”'**
  String historyExpenseUpdated(String who, String title);

  /// No description provided for @historyExpenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'{who} deleted “{title}” ({amount})'**
  String historyExpenseDeleted(String who, String title, String amount);

  /// No description provided for @historyExpenseBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked “{title}” ({amount})'**
  String historyExpenseBooked(String title, String amount);

  /// No description provided for @historyFixedCostCreated.
  ///
  /// In en, this message translates to:
  /// **'{who} added fixed cost “{title}” ({amount})'**
  String historyFixedCostCreated(String who, String title, String amount);

  /// No description provided for @historyFixedCostUpdated.
  ///
  /// In en, this message translates to:
  /// **'{who} edited fixed cost “{title}”'**
  String historyFixedCostUpdated(String who, String title);

  /// No description provided for @historyFixedCostDeleted.
  ///
  /// In en, this message translates to:
  /// **'{who} deleted fixed cost “{title}”'**
  String historyFixedCostDeleted(String who, String title);

  /// No description provided for @historySettlementCreated.
  ///
  /// In en, this message translates to:
  /// **'{who} recorded that {from} paid {to} {amount}'**
  String historySettlementCreated(
    String who,
    String from,
    String to,
    String amount,
  );

  /// No description provided for @historySettlementDeleted.
  ///
  /// In en, this message translates to:
  /// **'{who} removed the payment from {from} to {to} ({amount})'**
  String historySettlementDeleted(
    String who,
    String from,
    String to,
    String amount,
  );

  /// No description provided for @historyUnknown.
  ///
  /// In en, this message translates to:
  /// **'{who} changed something (update the app to see what)'**
  String historyUnknown(String who);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get dayYesterday;

  /// No description provided for @cleaningPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get cleaningPlansTitle;

  /// No description provided for @cleaningPlanAdd.
  ///
  /// In en, this message translates to:
  /// **'Add another plan'**
  String get cleaningPlanAdd;

  /// No description provided for @cleaningSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your cleaning plan'**
  String get cleaningSetupTitle;

  /// No description provided for @cleaningSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your flat\'s chores and how to share them. The app can take turns for you, or everyone picks freely. You can change all of it later.'**
  String get cleaningSetupBody;

  /// No description provided for @cleaningSetupAction.
  ///
  /// In en, this message translates to:
  /// **'Set up plan'**
  String get cleaningSetupAction;

  /// No description provided for @cleaningDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cleaningDone;

  /// No description provided for @cleaningMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get cleaningMarkDone;

  /// No description provided for @cleaningTakeOver.
  ///
  /// In en, this message translates to:
  /// **'Take over'**
  String get cleaningTakeOver;

  /// Under Take over in the task menu: asks who did the task instead of the assignee.
  ///
  /// In en, this message translates to:
  /// **'Done instead of {assignee}, you pick by whom'**
  String cleaningTakeOverHint(String assignee);

  /// Under Take over in the menu of my own task: someone else did it, asks who.
  ///
  /// In en, this message translates to:
  /// **'Done instead of you, you pick by whom'**
  String get cleaningTakeOverMineHint;

  /// No description provided for @cleaningUndoDone.
  ///
  /// In en, this message translates to:
  /// **'Undo “done”'**
  String get cleaningUndoDone;

  /// No description provided for @cleaningNeverDone.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get cleaningNeverDone;

  /// No description provided for @cleaningNobodyHome.
  ///
  /// In en, this message translates to:
  /// **'Nobody at home'**
  String get cleaningNobodyHome;

  /// Task subtitle, bold, before the avatar and name of who did it. day: today, yesterday, a weekday or a date.
  ///
  /// In en, this message translates to:
  /// **'Done {day}'**
  String cleaningDoneOn(String day);

  /// No description provided for @cleaningLastDone.
  ///
  /// In en, this message translates to:
  /// **'Last done by {name}, {day}'**
  String cleaningLastDone(String name, String day);

  /// No description provided for @cleaningRoundProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String cleaningRoundProgress(int done, int total);

  /// No description provided for @cleaningOverdueBy.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Overdue by 1 day} other{Overdue by {n} days}}'**
  String cleaningOverdueBy(int n);

  /// No description provided for @cleaningDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get cleaningDueToday;

  /// No description provided for @cleaningDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get cleaningDueTomorrow;

  /// No description provided for @cleaningDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String cleaningDueOn(String date);

  /// No description provided for @cleaningScheduleInterval.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every day} other{Every {n} days}}'**
  String cleaningScheduleInterval(int n);

  /// No description provided for @cleaningModeLabel.
  ///
  /// In en, this message translates to:
  /// **'How tasks are shared'**
  String get cleaningModeLabel;

  /// No description provided for @cleaningModeRotation.
  ///
  /// In en, this message translates to:
  /// **'Rotation'**
  String get cleaningModeRotation;

  /// No description provided for @cleaningModePool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get cleaningModePool;

  /// No description provided for @cleaningModeRotationHelp.
  ///
  /// In en, this message translates to:
  /// **'When a task is due, the app gives it to whoever is at home and has done the least so far. Heavier tasks count more, days away don\'t count. You can always hand a task over or take it over.'**
  String get cleaningModeRotationHelp;

  /// No description provided for @cleaningModePoolHelp.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees all tasks. Whoever does one ticks it off, so nobody does it twice. When everything is done, a new round starts. A task also comes back on its own when its time is up.'**
  String get cleaningModePoolHelp;

  /// No description provided for @cleaningTaskNew.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get cleaningTaskNew;

  /// No description provided for @cleaningTaskEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get cleaningTaskEdit;

  /// No description provided for @cleaningTaskName.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get cleaningTaskName;

  /// No description provided for @cleaningTaskNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Clean the bathroom'**
  String get cleaningTaskNameHint;

  /// No description provided for @cleaningTaskNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the task a name.'**
  String get cleaningTaskNameMissing;

  /// No description provided for @cleaningScheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get cleaningScheduleLabel;

  /// No description provided for @cleaningIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get cleaningIntervalLabel;

  /// No description provided for @cleaningIntervalSuffix.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get cleaningIntervalSuffix;

  /// No description provided for @cleaningIntervalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to {max}.'**
  String cleaningIntervalInvalid(int max);

  /// No description provided for @cleaningSuggestBathroom.
  ///
  /// In en, this message translates to:
  /// **'Clean the bathroom'**
  String get cleaningSuggestBathroom;

  /// No description provided for @cleaningSuggestKitchen.
  ///
  /// In en, this message translates to:
  /// **'Clean the kitchen'**
  String get cleaningSuggestKitchen;

  /// No description provided for @cleaningSuggestTrash.
  ///
  /// In en, this message translates to:
  /// **'Take out the trash'**
  String get cleaningSuggestTrash;

  /// No description provided for @cleaningSuggestVacuum.
  ///
  /// In en, this message translates to:
  /// **'Vacuum'**
  String get cleaningSuggestVacuum;

  /// No description provided for @cleaningSuggestFloors.
  ///
  /// In en, this message translates to:
  /// **'Mop the floors'**
  String get cleaningSuggestFloors;

  /// No description provided for @cleaningSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Untick what you don\'t need. Tap a task to change it.'**
  String get cleaningSuggestionsHint;

  /// No description provided for @cleaningPlanDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Cleaning plan'**
  String get cleaningPlanDefaultName;

  /// No description provided for @cleaningPlanNew.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get cleaningPlanNew;

  /// No description provided for @cleaningPlanEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get cleaningPlanEdit;

  /// No description provided for @cleaningPlanName.
  ///
  /// In en, this message translates to:
  /// **'Plan name'**
  String get cleaningPlanName;

  /// No description provided for @cleaningPlanNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Weekly cleaning'**
  String get cleaningPlanNameHint;

  /// No description provided for @cleaningPlanNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the plan a name.'**
  String get cleaningPlanNameMissing;

  /// No description provided for @cleaningPlanNeedsTask.
  ///
  /// In en, this message translates to:
  /// **'Tick at least one task.'**
  String get cleaningPlanNeedsTask;

  /// No description provided for @cleaningPlanDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String cleaningPlanDeleteTitle(String name);

  /// No description provided for @cleaningPlanDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its tasks and their history are deleted for everyone.'**
  String get cleaningPlanDeleteBody;

  /// No description provided for @cleaningTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get cleaningTasksLabel;

  /// No description provided for @cleaningTasksChosen.
  ///
  /// In en, this message translates to:
  /// **'{n} chosen'**
  String cleaningTasksChosen(int n);

  /// No description provided for @cleaningTaskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get cleaningTaskAdd;

  /// No description provided for @cleaningTaskRemovedOnSave.
  ///
  /// In en, this message translates to:
  /// **'Will be removed when you save'**
  String get cleaningTaskRemovedOnSave;

  /// No description provided for @tallyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tally'**
  String get tallyTitle;

  /// No description provided for @tallyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tally yet'**
  String get tallyEmpty;

  /// No description provided for @tallyHelp.
  ///
  /// In en, this message translates to:
  /// **'Add a mark each time someone does a small chore, like emptying the dishwasher, and see who did it how often lately.'**
  String get tallyHelp;

  /// No description provided for @tallyNew.
  ///
  /// In en, this message translates to:
  /// **'New tally'**
  String get tallyNew;

  /// No description provided for @tallyEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit tally'**
  String get tallyEdit;

  /// No description provided for @tallyName.
  ///
  /// In en, this message translates to:
  /// **'What is counted'**
  String get tallyName;

  /// No description provided for @tallyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Empty the dishwasher'**
  String get tallyNameHint;

  /// No description provided for @tallyNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the list a name.'**
  String get tallyNameMissing;

  /// No description provided for @tallyPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Count per'**
  String get tallyPeriodLabel;

  /// No description provided for @tallyPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get tallyPeriodWeek;

  /// No description provided for @tallyPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get tallyPeriodMonth;

  /// No description provided for @tallyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String tallyDeleteTitle(String name);

  /// No description provided for @tallyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All its marks are deleted for everyone.'**
  String get tallyDeleteBody;

  /// No description provided for @tallyThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week, {start} to {end}'**
  String tallyThisWeek(String start, String end);

  /// No description provided for @tallyThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month, until {end}'**
  String tallyThisMonth(String end);

  /// No description provided for @tallyLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week {list}'**
  String tallyLastWeek(String list);

  /// No description provided for @tallyLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month {list}'**
  String tallyLastMonth(String list);

  /// No description provided for @tallyAddFor.
  ///
  /// In en, this message translates to:
  /// **'+1 for {name}'**
  String tallyAddFor(String name);

  /// No description provided for @tallyRolling.
  ///
  /// In en, this message translates to:
  /// **'Rolling'**
  String get tallyRolling;

  /// No description provided for @tallyRollingHintWeek.
  ///
  /// In en, this message translates to:
  /// **'Always the last 7 days: each day, the same weekday a week ago drops out.'**
  String get tallyRollingHintWeek;

  /// No description provided for @tallyRollingHintMonth.
  ///
  /// In en, this message translates to:
  /// **'Always the last 4 weeks: each Monday, the week a month ago drops out.'**
  String get tallyRollingHintMonth;

  /// No description provided for @tallyCalendarHintWeek.
  ///
  /// In en, this message translates to:
  /// **'Starts again at zero every Monday.'**
  String get tallyCalendarHintWeek;

  /// No description provided for @tallyCalendarHintMonth.
  ///
  /// In en, this message translates to:
  /// **'Starts again at zero on the 1st of every month.'**
  String get tallyCalendarHintMonth;

  /// No description provided for @tallyRollingWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days, since {start}'**
  String tallyRollingWeek(String start);

  /// No description provided for @tallyRollingMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks, since {start}'**
  String tallyRollingMonth(String start);

  /// No description provided for @tallySinceReset.
  ///
  /// In en, this message translates to:
  /// **'Since the reset on {start}'**
  String tallySinceReset(String start);

  /// No description provided for @tallyBefore.
  ///
  /// In en, this message translates to:
  /// **'Before that {list}'**
  String tallyBefore(String list);

  /// No description provided for @tallyReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to zero'**
  String get tallyReset;

  /// No description provided for @tallyResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset “{name}” to zero?'**
  String tallyResetTitle(String name);

  /// No description provided for @tallyResetBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone starts again at zero now. Earlier marks no longer count.'**
  String get tallyResetBody;

  /// How long ago a to-do was added
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{yesterday} other{{days} days ago}}'**
  String todoAge(int days);

  /// No description provided for @todoMetaWithAge.
  ///
  /// In en, this message translates to:
  /// **'{who} {age}'**
  String todoMetaWithAge(String who, String age);

  /// No description provided for @todoMetaAddedAge.
  ///
  /// In en, this message translates to:
  /// **'Added {age}'**
  String todoMetaAddedAge(String age);

  /// No description provided for @todoReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press to move'**
  String get todoReorderHint;

  /// No description provided for @flatmatesHint.
  ///
  /// In en, this message translates to:
  /// **'A flatmate\'s name'**
  String get flatmatesHint;

  /// No description provided for @joinFlatName.
  ///
  /// In en, this message translates to:
  /// **'You\'re joining {flat}'**
  String joinFlatName(String flat);

  /// No description provided for @joinWhoAreYou.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get joinWhoAreYou;

  /// No description provided for @joinSomeoneNew.
  ///
  /// In en, this message translates to:
  /// **'Someone new'**
  String get joinSomeoneNew;

  /// No description provided for @joinPickYourself.
  ///
  /// In en, this message translates to:
  /// **'Pick your name, or Someone new.'**
  String get joinPickYourself;

  /// No description provided for @joinMemberGone.
  ///
  /// In en, this message translates to:
  /// **'That flatmate is no longer in the flat. Pick again.'**
  String get joinMemberGone;

  /// No description provided for @memberNotJoined.
  ///
  /// In en, this message translates to:
  /// **'Hasn\'t joined yet'**
  String get memberNotJoined;

  /// No description provided for @addFlatmate.
  ///
  /// In en, this message translates to:
  /// **'Add flatmate'**
  String get addFlatmate;

  /// No description provided for @splitTitle.
  ///
  /// In en, this message translates to:
  /// **'How it\'s split'**
  String get splitTitle;

  /// No description provided for @splitModeEqual.
  ///
  /// In en, this message translates to:
  /// **'Equally'**
  String get splitModeEqual;

  /// No description provided for @splitModeArea.
  ///
  /// In en, this message translates to:
  /// **'By room size'**
  String get splitModeArea;

  /// No description provided for @splitModePercent.
  ///
  /// In en, this message translates to:
  /// **'By percent'**
  String get splitModePercent;

  /// No description provided for @splitModeIncome.
  ///
  /// In en, this message translates to:
  /// **'By income'**
  String get splitModeIncome;

  /// No description provided for @splitEqualHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone pays the same.'**
  String get splitEqualHint;

  /// No description provided for @splitAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Common space equally, the rest by room size.'**
  String get splitAreaHint;

  /// No description provided for @splitPercentHint.
  ///
  /// In en, this message translates to:
  /// **'Set each person\'s share yourselves. It has to add up to 100 %.'**
  String get splitPercentHint;

  /// No description provided for @splitIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'Whoever earns more pays more, in proportion to their net income.'**
  String get splitIncomeHint;

  /// No description provided for @splitEqualShareLabel.
  ///
  /// In en, this message translates to:
  /// **'Shared equally'**
  String get splitEqualShareLabel;

  /// No description provided for @splitEqualShareHint.
  ///
  /// In en, this message translates to:
  /// **'Usually 50 %. 0 % goes by room size only.'**
  String get splitEqualShareHint;

  /// No description provided for @splitEqualShareInvalid.
  ///
  /// In en, this message translates to:
  /// **'0 to 100'**
  String get splitEqualShareInvalid;

  /// No description provided for @splitRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get splitRoomLabel;

  /// No description provided for @splitRoomInvalid.
  ///
  /// In en, this message translates to:
  /// **'A size up to 999.9'**
  String get splitRoomInvalid;

  /// No description provided for @splitPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get splitPercentLabel;

  /// No description provided for @splitPercentInvalid.
  ///
  /// In en, this message translates to:
  /// **'0 to 100, two decimals at most'**
  String get splitPercentInvalid;

  /// No description provided for @splitPercentLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} % missing'**
  String splitPercentLeft(String left);

  /// No description provided for @splitPercentOver.
  ///
  /// In en, this message translates to:
  /// **'{over} % too much'**
  String splitPercentOver(String over);

  /// No description provided for @splitPercentSum.
  ///
  /// In en, this message translates to:
  /// **'Together: {total} %'**
  String splitPercentSum(String total);

  /// No description provided for @splitPercentTotal.
  ///
  /// In en, this message translates to:
  /// **'The percentages must add up to 100.'**
  String get splitPercentTotal;

  /// No description provided for @splitIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Net income per month'**
  String get splitIncomeLabel;

  /// No description provided for @splitIncomeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Up to 500,000'**
  String get splitIncomeInvalid;

  /// No description provided for @splitIncomePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Everyone in the flat sees these amounts, and they\'re stored on the server. Rounded numbers are fine.'**
  String get splitIncomePrivacy;

  /// No description provided for @splitLeaveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Leave a field empty to leave that person out. People who join later aren\'t included until you add them here.'**
  String get splitLeaveEmpty;

  /// No description provided for @splitNobody.
  ///
  /// In en, this message translates to:
  /// **'Fill in at least one person.'**
  String get splitNobody;

  /// No description provided for @splitAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get splitAmountLabel;

  /// No description provided for @splitSetByHand.
  ///
  /// In en, this message translates to:
  /// **'set by hand'**
  String get splitSetByHand;

  /// No description provided for @splitHandSetHint.
  ///
  /// In en, this message translates to:
  /// **'Type a share to fix it by hand (e.g. a balcony). The rest goes by room size.'**
  String get splitHandSetHint;

  /// No description provided for @splitAreaLeaveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Leave a row empty to leave someone out. New flatmates count once you add them here.'**
  String get splitAreaLeaveEmpty;

  /// No description provided for @splitHandSetTooMuch.
  ///
  /// In en, this message translates to:
  /// **'The shares set by hand are more than the amount.'**
  String get splitHandSetTooMuch;

  /// No description provided for @splitHandSetAll.
  ///
  /// In en, this message translates to:
  /// **'When everyone is set by hand, the shares must add up to the amount.'**
  String get splitHandSetAll;

  /// No description provided for @fixedCostBufferLabel.
  ///
  /// In en, this message translates to:
  /// **'Buffer per person and month'**
  String get fixedCostBufferLabel;

  /// No description provided for @fixedCostBufferHint.
  ///
  /// In en, this message translates to:
  /// **'Added for everyone who pays something, for example to put money aside for the yearly utilities bill. Leave it empty for none.'**
  String get fixedCostBufferHint;

  /// No description provided for @fixedCostBufferEach.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} buffer each'**
  String fixedCostBufferEach(String amount);

  /// No description provided for @fixedCostSplitEqually.
  ///
  /// In en, this message translates to:
  /// **'Split equally'**
  String get fixedCostSplitEqually;

  /// No description provided for @fixedCostSplitEquallyHint.
  ///
  /// In en, this message translates to:
  /// **'For utilities or internet: everyone pays the same, whatever the flat\'s split says.'**
  String get fixedCostSplitEquallyHint;

  /// No description provided for @fixedCostSplitEquallyTag.
  ///
  /// In en, this message translates to:
  /// **'split equally'**
  String get fixedCostSplitEquallyTag;

  /// No description provided for @fixedCostsMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get fixedCostsMonthTotal;

  /// No description provided for @fixedCostsCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get fixedCostsCosts;

  /// No description provided for @fixedCostsPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String fixedCostsPerMonth(String amount);

  /// No description provided for @fixedCostsNamePays.
  ///
  /// In en, this message translates to:
  /// **'{name} pays {amount} a month'**
  String fixedCostsNamePays(String name, String amount);

  /// No description provided for @fixedCostsTogether.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month together'**
  String fixedCostsTogether(String amount);

  /// No description provided for @fixedTotalPayTo.
  ///
  /// In en, this message translates to:
  /// **'{amount} to {name}'**
  String fixedTotalPayTo(String amount, String name);

  /// No description provided for @fixedTotalGets.
  ///
  /// In en, this message translates to:
  /// **'gets {amount} from the others'**
  String fixedTotalGets(String amount);

  /// No description provided for @fixedTotalBuffer.
  ///
  /// In en, this message translates to:
  /// **'incl. {amount} buffer'**
  String fixedTotalBuffer(String amount);

  /// No description provided for @fixedSplitIntro.
  ///
  /// In en, this message translates to:
  /// **'The costs not marked “split equally” add up to {amount} a month. This is how that\'s divided.'**
  String fixedSplitIntro(String amount);

  /// No description provided for @fixedSplitEqualPreview.
  ///
  /// In en, this message translates to:
  /// **'{amount} each a month'**
  String fixedSplitEqualPreview(String amount);

  /// No description provided for @splitCommonByPercent.
  ///
  /// In en, this message translates to:
  /// **'As a percent'**
  String get splitCommonByPercent;

  /// No description provided for @splitCommonByArea.
  ///
  /// In en, this message translates to:
  /// **'From flat size'**
  String get splitCommonByArea;

  /// No description provided for @splitCommonHint.
  ///
  /// In en, this message translates to:
  /// **'Kitchen, bathroom, hall: shared equally.'**
  String get splitCommonHint;

  /// No description provided for @splitTotalAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Whole flat'**
  String get splitTotalAreaLabel;

  /// No description provided for @splitTotalAreaInvalid.
  ///
  /// In en, this message translates to:
  /// **'A size up to 9,999.9'**
  String get splitTotalAreaInvalid;

  /// No description provided for @splitCommonFromArea.
  ///
  /// In en, this message translates to:
  /// **'{area} m² common space, so {pct} % is shared equally.'**
  String splitCommonFromArea(String area, String pct);

  /// No description provided for @splitSummaryCommonPct.
  ///
  /// In en, this message translates to:
  /// **'{pct} % shared equally'**
  String splitSummaryCommonPct(String pct);

  /// No description provided for @splitSummaryFlatArea.
  ///
  /// In en, this message translates to:
  /// **'flat {area} m²'**
  String splitSummaryFlatArea(String area);

  /// No description provided for @historyFixedSplitUpdated.
  ///
  /// In en, this message translates to:
  /// **'{who} changed how fixed costs are split'**
  String historyFixedSplitUpdated(String who);

  /// No description provided for @cleaningScheduleAfterDone.
  ///
  /// In en, this message translates to:
  /// **'Due again {span} after it\'s done'**
  String cleaningScheduleAfterDone(String span);

  /// No description provided for @cleaningScheduleWeekday.
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String cleaningScheduleWeekday(String day);

  /// No description provided for @cleaningScheduleEveryOn.
  ///
  /// In en, this message translates to:
  /// **'{every} on {day}'**
  String cleaningScheduleEveryOn(String every, String day);

  /// No description provided for @cleaningScheduleEveryFrom.
  ///
  /// In en, this message translates to:
  /// **'{every}, starting on a {day}'**
  String cleaningScheduleEveryFrom(String every, String day);

  /// No description provided for @cleaningEveryWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every week} other{Every {n} weeks}}'**
  String cleaningEveryWeeks(int n);

  /// No description provided for @cleaningEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every month} other{Every {n} months}}'**
  String cleaningEveryMonths(int n);

  /// No description provided for @cleaningSpanDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String cleaningSpanDays(int n);

  /// No description provided for @cleaningSpanWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 week} other{{n} weeks}}'**
  String cleaningSpanWeeks(int n);

  /// No description provided for @cleaningSpanMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 month} other{{n} months}}'**
  String cleaningSpanMonths(int n);

  /// No description provided for @cleaningIntervalWeeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get cleaningIntervalWeeks;

  /// No description provided for @cleaningIntervalMonths.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get cleaningIntervalMonths;

  /// No description provided for @cleaningIntervalUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to switch between days, weeks and months'**
  String get cleaningIntervalUnitHint;

  /// No description provided for @cleaningWeekdayBox.
  ///
  /// In en, this message translates to:
  /// **'On a weekday'**
  String get cleaningWeekdayBox;

  /// No description provided for @cleaningIntervalBox.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get cleaningIntervalBox;

  /// No description provided for @cleaningScheduleMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick a weekday, an interval, or both.'**
  String get cleaningScheduleMissing;

  /// No description provided for @cleaningSmallTask.
  ///
  /// In en, this message translates to:
  /// **'Small task'**
  String get cleaningSmallTask;

  /// No description provided for @cleaningSmallTaskHint.
  ///
  /// In en, this message translates to:
  /// **'Counts a third in the rotation, e.g. taking out the trash.'**
  String get cleaningSmallTaskHint;

  /// No description provided for @cleaningDidYouDoIt.
  ///
  /// In en, this message translates to:
  /// **'Did you do it?'**
  String get cleaningDidYouDoIt;

  /// No description provided for @cleaningYesMe.
  ///
  /// In en, this message translates to:
  /// **'Yes, I did'**
  String get cleaningYesMe;

  /// No description provided for @cleaningNoItWas.
  ///
  /// In en, this message translates to:
  /// **'No, it was'**
  String get cleaningNoItWas;

  /// No description provided for @cleaningWasUp.
  ///
  /// In en, this message translates to:
  /// **'was up'**
  String get cleaningWasUp;

  /// No description provided for @splitCommonTitle.
  ///
  /// In en, this message translates to:
  /// **'Common space'**
  String get splitCommonTitle;

  /// No description provided for @splitRoomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get splitRoomsTitle;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @tallyRemoveFor.
  ///
  /// In en, this message translates to:
  /// **'−1 for {name}'**
  String tallyRemoveFor(String name);

  /// No description provided for @expenseDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String expenseDeleteTitle(String title);

  /// No description provided for @expenseDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The balances change for everyone.'**
  String get expenseDeleteBody;

  /// No description provided for @paymentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get paymentDeleteTitle;

  /// No description provided for @paymentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{from} paid {to} {amount}. Without it, the debt is open again.'**
  String paymentDeleteBody(String from, String to, String amount);

  /// No description provided for @memberNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get memberNameTitle;

  /// No description provided for @flatmateRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get flatmateRemove;

  /// No description provided for @infoNew.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get infoNew;

  /// No description provided for @infoNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get infoNoteLabel;

  /// No description provided for @infoNoteHint.
  ///
  /// In en, this message translates to:
  /// **'The first line is the title. Links and e-mail addresses can be tapped.'**
  String get infoNoteHint;

  /// No description provided for @infoDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String infoDeleteTitle(String title);

  /// No description provided for @infoDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed on every device that gets the flat info from you.'**
  String get infoDeleteBody;

  /// No description provided for @infoEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get infoEmptyTitle;

  /// No description provided for @infoEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the Wi-Fi, door codes and the landlord\'s number here, for everyone in the flat.'**
  String get infoEmptyBody;

  /// No description provided for @infoAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get infoAddNote;

  /// No description provided for @infoCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get infoCopy;

  /// No description provided for @infoImportSummary.
  ///
  /// In en, this message translates to:
  /// **'New: {added} Changed: {changed} Removed: {removed}'**
  String infoImportSummary(int added, int changed, int removed);

  /// No description provided for @infoImportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing new in this file.'**
  String get infoImportNothing;

  /// No description provided for @infoPrivacyWeb.
  ///
  /// In en, this message translates to:
  /// **'In the browser this protection is weaker than in the app.'**
  String get infoPrivacyWeb;

  /// No description provided for @vaultAskButton.
  ///
  /// In en, this message translates to:
  /// **'Get the flat info from flatmates'**
  String get vaultAskButton;

  /// No description provided for @vaultAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the address'**
  String get vaultAskTitle;

  /// No description provided for @vaultAskBody.
  ///
  /// In en, this message translates to:
  /// **'Type the flat\'s address. A flatmate checks it and sends you the flat info.'**
  String get vaultAskBody;

  /// No description provided for @vaultAskNobody.
  ///
  /// In en, this message translates to:
  /// **'None of your flatmates has the app yet. Once one has, ask again.'**
  String get vaultAskNobody;

  /// No description provided for @vaultWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a flatmate'**
  String get vaultWaitingTitle;

  /// No description provided for @vaultWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'A flatmate needs to confirm. If they ask, your device code is {fingerprint}.'**
  String vaultWaitingBody(String fingerprint);

  /// No description provided for @vaultDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'A flatmate declined'**
  String get vaultDeclinedTitle;

  /// No description provided for @vaultDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'Check the address with your flatmates and try again.'**
  String get vaultDeclinedBody;

  /// No description provided for @vaultTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get vaultTryAgain;

  /// No description provided for @vaultRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} asks for the flat info'**
  String vaultRequestTitle(String name);

  /// No description provided for @vaultRequestTyped.
  ///
  /// In en, this message translates to:
  /// **'Address typed: {address}'**
  String vaultRequestTyped(String address);

  /// No description provided for @vaultRequestDevice.
  ///
  /// In en, this message translates to:
  /// **'Device code: {fingerprint}. It should match the one on their screen.'**
  String vaultRequestDevice(String fingerprint);

  /// No description provided for @vaultSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get vaultSend;

  /// No description provided for @vaultDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get vaultDecline;

  /// No description provided for @vaultSomeone.
  ///
  /// In en, this message translates to:
  /// **'A flatmate'**
  String get vaultSomeone;

  /// No description provided for @vaultReceived.
  ///
  /// In en, this message translates to:
  /// **'Updated from flatmates. New: {added} Changed: {changed} Removed: {removed}'**
  String vaultReceived(int added, int changed, int removed);

  /// No description provided for @vaultStaleTitle.
  ///
  /// In en, this message translates to:
  /// **'New invitation code'**
  String get vaultStaleTitle;

  /// No description provided for @vaultStaleBody.
  ///
  /// In en, this message translates to:
  /// **'A flatmate made a new invitation code. Type it here to keep the flat info in sync with everyone.'**
  String get vaultStaleBody;

  /// No description provided for @vaultStaleUse.
  ///
  /// In en, this message translates to:
  /// **'Use code'**
  String get vaultStaleUse;

  /// No description provided for @vaultStaleWrong.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t this flat\'s current invitation code.'**
  String get vaultStaleWrong;

  /// No description provided for @cleaningHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Who did what'**
  String get cleaningHistoryTitle;

  /// No description provided for @cleaningHistoryOpen.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get cleaningHistoryOpen;

  /// No description provided for @cleaningHistory4Weeks.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get cleaningHistory4Weeks;

  /// No description provided for @cleaningHistory3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get cleaningHistory3Months;

  /// No description provided for @cleaningHistoryYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get cleaningHistoryYear;

  /// No description provided for @cleaningHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing done in this period yet.'**
  String get cleaningHistoryEmpty;

  /// No description provided for @cleaningHistoryTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String cleaningHistoryTasks(int count);

  /// No description provided for @cleaningHistoryHelped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{helped out once} other{helped out {count}×}}'**
  String cleaningHistoryHelped(int count);

  /// No description provided for @cleaningHistoryShare.
  ///
  /// In en, this message translates to:
  /// **'{share} fair {fair}'**
  String cleaningHistoryShare(String share, String fair);

  /// No description provided for @cleaningHistoryFor.
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String cleaningHistoryFor(String name);

  /// No description provided for @cleaningHistoryOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get cleaningHistoryOthers;

  /// No description provided for @cleaningHistoryInfo.
  ///
  /// In en, this message translates to:
  /// **'How tasks are shared'**
  String get cleaningHistoryInfo;

  /// No description provided for @cleaningHistoryInfoAssign.
  ///
  /// In en, this message translates to:
  /// **'Each task goes to whoever has done the least compared with their fair share over the last 4 weeks.'**
  String get cleaningHistoryInfoAssign;

  /// No description provided for @cleaningHistoryInfoFair.
  ///
  /// In en, this message translates to:
  /// **'Fair share: every task done is split equally among everyone who was home that day. Days you\'re away count neither way.'**
  String get cleaningHistoryInfoFair;

  /// No description provided for @cleaningHistoryInfoSmall.
  ///
  /// In en, this message translates to:
  /// **'A small task counts a third of a normal one.'**
  String get cleaningHistoryInfoSmall;

  /// No description provided for @cleaningHistoryInfoTie.
  ///
  /// In en, this message translates to:
  /// **'On a tie, it goes to whoever did that task longest ago, so every task takes turns.'**
  String get cleaningHistoryInfoTie;

  /// No description provided for @cleaningHistoryInfoForget.
  ///
  /// In en, this message translates to:
  /// **'Anything older than 4 weeks no longer counts. A missed or covered month evens out, then everyone starts fresh.'**
  String get cleaningHistoryInfoForget;

  /// No description provided for @cleaningHistoryInfoChart.
  ///
  /// In en, this message translates to:
  /// **'This chart can look further back: it shows how much each person did next to their fair share, and who helped out for others. Pool plans have no assignments, but they count here too.'**
  String get cleaningHistoryInfoChart;

  /// No description provided for @flatDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Flat deleted'**
  String get flatDeletedTitle;

  /// No description provided for @flatDeletedBody.
  ///
  /// In en, this message translates to:
  /// **'The flat and everything in it is gone. You can create a new flat or join another one.'**
  String get flatDeletedBody;

  /// No description provided for @errorFlatDeleted.
  ///
  /// In en, this message translates to:
  /// **'This flat was deleted.'**
  String get errorFlatDeleted;

  /// No description provided for @deleteFlatAction.
  ///
  /// In en, this message translates to:
  /// **'Delete flat'**
  String get deleteFlatAction;

  /// No description provided for @deleteFlatAskAction.
  ///
  /// In en, this message translates to:
  /// **'Ask to delete the flat'**
  String get deleteFlatAskAction;

  /// No description provided for @deleteFlatConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteFlatConfirmTitle(String name);

  /// No description provided for @deleteFlatConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Everything in it is deleted: to-dos, money, Putzplan and flat info.'**
  String get deleteFlatConfirmBody;

  /// No description provided for @deleteFlatContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get deleteFlatContinue;

  /// No description provided for @deleteFlatPermanentTitle.
  ///
  /// In en, this message translates to:
  /// **'This is permanent'**
  String get deleteFlatPermanentTitle;

  /// No description provided for @deleteFlatPermanentBody.
  ///
  /// In en, this message translates to:
  /// **'The flat is deleted for everyone and can\'t be restored. Export the flat info first if you want to keep it.'**
  String get deleteFlatPermanentBody;

  /// No description provided for @deleteFlatForGood.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get deleteFlatForGood;

  /// No description provided for @deleteFlatAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask your flatmates?'**
  String get deleteFlatAskTitle;

  /// No description provided for @deleteFlatAskBody.
  ///
  /// In en, this message translates to:
  /// **'The flat is deleted as soon as one flatmate confirms. If nobody does within 7 days, the request lapses.'**
  String get deleteFlatAskBody;

  /// No description provided for @deleteFlatAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get deleteFlatAsk;

  /// No description provided for @deletionTheirsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to delete the flat'**
  String deletionTheirsTitle(String name);

  /// No description provided for @deletionTheirsBody.
  ///
  /// In en, this message translates to:
  /// **'Everything is deleted for everyone: to-dos, money, Putzplan and flat info. If nobody confirms, the request lapses on {date}.'**
  String deletionTheirsBody(String date);

  /// No description provided for @deletionMineTitle.
  ///
  /// In en, this message translates to:
  /// **'You asked to delete the flat'**
  String get deletionMineTitle;

  /// No description provided for @deletionMineBody.
  ///
  /// In en, this message translates to:
  /// **'It is deleted as soon as a flatmate confirms. Otherwise the request lapses on {date}.'**
  String deletionMineBody(String date);

  /// No description provided for @deletionKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get deletionKeep;

  /// No description provided for @deletionWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get deletionWithdraw;

  /// No description provided for @deletionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deletionConfirm;

  /// No description provided for @deletionSomeone.
  ///
  /// In en, this message translates to:
  /// **'A flatmate'**
  String get deletionSomeone;

  /// Under a name field when another flatmate already has this name.
  ///
  /// In en, this message translates to:
  /// **'Someone is already called {name}. Add an initial or a nickname so you can be told apart.'**
  String nameTaken(String name);

  /// No description provided for @nameIsYours.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own name. Enter another flatmate here.'**
  String get nameIsYours;

  /// No description provided for @nameUnclaimed.
  ///
  /// In en, this message translates to:
  /// **'{name} is already on the list. If that\'s you, pick your name above; otherwise add an initial or a nickname.'**
  String nameUnclaimed(String name);

  /// No description provided for @errorNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Someone in the flat already has this name. Add an initial or a nickname so you can be told apart.'**
  String get errorNameTaken;

  /// No description provided for @fairGuessTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you look'**
  String get fairGuessTitle;

  /// No description provided for @fairGuessQuestion.
  ///
  /// In en, this message translates to:
  /// **'Over the last 4 weeks, how much of the cleaning do you think you did?'**
  String get fairGuessQuestion;

  /// No description provided for @fairGuessMore.
  ///
  /// In en, this message translates to:
  /// **'More than my share'**
  String get fairGuessMore;

  /// No description provided for @fairGuessFair.
  ///
  /// In en, this message translates to:
  /// **'About my fair share'**
  String get fairGuessFair;

  /// No description provided for @fairGuessLess.
  ///
  /// In en, this message translates to:
  /// **'Less than my share'**
  String get fairGuessLess;

  /// No description provided for @fairGuessNote.
  ///
  /// In en, this message translates to:
  /// **'Only this phone keeps your guess. We\'ll ask again in about a month.'**
  String get fairGuessNote;

  /// No description provided for @fairGuessSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get fairGuessSkip;

  /// No description provided for @fairGuessYours.
  ///
  /// In en, this message translates to:
  /// **'Your guess: {guess}'**
  String fairGuessYours(String guess);

  /// No description provided for @fairGuessRight.
  ///
  /// In en, this message translates to:
  /// **'Spot on'**
  String get fairGuessRight;

  /// No description provided for @fairGuessWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite: {actual}'**
  String fairGuessWrong(String actual);

  /// No description provided for @fairActualMore.
  ///
  /// In en, this message translates to:
  /// **'you did more than your share'**
  String get fairActualMore;

  /// No description provided for @fairActualFair.
  ///
  /// In en, this message translates to:
  /// **'you did about your fair share'**
  String get fairActualFair;

  /// No description provided for @fairActualLess.
  ///
  /// In en, this message translates to:
  /// **'you did less than your share'**
  String get fairActualLess;

  /// No description provided for @joinSignInHint.
  ///
  /// In en, this message translates to:
  /// **'This device signs in as {name}. You stay signed in on your other devices.'**
  String joinSignInHint(String name);

  /// No description provided for @signOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out on this device'**
  String get signOutAction;

  /// No description provided for @signOutHint.
  ///
  /// In en, this message translates to:
  /// **'You stay in the flat and on your other devices.'**
  String get signOutHint;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out on this device?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This device forgets the flat and its flat info. You stay in the flat and signed in on your other devices. To sign in here again, open the invitation and pick your name.'**
  String get signOutConfirmBody;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutConfirm;

  /// No description provided for @memberLogins.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Signed in on 1 device} other{Signed in on {count} devices}}'**
  String memberLogins(int count);

  /// No description provided for @fixedChartTitle.
  ///
  /// In en, this message translates to:
  /// **'How it adds up'**
  String get fixedChartTitle;

  /// No description provided for @fixedChartIntro.
  ///
  /// In en, this message translates to:
  /// **'Each bar is one person\'s month. The costs are in the same order in every bar.'**
  String get fixedChartIntro;

  /// No description provided for @fixedChartBuffer.
  ///
  /// In en, this message translates to:
  /// **'Buffer'**
  String get fixedChartBuffer;

  /// No description provided for @fixedChartCommonPart.
  ///
  /// In en, this message translates to:
  /// **'{amount} shared equally'**
  String fixedChartCommonPart(String amount);

  /// No description provided for @fixedChartRoomPart.
  ///
  /// In en, this message translates to:
  /// **'{amount} for the room ({size} m²)'**
  String fixedChartRoomPart(String amount, String size);

  /// No description provided for @fixedChartPercent.
  ///
  /// In en, this message translates to:
  /// **'{pct} % share'**
  String fixedChartPercent(String pct);

  /// No description provided for @fixedChartIncome.
  ///
  /// In en, this message translates to:
  /// **'{pct} % by income'**
  String fixedChartIncome(String pct);

  /// No description provided for @fixedChartSegment.
  ///
  /// In en, this message translates to:
  /// **'{cost}: {amount}'**
  String fixedChartSegment(String cost, String amount);

  /// No description provided for @notifySetting.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifySetting;

  /// No description provided for @notifySettingHint.
  ///
  /// In en, this message translates to:
  /// **'In the morning: Putzplan tasks due today or tomorrow, or running late, and new important to-dos. Plus a thank-you when someone else finishes a task.'**
  String get notifySettingHint;

  /// No description provided for @notifySettingHintWeb.
  ///
  /// In en, this message translates to:
  /// **'A thank-you when someone else finishes a task, and new important to-dos, while this tab is open. Morning reminders work in the Android and iOS app.'**
  String get notifySettingHintWeb;

  /// No description provided for @notifyDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Allow them in your device or browser settings.'**
  String get notifyDenied;

  /// No description provided for @notifyChannel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifyChannel;

  /// No description provided for @notifyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Putzplan tasks are up'**
  String get notifyReminderTitle;

  /// No description provided for @notifyReminderTitleTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Putzplan tasks tomorrow'**
  String get notifyReminderTitleTomorrow;

  /// No description provided for @notifyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {tasks}'**
  String notifyTomorrow(String tasks);

  /// No description provided for @notifyDueToday.
  ///
  /// In en, this message translates to:
  /// **'Your turn today: {tasks}'**
  String notifyDueToday(String tasks);

  /// No description provided for @notifyOverdue.
  ///
  /// In en, this message translates to:
  /// **'Still open: {tasks}'**
  String notifyOverdue(String tasks);

  /// No description provided for @notifyUpForGrabs.
  ///
  /// In en, this message translates to:
  /// **'Up for grabs: {tasks}'**
  String notifyUpForGrabs(String tasks);

  /// No description provided for @notifyDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{task} is done'**
  String notifyDoneTitle(String task);

  /// No description provided for @notifyThanks1.
  ///
  /// In en, this message translates to:
  /// **'Thanks to {name}, that\'s off the list.'**
  String notifyThanks1(String name);

  /// No description provided for @notifyThanks2.
  ///
  /// In en, this message translates to:
  /// **'{name} took care of it. Nice teamwork!'**
  String notifyThanks2(String name);

  /// No description provided for @notifyThanks3.
  ///
  /// In en, this message translates to:
  /// **'Done by {name}. The flat says thank you.'**
  String notifyThanks3(String name);

  /// No description provided for @notifyThanks4.
  ///
  /// In en, this message translates to:
  /// **'{name} did it. One less thing for everyone.'**
  String notifyThanks4(String name);

  /// No description provided for @notifyThanks5.
  ///
  /// In en, this message translates to:
  /// **'Big thanks to {name}!'**
  String notifyThanks5(String name);

  /// No description provided for @notifyThanks6.
  ///
  /// In en, this message translates to:
  /// **'{name} did it, so the flat is a bit cleaner.'**
  String notifyThanks6(String name);

  /// No description provided for @notifyDoneManyTitle.
  ///
  /// In en, this message translates to:
  /// **'The flat is a bit cleaner'**
  String get notifyDoneManyTitle;

  /// No description provided for @notifyDoneBy.
  ///
  /// In en, this message translates to:
  /// **'{name} did {tasks}'**
  String notifyDoneBy(String name, String tasks);

  /// No description provided for @notifyTodoTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{New important to-do} other{New important to-dos}}'**
  String notifyTodoTitle(int count);

  /// No description provided for @notifyDidItForYou.
  ///
  /// In en, this message translates to:
  /// **'{name} did it for you. Maybe say thanks?'**
  String notifyDidItForYou(String name);

  /// No description provided for @vaultRequestCheck.
  ///
  /// In en, this message translates to:
  /// **'Is that your flat\'s address? Only send if you know it\'s them.'**
  String get vaultRequestCheck;

  /// No description provided for @cleaningClearWeekday.
  ///
  /// In en, this message translates to:
  /// **'Clear the weekday'**
  String get cleaningClearWeekday;

  /// No description provided for @cleaningClearInterval.
  ///
  /// In en, this message translates to:
  /// **'Clear the interval'**
  String get cleaningClearInterval;

  /// No description provided for @cleaningScheduleAll.
  ///
  /// In en, this message translates to:
  /// **'When, for all'**
  String get cleaningScheduleAll;

  /// No description provided for @cleaningScheduleAllTitle.
  ///
  /// In en, this message translates to:
  /// **'When, for all tasks'**
  String get cleaningScheduleAllTitle;

  /// No description provided for @cleaningScheduleAllHint.
  ///
  /// In en, this message translates to:
  /// **'Sets the weekday and interval of every ticked task at once. You can still change single tasks afterwards.'**
  String get cleaningScheduleAllHint;

  /// No description provided for @cleaningDoneByWho.
  ///
  /// In en, this message translates to:
  /// **'Done by'**
  String get cleaningDoneByWho;

  /// No description provided for @awayLeaves.
  ///
  /// In en, this message translates to:
  /// **'Leaves'**
  String get awayLeaves;

  /// No description provided for @awayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get awayToday;

  /// No description provided for @awayBackOn.
  ///
  /// In en, this message translates to:
  /// **'Back on'**
  String get awayBackOn;

  /// No description provided for @awayPickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get awayPickDay;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @backupExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export a backup'**
  String get backupExportAction;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'The whole flat as a file: to-dos, cleaning, money and flat info. Not encrypted.'**
  String get backupExportHint;

  /// No description provided for @backupExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export a backup?'**
  String get backupExportTitle;

  /// No description provided for @backupExportBody.
  ///
  /// In en, this message translates to:
  /// **'The file holds this flat’s to-dos, cleaning plans, tallies, money and flat info. It is not encrypted: anyone who gets it can read the passwords in the flat info.'**
  String get backupExportBody;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get backupExport;

  /// No description provided for @backupImportAction.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupImportAction;

  /// No description provided for @backupImportHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces the to-dos, cleaning and money here. Also for moving the flat to another server.'**
  String get backupImportHint;

  /// No description provided for @backupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get backupImportTitle;

  /// No description provided for @backupImportBody.
  ///
  /// In en, this message translates to:
  /// **'It replaces the to-dos, cleaning plans, tallies and money here with the backup from {date}. Flatmates are matched by name and nobody is removed. The flat info is merged with the notes here.'**
  String backupImportBody(String date);

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupImport;

  /// No description provided for @backupImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a Flatzhare backup.'**
  String get backupImportInvalid;

  /// No description provided for @backupInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Import flat info?'**
  String get backupInfoTitle;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.\n\nTo-dos: {todos}\nCleaning plans: {plans}\nTallies: {tallies}\nExpenses: {expenses}\nFixed costs: {fixedCosts}'**
  String backupRestored(
    int todos,
    int plans,
    int tallies,
    int expenses,
    int fixedCosts,
  );

  /// No description provided for @backupMembersAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flatmate was added by name.} other{{count} flatmates were added by name.}}'**
  String backupMembersAdded(int count);

  /// No description provided for @serverLabel.
  ///
  /// In en, this message translates to:
  /// **'Server: {host}'**
  String serverLabel(String host);

  /// No description provided for @serverTitle.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverTitle;

  /// No description provided for @serverBody.
  ///
  /// In en, this message translates to:
  /// **'Flatzhare can run on your own server. Enter the address of its API. Everyone in a flat uses the same server; invite links bring flatmates to it.'**
  String get serverBody;

  /// No description provided for @serverFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'API address'**
  String get serverFieldLabel;

  /// No description provided for @serverFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for the default server.'**
  String get serverFieldHelper;

  /// No description provided for @serverUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get serverUse;

  /// No description provided for @serverInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an https:// address.'**
  String get serverInvalid;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'No Flatzhare server answers at this address. A self-hosted server must also allow this app\'s web address (CORS).'**
  String get serverUnreachable;

  /// No description provided for @inviteServerNote.
  ///
  /// In en, this message translates to:
  /// **'This flat is on the server {host}. Invite links lead there; whoever types the code picks this server under \"Server\" first.'**
  String inviteServerNote(String host);

  /// No description provided for @vaultOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you the flat info'**
  String vaultOfferTitle(String name);

  /// No description provided for @vaultOfferEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String vaultOfferEntries(int count);

  /// No description provided for @vaultOfferCheck.
  ///
  /// In en, this message translates to:
  /// **'Is {name} one of your flatmates? Only take it if you\'re sure: from now on, your device trusts updates from their devices.'**
  String vaultOfferCheck(String name);

  /// No description provided for @vaultOfferTake.
  ///
  /// In en, this message translates to:
  /// **'Take it'**
  String get vaultOfferTake;

  /// No description provided for @vaultOfferRefuse.
  ///
  /// In en, this message translates to:
  /// **'Not my flatmate'**
  String get vaultOfferRefuse;

  /// No description provided for @vaultOfferDevice.
  ///
  /// In en, this message translates to:
  /// **'Device code: {fingerprint}. It should match the one in their Flat info tab.'**
  String vaultOfferDevice(String fingerprint);

  /// No description provided for @infoSyncedWith.
  ///
  /// In en, this message translates to:
  /// **'Synced with {names}'**
  String infoSyncedWith(String names);

  /// No description provided for @infoNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get infoNotSynced;

  /// No description provided for @infoDeviceCode.
  ///
  /// In en, this message translates to:
  /// **'Only on devices. Your device code: {code}'**
  String infoDeviceCode(String code);

  /// No description provided for @infoAboutTooltip.
  ///
  /// In en, this message translates to:
  /// **'About flat info'**
  String get infoAboutTooltip;

  /// No description provided for @infoAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'How flat info stays private'**
  String get infoAboutTitle;

  /// No description provided for @infoAboutDevices.
  ///
  /// In en, this message translates to:
  /// **'Flat info is encrypted and kept only on your devices. The server never sees it.'**
  String get infoAboutDevices;

  /// No description provided for @infoAboutSync.
  ///
  /// In en, this message translates to:
  /// **'Changes go to every synced device on their own. The server only passes on sealed copies and deletes them within a day.'**
  String get infoAboutSync;

  /// No description provided for @infoAboutJoin.
  ///
  /// In en, this message translates to:
  /// **'A new flatmate asks with the flat\'s address. Someone whose device is synced checks it and sends the info by hand.'**
  String get infoAboutJoin;

  /// No description provided for @infoAboutCode.
  ///
  /// In en, this message translates to:
  /// **'Each device has a code. Compare it on both screens before you send or take the flat info.'**
  String get infoAboutCode;

  /// No description provided for @tallyShortWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get tallyShortWeek;

  /// No description provided for @tallyShortMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get tallyShortMonth;

  /// No description provided for @tallyShortRollingWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get tallyShortRollingWeek;

  /// No description provided for @tallyShortRollingMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get tallyShortRollingMonth;

  /// No description provided for @tallyShortSinceReset.
  ///
  /// In en, this message translates to:
  /// **'Since {start}'**
  String tallyShortSinceReset(String start);

  /// No description provided for @tallyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a box to add a mark, hold it to take one back.'**
  String get tallyHint;

  /// No description provided for @tallyShares.
  ///
  /// In en, this message translates to:
  /// **'Who did how much'**
  String get tallyShares;

  /// No description provided for @tallySharesFair.
  ///
  /// In en, this message translates to:
  /// **'Fair means the same for everyone in the flat.'**
  String get tallySharesFair;

  /// No description provided for @tallyMarks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mark} other{{count} marks}}'**
  String tallyMarks(int count);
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
