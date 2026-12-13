// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Flatzhare';

  @override
  String get tabTodos => 'To-dos';

  @override
  String get tabCleaning => 'Putzplan';

  @override
  String get tabMoney => 'Geld';

  @override
  String get tabInfo => 'WG-Infos';

  @override
  String get welcomeTagline =>
      'Teilt To-dos, Putzplan, Geld und WG-Infos wie das WLAN-Passwort mit euren Mitbewohnern. Ein Konto braucht ihr nicht.';

  @override
  String get welcomeCreate => 'WG erstellen';

  @override
  String get welcomeJoin => 'Mit Einladungscode beitreten';

  @override
  String get createTitle => 'WG erstellen';

  @override
  String get yourNameLabel => 'Dein Name';

  @override
  String get yourNameHint => 'So kennen dich deine Mitbewohner';

  @override
  String get createAction => 'WG erstellen';

  @override
  String get createCodeLabel => 'Euer Einladungscode';

  @override
  String get createCodeNew => 'Andere Wörter';

  @override
  String get createCodeTaken =>
      'Diese Wörter hat schon eine andere WG. Hier sind neue, tippe nochmals auf WG erstellen.';

  @override
  String get joinTitle => 'WG beitreten';

  @override
  String get joinBody =>
      'Frag eine Mitbewohnerin nach dem Einladungscode. Er besteht aus vier Wörtern, z. B. tulip-otter-mango-crane.';

  @override
  String get flatCodeLabel => 'Einladungscode';

  @override
  String get flatCodeHint => 'tulip-otter-mango-crane';

  @override
  String get flatCodeInvalid => 'Ein Einladungscode besteht aus vier Wörtern.';

  @override
  String flatCodeUnknownWords(String words) {
    return 'Nicht in der Wortliste: $words. Prüfe die Schreibweise.';
  }

  @override
  String get inviteSecuring => 'Einladungscode wird gesichert…';

  @override
  String get inviteChecking => 'Einladungscode wird geprüft…';

  @override
  String get joinAction => 'Beitreten';

  @override
  String get fieldRequired => 'Bitte ausfüllen.';

  @override
  String get inviteTitle => 'Mitbewohner einladen';

  @override
  String get inviteWelcome => 'Eure WG ist bereit';

  @override
  String get inviteBody =>
      'Mit diesem Code kann jede Person der WG beitreten. Teile ihn nur mit deinen Mitbewohnern.';

  @override
  String get inviteShare => 'Einladung teilen';

  @override
  String get inviteCopy => 'Code kopieren';

  @override
  String get inviteCopyLink => 'Link kopieren';

  @override
  String inviteShareText(String code, String link) {
    return 'Tritt unserer WG auf Flatzhare bei, mit dem Code $code oder diesem Link $link';
  }

  @override
  String inviteShareTextNoLink(String code) {
    return 'Tritt unserer WG auf Flatzhare bei, mit dem Code $code';
  }

  @override
  String get inviteUnknownTitle => 'Dieses Gerät kennt den Code nicht';

  @override
  String get inviteUnknownBody =>
      'Der Einladungscode ist nur auf euren Geräten gespeichert, nie auf dem Server. Frag deine Mitbewohner danach oder erstelle einen neuen. Der alte Code funktioniert dann nicht mehr.';

  @override
  String get inviteUnknownShort => 'Einladungscode nicht auf diesem Gerät';

  @override
  String get done => 'Fertig';

  @override
  String get settingsTitle => 'WG-Einstellungen';

  @override
  String get settingsFlat => 'WG';

  @override
  String get settingsMembers => 'Mitglieder';

  @override
  String get settingsDevice => 'Dieses Gerät';

  @override
  String get settingsDeviceHint =>
      'Nur auf diesem Gerät. Deine Mitbewohner behalten ihre eigenen.';

  @override
  String get languageLabel => 'Sprache';

  @override
  String languageDevice(String language) {
    return 'Gerätesprache ($language)';
  }

  @override
  String get colorLabel => 'Farbe';

  @override
  String get paletteTeal => 'Petrol';

  @override
  String get paletteBlue => 'Blau';

  @override
  String get paletteViolet => 'Violett';

  @override
  String get palettePink => 'Pink';

  @override
  String get paletteCoral => 'Koralle';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get inviteAction => 'Mitbewohner einladen';

  @override
  String get rotateAction => 'Neuer Einladungscode';

  @override
  String get rotateHint =>
      'Alte Einladungslinks funktionieren dann nicht mehr. Mitglieder bleiben in der WG.';

  @override
  String get rotateConfirmTitle => 'Neuen Einladungscode erstellen?';

  @override
  String get rotateConfirmBody =>
      'Der aktuelle Code und alle Einladungslinks funktionieren sofort nicht mehr. Niemand wird aus der WG entfernt.';

  @override
  String get rotateConfirm => 'Neuer Code';

  @override
  String get memberAway => 'Abwesend';

  @override
  String memberAwayUntil(String date) {
    return 'Abwesend bis $date';
  }

  @override
  String memberAwayRange(String from, String until) {
    return 'Abwesend vom $from bis $until';
  }

  @override
  String memberAwayFrom(String date) {
    return 'Abwesend ab $date';
  }

  @override
  String get memberRemove => 'Aus der WG entfernen';

  @override
  String removeConfirmTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get removeConfirmBody =>
      'Das Gerät verliert den Zugang zur WG. Mit dem Einladungscode ist ein erneuter Beitritt möglich, erstelle also bei Bedarf einen neuen Code.';

  @override
  String get removeConfirm => 'Entfernen';

  @override
  String get awayPickDates => 'Daten wählen';

  @override
  String get awayNoDates => 'Bis zurück';

  @override
  String get awayDialogTitle => 'Wie lange bist du weg?';

  @override
  String get awayDialogBody =>
      'Mit einem Enddatum bist du an diesem Tag automatisch wieder da.';

  @override
  String get leaveAction => 'WG verlassen';

  @override
  String get leaveConfirmTitle => 'Diese WG verlassen?';

  @override
  String get leaveConfirmBody =>
      'Du verlässt die WG auf all deinen Geräten. Mit dem Einladungscode kannst du wieder beitreten.';

  @override
  String get leaveConfirm => 'Verlassen';

  @override
  String get todosEmptyTitle => 'Nichts zu tun';

  @override
  String get todosEmptyBody =>
      'Tippe auf +, um das erste To-do für die WG anzulegen.';

  @override
  String get todoNew => 'Neues To-do';

  @override
  String get todoTextLabel => 'Was ist zu tun?';

  @override
  String get todoPriority => 'Wichtig';

  @override
  String get todoMarkPriority => 'Als wichtig markieren';

  @override
  String get todoUnmarkPriority => 'Nicht mehr wichtig';

  @override
  String todoMetaAddedBy(String name) {
    return 'Von $name';
  }

  @override
  String todoMetaDoneBy(String name) {
    return 'Erledigt von $name';
  }

  @override
  String todosDoneHint(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Erledigt, verschwindet nach $days Tagen',
      one: 'Erledigt, verschwindet nach einem Tag',
    );
    return '$_temp0';
  }

  @override
  String get retry => 'Nochmal versuchen';

  @override
  String get splashSlow => 'Das dauert länger als sonst.';

  @override
  String get splashReload => 'Neu laden';

  @override
  String get errorNetwork => 'Server nicht erreichbar. Prüfe deine Verbindung.';

  @override
  String get errorUnauthorized => 'Dieses Gerät ist kein Mitglied der WG mehr.';

  @override
  String get errorNotFound => 'Nicht gefunden.';

  @override
  String get errorCodeNotFound =>
      'Keine WG mit diesem Code. Prüfe die vier Wörter.';

  @override
  String get errorConflict =>
      'Jemand hat das gerade geändert. Es wurde aktualisiert, bitte nochmal versuchen.';

  @override
  String get errorValidation => 'Bitte prüfe deine Eingabe.';

  @override
  String get errorRateLimited =>
      'Zu viele Versuche. Warte eine Minute und versuch es nochmal.';

  @override
  String get errorUpdateRequired =>
      'Bitte aktualisiere Flatzhare, um es weiter zu nutzen.';

  @override
  String get errorUnknown =>
      'Etwas ist schiefgelaufen. Bitte versuch es nochmal.';

  @override
  String get errorServer => 'Auf dem Server ist etwas schiefgelaufen.';

  @override
  String get offlineBanner =>
      'Du bist offline. Das ist der zuletzt gespeicherte Stand.';

  @override
  String awayDialogTitleOther(String name) {
    return 'Wie lange ist $name weg?';
  }

  @override
  String awayDialogBodyOther(String name) {
    return 'Mit einem Enddatum ist $name an diesem Tag automatisch wieder da.';
  }

  @override
  String get cleaningWhoIsHome => 'Wer ist da';

  @override
  String get cleaningPresent => 'In der WG';

  @override
  String get cleaningAwayToggle => 'Weg';

  @override
  String get flatNameLabel => 'WG-Name';

  @override
  String get flatNameHint => 'z. B. Sonnenseite';

  @override
  String get flatNameHelper =>
      'Steht oben auf jedem Bildschirm. Bitte nicht eure Adresse verwenden, sie schützt eure WG-Infos.';

  @override
  String inviteFlatName(String name) {
    return 'Einladen in $name';
  }

  @override
  String get moneyFormerMember => 'Ehemaliges Mitglied';

  @override
  String get moneyLeftFlat => 'ausgezogen';

  @override
  String get intervalMonthly => 'Monatlich';

  @override
  String get intervalQuarterly => 'Quartal';

  @override
  String get intervalYearly => 'Jährlich';

  @override
  String get amountInvalid => 'Gib einen Betrag wie 12,50 ein (bis 1.000.000).';

  @override
  String get delete => 'Löschen';

  @override
  String get expenseNew => 'Ausgabe erfassen';

  @override
  String get expenseEdit => 'Ausgabe bearbeiten';

  @override
  String get expenseTitleLabel => 'Wofür?';

  @override
  String get expenseTitleHint => 'z. B. Einkauf';

  @override
  String get amountLabel => 'Betrag';

  @override
  String get expensePaidBy => 'Bezahlt von';

  @override
  String get expenseSplitBetween => 'Aufteilen auf';

  @override
  String get expenseSplitNobody => 'Wähle mindestens eine Person.';

  @override
  String expenseSplitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen',
      one: '1 Person',
    );
    return '$_temp0';
  }

  @override
  String expenseSplitEach(String amount) {
    return '$amount pro Person';
  }

  @override
  String expenseSplitAbout(String amount) {
    return 'Etwa $amount pro Person (ganze Rappen/Cents)';
  }

  @override
  String get expenseSplitCustom => 'Ungleich aufteilen';

  @override
  String get expenseSplitEqual => 'Gleich aufteilen';

  @override
  String get expenseSplitByAmount => 'Beträge';

  @override
  String expenseSplitTogether(String sum, String total) {
    return 'Zusammen $sum von $total';
  }

  @override
  String expenseSplitMissing(String amount) {
    return '$amount fehlen';
  }

  @override
  String expenseSplitOver(String amount) {
    return '$amount zu viel';
  }

  @override
  String get expenseDate => 'Datum';

  @override
  String get expenseBookedHint =>
      'Automatisch aus Fixkosten gebucht. Änderungen hier gelten nur für diese Periode.';

  @override
  String expensePaidByName(String name) {
    return 'bezahlt von $name';
  }

  @override
  String expenseYourShare(String amount) {
    return 'dein Anteil $amount';
  }

  @override
  String paymentText(String from, String to) {
    return '$from hat $to bezahlt';
  }

  @override
  String get moneyEmptyTitle => 'Noch keine Ausgaben';

  @override
  String get moneyEmptyBody =>
      'Erfasse, was du für die WG bezahlt hast, und Flatzhare rechnet aus, wer wem etwas schuldet.';

  @override
  String get moneyBalances => 'Kontostand';

  @override
  String get moneySettleUp => 'Ausgleichen';

  @override
  String get moneyExpensesAndPayments => 'Ausgaben und Zahlungen';

  @override
  String get moneyHistoryTitle => 'Verlauf';

  @override
  String get moneyHistoryEmpty => 'Noch keine Änderungen.';

  @override
  String balanceGetsBack(String amount) {
    return 'bekommt $amount';
  }

  @override
  String balanceOwes(String amount) {
    return 'schuldet $amount';
  }

  @override
  String get balanceSettled => 'ausgeglichen';

  @override
  String transferPays(String from, String to, String amount) {
    return '$from zahlt $to $amount';
  }

  @override
  String get settleMarkPaid => 'Als bezahlt markieren';

  @override
  String get settleConfirmTitle => 'Als bezahlt markieren?';

  @override
  String settleConfirmBody(String from, String to, String amount) {
    return '$from hat $to $amount ausserhalb der App bezahlt, bar oder per Überweisung. Das bleibt im Verlauf.';
  }

  @override
  String get fixedCostsTitle => 'Fixkosten';

  @override
  String get fixedCostsIntro =>
      'Miete, Internet und Ähnliches. Sie laufen getrennt von den Salden: Jeden Monat zahlen alle ihren Teil an die Person, die die Rechnung bezahlt, oder aufs WG-Konto.';

  @override
  String get fixedCostsNone => 'Noch keine Fixkosten';

  @override
  String get fixedCostsNoneHint =>
      'Tippe auf +, um Miete oder Internet zu erfassen.';

  @override
  String get fixedCostNew => 'Fixkosten erfassen';

  @override
  String get fixedCostEdit => 'Fixkosten bearbeiten';

  @override
  String get fixedCostTitleHint => 'z. B. Miete';

  @override
  String get fixedCostAmountLabel => 'Betrag pro Periode';

  @override
  String get fixedCostPaidBy => 'Wer zahlt Vermieter oder Anbieter';

  @override
  String get fixedCostPaidByHint =>
      'Diese Person bekommt die Anteile der anderen zurück.';

  @override
  String get fixedCostNoPayer => 'Niemand, ein WG-Konto';

  @override
  String get fixedCostNoPayerHint => 'Alle zahlen ihren Teil aufs WG-Konto.';

  @override
  String get fixedCostPaused => 'pausiert';

  @override
  String fixedCostDeleteTitle(String title) {
    return '„$title“ löschen?';
  }

  @override
  String get fixedCostDeleteBody =>
      'Er fällt aus dem Monatsbetrag aller heraus.';

  @override
  String get historyServer => 'Automatisch';

  @override
  String historyExpenseCreated(String who, String title, String amount) {
    return '$who: „$title“ erfasst ($amount)';
  }

  @override
  String historyExpenseAmountChanged(
    String who,
    String title,
    String from,
    String to,
  ) {
    return '$who: „$title“ von $from auf $to geändert';
  }

  @override
  String historyExpenseUpdated(String who, String title) {
    return '$who: „$title“ bearbeitet';
  }

  @override
  String historyExpenseDeleted(String who, String title, String amount) {
    return '$who: „$title“ gelöscht ($amount)';
  }

  @override
  String historyExpenseBooked(String title, String amount) {
    return '„$title“ gebucht ($amount)';
  }

  @override
  String historyFixedCostCreated(String who, String title, String amount) {
    return '$who: Fixkosten „$title“ erfasst ($amount)';
  }

  @override
  String historyFixedCostUpdated(String who, String title) {
    return '$who: Fixkosten „$title“ bearbeitet';
  }

  @override
  String historyFixedCostDeleted(String who, String title) {
    return '$who: Fixkosten „$title“ gelöscht';
  }

  @override
  String historySettlementCreated(
    String who,
    String from,
    String to,
    String amount,
  ) {
    return '$who: Zahlung von $from an $to erfasst ($amount)';
  }

  @override
  String historySettlementDeleted(
    String who,
    String from,
    String to,
    String amount,
  ) {
    return '$who: Zahlung von $from an $to entfernt ($amount)';
  }

  @override
  String historyUnknown(String who) {
    return '$who: etwas geändert (App aktualisieren, um es zu sehen)';
  }

  @override
  String get edit => 'Bearbeiten';

  @override
  String get dayToday => 'heute';

  @override
  String get dayYesterday => 'gestern';

  @override
  String get cleaningPlansTitle => 'Pläne';

  @override
  String get cleaningPlanAdd => 'Weiteren Plan anlegen';

  @override
  String get cleaningSetupTitle => 'Putzplan einrichten';

  @override
  String get cleaningSetupBody =>
      'Wählt die Aufgaben eurer WG und wie ihr sie teilt. Die App kann reihum verteilen, oder alle nehmen sich frei. Alles lässt sich später ändern.';

  @override
  String get cleaningSetupAction => 'Plan einrichten';

  @override
  String get cleaningDone => 'Erledigt';

  @override
  String get cleaningMarkDone => 'Als erledigt markieren';

  @override
  String get cleaningTakeOver => 'Übernehmen';

  @override
  String cleaningTakeOverHint(String assignee) {
    return 'Statt $assignee erledigt, du wählst von wem';
  }

  @override
  String get cleaningTakeOverMineHint =>
      'Statt dir erledigt, du wählst von wem';

  @override
  String get cleaningUndoDone => '„Erledigt“ zurücknehmen';

  @override
  String get cleaningNeverDone => 'Noch nie erledigt';

  @override
  String get cleaningNobodyHome => 'Niemand zu Hause';

  @override
  String cleaningDoneOn(String day) {
    return 'Erledigt $day';
  }

  @override
  String cleaningLastDone(String name, String day) {
    return 'Zuletzt von $name, $day';
  }

  @override
  String cleaningRoundProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String cleaningOverdueBy(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage überfällig',
      one: '1 Tag überfällig',
    );
    return '$_temp0';
  }

  @override
  String get cleaningDueToday => 'Heute fällig';

  @override
  String get cleaningDueTomorrow => 'Morgen fällig';

  @override
  String cleaningDueOn(String date) {
    return 'Fällig am $date';
  }

  @override
  String cleaningScheduleInterval(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Tage',
      one: 'Jeden Tag',
    );
    return '$_temp0';
  }

  @override
  String get cleaningModeLabel => 'Wie Aufgaben verteilt werden';

  @override
  String get cleaningModeRotation => 'Reihum';

  @override
  String get cleaningModePool => 'Freie Wahl';

  @override
  String get cleaningModeRotationHelp =>
      'Wird eine Aufgabe fällig, gibt die App sie der Person, die da ist und bisher am wenigsten gemacht hat. Aufwendige Aufgaben zählen mehr, Tage weg zählen nicht. Abgeben oder übernehmen geht jederzeit.';

  @override
  String get cleaningModePoolHelp =>
      'Alle sehen alle Aufgaben. Wer eine erledigt, hakt sie ab, damit niemand sie doppelt macht. Ist alles erledigt, beginnt eine neue Runde. Eine Aufgabe kommt auch von selbst wieder, wenn ihre Zeit um ist.';

  @override
  String get cleaningTaskNew => 'Neue Aufgabe';

  @override
  String get cleaningTaskEdit => 'Aufgabe bearbeiten';

  @override
  String get cleaningTaskName => 'Aufgabe';

  @override
  String get cleaningTaskNameHint => 'z. B. Bad putzen';

  @override
  String get cleaningTaskNameMissing => 'Gib der Aufgabe einen Namen.';

  @override
  String get cleaningScheduleLabel => 'Wann';

  @override
  String get cleaningIntervalLabel => 'Alle';

  @override
  String get cleaningIntervalSuffix => 'Tage';

  @override
  String cleaningIntervalInvalid(int max) {
    return 'Gib eine Zahl von 1 bis $max ein.';
  }

  @override
  String get cleaningSuggestBathroom => 'Bad putzen';

  @override
  String get cleaningSuggestKitchen => 'Küche putzen';

  @override
  String get cleaningSuggestTrash => 'Müll rausbringen';

  @override
  String get cleaningSuggestVacuum => 'Staubsaugen';

  @override
  String get cleaningSuggestFloors => 'Böden wischen';

  @override
  String get cleaningSuggestionsHint =>
      'Entferne den Haken bei allem, was ihr nicht braucht. Tippe auf eine Aufgabe, um sie anzupassen.';

  @override
  String get cleaningPlanDefaultName => 'Putzplan';

  @override
  String get cleaningPlanNew => 'Neuer Plan';

  @override
  String get cleaningPlanEdit => 'Plan bearbeiten';

  @override
  String get cleaningPlanName => 'Name des Plans';

  @override
  String get cleaningPlanNameHint => 'z. B. Wochenputz';

  @override
  String get cleaningPlanNameMissing => 'Gib dem Plan einen Namen.';

  @override
  String get cleaningPlanNeedsTask => 'Wähle mindestens eine Aufgabe.';

  @override
  String cleaningPlanDeleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get cleaningPlanDeleteBody =>
      'Die Aufgaben und ihr Verlauf werden für alle gelöscht.';

  @override
  String get cleaningTasksLabel => 'Aufgaben';

  @override
  String cleaningTasksChosen(int n) {
    return '$n ausgewählt';
  }

  @override
  String get cleaningTaskAdd => 'Aufgabe hinzufügen';

  @override
  String get cleaningTaskRemovedOnSave => 'Wird beim Speichern entfernt';

  @override
  String get tallyTitle => 'Strichliste';

  @override
  String get tallyEmpty => 'Noch keine Strichliste';

  @override
  String get tallyHelp =>
      'Mach einen Strich, wenn jemand eine kleine Aufgabe erledigt, z. B. die Spülmaschine ausräumen, und sieh, wer sie zuletzt wie oft gemacht hat.';

  @override
  String get tallyNew => 'Neue Strichliste';

  @override
  String get tallyEdit => 'Strichliste bearbeiten';

  @override
  String get tallyName => 'Was wird gezählt';

  @override
  String get tallyNameHint => 'z. B. Spülmaschine ausräumen';

  @override
  String get tallyNameMissing => 'Gib der Liste einen Namen.';

  @override
  String get tallyPeriodLabel => 'Zählen pro';

  @override
  String get tallyPeriodWeek => 'Woche';

  @override
  String get tallyPeriodMonth => 'Monat';

  @override
  String tallyDeleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get tallyDeleteBody => 'Alle Striche werden für alle gelöscht.';

  @override
  String tallyThisWeek(String start, String end) {
    return 'Diese Woche, $start bis $end';
  }

  @override
  String tallyThisMonth(String end) {
    return 'Diesen Monat, bis $end';
  }

  @override
  String tallyLastWeek(String list) {
    return 'Letzte Woche $list';
  }

  @override
  String tallyLastMonth(String list) {
    return 'Letzter Monat $list';
  }

  @override
  String tallyAddFor(String name) {
    return '+1 für $name';
  }

  @override
  String get tallyRolling => 'Fortlaufend';

  @override
  String get tallyRollingHintWeek =>
      'Immer die letzten 7 Tage: Jeden Tag fällt derselbe Wochentag von vor einer Woche weg.';

  @override
  String get tallyRollingHintMonth =>
      'Immer die letzten 4 Wochen: Jeden Montag fällt die Woche von vor einem Monat weg.';

  @override
  String get tallyCalendarHintWeek => 'Fängt jeden Montag wieder bei null an.';

  @override
  String get tallyCalendarHintMonth =>
      'Fängt jeden Monatsersten wieder bei null an.';

  @override
  String tallyRollingWeek(String start) {
    return 'Letzte 7 Tage, seit $start';
  }

  @override
  String tallyRollingMonth(String start) {
    return 'Letzte 4 Wochen, seit $start';
  }

  @override
  String tallySinceReset(String start) {
    return 'Seit dem Zurücksetzen am $start';
  }

  @override
  String tallyBefore(String list) {
    return 'Davor $list';
  }

  @override
  String get tallyReset => 'Auf null setzen';

  @override
  String tallyResetTitle(String name) {
    return '„$name“ auf null setzen?';
  }

  @override
  String get tallyResetBody =>
      'Alle fangen jetzt wieder bei null an. Frühere Striche zählen nicht mehr.';

  @override
  String todoAge(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vor $days Tagen',
      one: 'gestern',
      zero: 'heute',
    );
    return '$_temp0';
  }

  @override
  String todoMetaWithAge(String who, String age) {
    return '$who, $age';
  }

  @override
  String todoMetaAddedAge(String age) {
    return 'Hinzugefügt $age';
  }

  @override
  String get todoReorderHint => 'Lange drücken zum Verschieben';

  @override
  String get flatmatesHint =>
      'Name einer Mitbewohnerin oder eines Mitbewohners';

  @override
  String joinFlatName(String flat) {
    return 'Du trittst $flat bei';
  }

  @override
  String get joinWhoAreYou => 'Wer bist du?';

  @override
  String get joinSomeoneNew => 'Jemand Neues';

  @override
  String get joinPickYourself => 'Wähl deinen Namen oder Jemand Neues.';

  @override
  String get joinMemberGone =>
      'Diese Person ist nicht mehr in der WG. Wähl nochmal.';

  @override
  String get memberNotJoined => 'Noch nicht beigetreten';

  @override
  String get addFlatmate => 'Mitbewohner hinzufügen';

  @override
  String get splitTitle => 'Wie geteilt wird';

  @override
  String get splitModeEqual => 'Gleich';

  @override
  String get splitModeArea => 'Nach Zimmergrösse';

  @override
  String get splitModePercent => 'Nach Prozent';

  @override
  String get splitModeIncome => 'Nach Einkommen';

  @override
  String get splitEqualHint => 'Alle zahlen gleich viel.';

  @override
  String get splitAreaHint =>
      'Gemeinschaftsfläche gleich, der Rest nach Zimmergrösse.';

  @override
  String get splitPercentHint =>
      'Legt die Anteile selbst fest. Zusammen müssen es 100 % sein.';

  @override
  String get splitIncomeHint =>
      'Wer mehr verdient, zahlt mehr, im Verhältnis zum Nettoeinkommen.';

  @override
  String get splitEqualShareLabel => 'Gleich geteilt';

  @override
  String get splitEqualShareHint =>
      'Üblich sind 50 %. Mit 0 % zählt nur die Zimmergrösse.';

  @override
  String get splitEqualShareInvalid => '0 bis 100';

  @override
  String get splitRoomLabel => 'Zimmer';

  @override
  String get splitRoomInvalid => 'Eine Grösse bis 999,9';

  @override
  String get splitPercentLabel => 'Anteil';

  @override
  String get splitPercentInvalid =>
      '0 bis 100, höchstens zwei Nachkommastellen';

  @override
  String splitPercentLeft(String left) {
    return '$left % fehlen';
  }

  @override
  String splitPercentOver(String over) {
    return '$over % zu viel';
  }

  @override
  String splitPercentSum(String total) {
    return 'Zusammen: $total %';
  }

  @override
  String get splitPercentTotal => 'Die Prozente müssen zusammen 100 ergeben.';

  @override
  String get splitIncomeLabel => 'Netto pro Monat';

  @override
  String get splitIncomeInvalid => 'Bis 500.000';

  @override
  String get splitIncomePrivacy =>
      'Alle in der WG sehen diese Beträge, und sie liegen auf dem Server. Gerundete Zahlen reichen.';

  @override
  String get splitLeaveEmpty =>
      'Ein leeres Feld lässt die Person aus. Wer später einzieht, ist erst dabei, wenn ihr die Person hier eintragt.';

  @override
  String get splitNobody => 'Trag mindestens eine Person ein.';

  @override
  String get splitAmountLabel => 'Betrag';

  @override
  String get splitSetByHand => 'von Hand';

  @override
  String get splitHandSetHint =>
      'Tippt einen Anteil ein, um ihn festzulegen (z. B. Balkon). Der Rest geht nach Zimmergrösse.';

  @override
  String get splitAreaLeaveEmpty =>
      'Lasst eine Zeile leer, um jemanden auszulassen. Neue zählen erst, wenn ihr sie hier eintragt.';

  @override
  String get splitHandSetTooMuch =>
      'Die von Hand gesetzten Anteile sind höher als der Betrag.';

  @override
  String get splitHandSetAll =>
      'Wenn alle von Hand gesetzt sind, müssen die Anteile zusammen den Betrag ergeben.';

  @override
  String get fixedCostBufferLabel => 'Puffer pro Person und Monat';

  @override
  String get fixedCostBufferHint =>
      'Kommt für alle dazu, die etwas zahlen, zum Beispiel um Geld für die jährliche Nebenkostenabrechnung zurückzulegen. Leer lassen für keinen.';

  @override
  String fixedCostBufferEach(String amount) {
    return '+ $amount Puffer pro Person';
  }

  @override
  String get fixedCostSplitEqually => 'Gleich teilen';

  @override
  String get fixedCostSplitEquallyHint =>
      'Für Nebenkosten oder Internet: Alle zahlen gleich viel, egal wie die WG sonst teilt.';

  @override
  String get fixedCostSplitEquallyTag => 'gleich geteilt';

  @override
  String get fixedCostsMonthTotal => 'Pro Monat';

  @override
  String get fixedCostsCosts => 'Kosten';

  @override
  String fixedCostsPerMonth(String amount) {
    return '$amount pro Monat';
  }

  @override
  String fixedCostsNamePays(String name, String amount) {
    return '$name zahlt $amount pro Monat';
  }

  @override
  String fixedCostsTogether(String amount) {
    return 'Zusammen $amount pro Monat';
  }

  @override
  String fixedTotalPayTo(String amount, String name) {
    return '$amount an $name';
  }

  @override
  String fixedTotalGets(String amount) {
    return 'bekommt $amount von den anderen';
  }

  @override
  String fixedTotalBuffer(String amount) {
    return 'inkl. $amount Puffer';
  }

  @override
  String fixedSplitIntro(String amount) {
    return 'Die Kosten, die nicht „gleich geteilt“ sind, ergeben zusammen $amount pro Monat. So wird das aufgeteilt.';
  }

  @override
  String fixedSplitEqualPreview(String amount) {
    return '$amount pro Person und Monat';
  }

  @override
  String get splitCommonByPercent => 'In Prozent';

  @override
  String get splitCommonByArea => 'Aus Wohnungsgrösse';

  @override
  String get splitCommonHint => 'Küche, Bad, Flur: wird gleich geteilt.';

  @override
  String get splitTotalAreaLabel => 'Ganze Wohnung';

  @override
  String get splitTotalAreaInvalid => 'Eine Grösse bis 9999,9';

  @override
  String splitCommonFromArea(String area, String pct) {
    return '$area m² Gemeinschaftsfläche, also werden $pct % gleich geteilt.';
  }

  @override
  String splitSummaryCommonPct(String pct) {
    return '$pct % gleich geteilt';
  }

  @override
  String splitSummaryFlatArea(String area) {
    return 'Wohnung $area m²';
  }

  @override
  String historyFixedSplitUpdated(String who) {
    return '$who hat geändert, wie die Fixkosten geteilt werden';
  }

  @override
  String cleaningScheduleAfterDone(String span) {
    return 'Wieder fällig $span nach dem Erledigen';
  }

  @override
  String cleaningScheduleWeekday(String day) {
    return 'Jeden $day';
  }

  @override
  String cleaningScheduleEveryOn(String every, String day) {
    return '$every am $day';
  }

  @override
  String cleaningScheduleEveryFrom(String every, String day) {
    return '$every, ab einem $day';
  }

  @override
  String cleaningEveryWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Wochen',
      one: 'Jede Woche',
    );
    return '$_temp0';
  }

  @override
  String cleaningEveryMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Monate',
      one: 'Jeden Monat',
    );
    return '$_temp0';
  }

  @override
  String cleaningSpanDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String cleaningSpanWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wochen',
      one: '1 Woche',
    );
    return '$_temp0';
  }

  @override
  String cleaningSpanMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get cleaningIntervalWeeks => 'Wochen';

  @override
  String get cleaningIntervalMonths => 'Monate';

  @override
  String get cleaningIntervalUnitHint =>
      'Tippen wechselt zwischen Tagen, Wochen und Monaten';

  @override
  String get cleaningWeekdayBox => 'An einem Wochentag';

  @override
  String get cleaningIntervalBox => 'Intervall';

  @override
  String get cleaningScheduleMissing =>
      'Wähle einen Wochentag, ein Intervall oder beides.';

  @override
  String get cleaningSmallTask => 'Kleine Aufgabe';

  @override
  String get cleaningSmallTaskHint =>
      'Zählt in der Rotation ein Drittel, z. B. Müll rausbringen.';

  @override
  String get cleaningDidYouDoIt => 'Hast du\'s gemacht?';

  @override
  String get cleaningYesMe => 'Ja, ich';

  @override
  String get cleaningNoItWas => 'Nein, es war';

  @override
  String get cleaningWasUp => 'war dran';

  @override
  String get splitCommonTitle => 'Gemeinschaftsfläche';

  @override
  String get splitRoomsTitle => 'Zimmer';

  @override
  String get ok => 'OK';

  @override
  String tallyRemoveFor(String name) {
    return '−1 für $name';
  }

  @override
  String expenseDeleteTitle(String title) {
    return '„$title“ löschen?';
  }

  @override
  String get expenseDeleteBody => 'Die Salden ändern sich für alle.';

  @override
  String get paymentDeleteTitle => 'Diese Zahlung löschen?';

  @override
  String paymentDeleteBody(String from, String to, String amount) {
    return '$from hat $to $amount bezahlt. Ohne sie ist die Schuld wieder offen.';
  }

  @override
  String get memberNameTitle => 'Name';

  @override
  String get flatmateRemove => 'Entfernen';

  @override
  String get infoNew => 'Neuer Eintrag';

  @override
  String get infoNoteLabel => 'Notiz';

  @override
  String get infoNoteHint =>
      'Die erste Zeile ist der Titel. Links und E-Mail-Adressen lassen sich antippen.';

  @override
  String infoDeleteTitle(String title) {
    return '«$title» löschen?';
  }

  @override
  String get infoDeleteBody =>
      'Er verschwindet auf allen Geräten, die die WG-Infos von dir bekommen.';

  @override
  String get infoEmptyTitle => 'Noch nichts da';

  @override
  String get infoEmptyBody =>
      'Hier haben WLAN, Türcodes und die Nummer der Verwaltung Platz, für alle in der WG.';

  @override
  String get infoAddNote => 'Notiz hinzufügen';

  @override
  String get infoCopy => 'Kopieren';

  @override
  String infoImportSummary(int added, int changed, int removed) {
    return 'Neu: $added Geändert: $changed Entfernt: $removed';
  }

  @override
  String get infoImportNothing => 'Nichts Neues in dieser Datei.';

  @override
  String get infoPrivacyWeb =>
      'Im Browser ist dieser Schutz schwächer als in der App.';

  @override
  String get vaultAskButton => 'WG-Infos von Mitbewohnenden holen';

  @override
  String get vaultAskTitle => 'Adresse eingeben';

  @override
  String get vaultAskBody =>
      'Tippe die Adresse der WG ein. Jemand aus der WG prüft sie und schickt dir die WG-Infos.';

  @override
  String get vaultAskNobody =>
      'Noch niemand aus deiner WG hat die App. Sobald jemand sie hat, frag nochmals.';

  @override
  String get vaultWaitingTitle => 'Warten auf Mitbewohnende';

  @override
  String vaultWaitingBody(String fingerprint) {
    return 'Jemand aus der WG muss bestätigen. Falls gefragt: Dein Gerätecode ist $fingerprint.';
  }

  @override
  String get vaultDeclinedTitle => 'Jemand hat abgelehnt';

  @override
  String get vaultDeclinedBody =>
      'Prüft die Adresse zusammen und versuch es nochmals.';

  @override
  String get vaultTryAgain => 'Nochmals versuchen';

  @override
  String vaultRequestTitle(String name) {
    return '$name möchte die WG-Infos';
  }

  @override
  String vaultRequestTyped(String address) {
    return 'Eingetippte Adresse: $address';
  }

  @override
  String vaultRequestDevice(String fingerprint) {
    return 'Gerätecode: $fingerprint. Er sollte zu dem auf ihrem Bildschirm passen.';
  }

  @override
  String get vaultSend => 'Schicken';

  @override
  String get vaultDecline => 'Ablehnen';

  @override
  String get vaultSomeone => 'Jemand aus der WG';

  @override
  String vaultReceived(int added, int changed, int removed) {
    return 'Von Mitbewohnenden aktualisiert. Neu: $added Geändert: $changed Entfernt: $removed';
  }

  @override
  String get vaultStaleTitle => 'Neuer Einladungscode';

  @override
  String get vaultStaleBody =>
      'Jemand hat einen neuen Einladungscode gemacht. Tippe ihn hier ein, damit die WG-Infos mit allen synchron bleiben.';

  @override
  String get vaultStaleUse => 'Code verwenden';

  @override
  String get vaultStaleWrong =>
      'Das ist nicht der aktuelle Einladungscode dieser WG.';

  @override
  String get cleaningHistoryTitle => 'Wer hat was gemacht';

  @override
  String get cleaningHistoryOpen => 'Verlauf';

  @override
  String get cleaningHistory4Weeks => '4 Wochen';

  @override
  String get cleaningHistory3Months => '3 Monate';

  @override
  String get cleaningHistoryYear => '1 Jahr';

  @override
  String get cleaningHistoryEmpty =>
      'In diesem Zeitraum wurde noch nichts erledigt.';

  @override
  String cleaningHistoryTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String cleaningHistoryHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count× eingesprungen',
      one: 'einmal eingesprungen',
    );
    return '$_temp0';
  }

  @override
  String cleaningHistoryShare(String share, String fair) {
    return '$share fair $fair';
  }

  @override
  String cleaningHistoryFor(String name) {
    return 'für $name';
  }

  @override
  String get cleaningHistoryOthers => 'Andere';

  @override
  String get cleaningHistoryInfo => 'So wird verteilt';

  @override
  String get cleaningHistoryInfoAssign =>
      'Jede Aufgabe bekommt, wer in den letzten 4 Wochen am wenigsten im Vergleich zum fairen Anteil gemacht hat.';

  @override
  String get cleaningHistoryInfoFair =>
      'Fairer Anteil: Jede erledigte Aufgabe wird gleichmäßig auf alle verteilt, die an dem Tag da waren. Tage, an denen du weg bist, zählen in keine Richtung.';

  @override
  String get cleaningHistoryInfoSmall =>
      'Eine kleine Aufgabe zählt ein Drittel einer normalen.';

  @override
  String get cleaningHistoryInfoTie =>
      'Bei Gleichstand bekommt sie, wer diese Aufgabe am längsten nicht gemacht hat. So kommt jede Aufgabe reihum.';

  @override
  String get cleaningHistoryInfoForget =>
      'Was älter als 4 Wochen ist, zählt nicht mehr. Ein verpasster oder übernommener Monat gleicht sich aus, danach fangen alle neu an.';

  @override
  String get cleaningHistoryInfoChart =>
      'Dieses Diagramm kann weiter zurückschauen: Es zeigt, wie viel jede Person im Vergleich zum fairen Anteil gemacht hat und wer für andere eingesprungen ist. Pool-Pläne verteilen nichts, zählen hier aber auch mit.';

  @override
  String get flatDeletedTitle => 'WG gelöscht';

  @override
  String get flatDeletedBody =>
      'Die WG und alles darin ist gelöscht. Du kannst eine neue WG gründen oder einer anderen beitreten.';

  @override
  String get errorFlatDeleted => 'Diese WG wurde gelöscht.';

  @override
  String get deleteFlatAction => 'WG löschen';

  @override
  String get deleteFlatAskAction => 'Löschen der WG anfragen';

  @override
  String deleteFlatConfirmTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get deleteFlatConfirmBody =>
      'Alles darin wird gelöscht: To-dos, Geld, Putzplan und WG-Infos.';

  @override
  String get deleteFlatContinue => 'Weiter';

  @override
  String get deleteFlatPermanentTitle => 'Das ist endgültig';

  @override
  String get deleteFlatPermanentBody =>
      'Die WG wird für alle gelöscht und lässt sich nicht wiederherstellen. Exportiere vorher die WG-Infos, wenn du sie behalten willst.';

  @override
  String get deleteFlatForGood => 'Endgültig löschen';

  @override
  String get deleteFlatAskTitle => 'Mitbewohner fragen?';

  @override
  String get deleteFlatAskBody =>
      'Die WG wird gelöscht, sobald eine Person zustimmt. Stimmt innerhalb von 7 Tagen niemand zu, verfällt die Anfrage.';

  @override
  String get deleteFlatAsk => 'Fragen';

  @override
  String deletionTheirsTitle(String name) {
    return '$name möchte die WG löschen';
  }

  @override
  String deletionTheirsBody(String date) {
    return 'Alles wird für alle gelöscht: To-dos, Geld, Putzplan und WG-Infos. Stimmt niemand zu, verfällt die Anfrage am $date.';
  }

  @override
  String get deletionMineTitle => 'Du hast angefragt, die WG zu löschen';

  @override
  String deletionMineBody(String date) {
    return 'Sie wird gelöscht, sobald jemand zustimmt. Sonst verfällt die Anfrage am $date.';
  }

  @override
  String get deletionKeep => 'Behalten';

  @override
  String get deletionWithdraw => 'Zurückziehen';

  @override
  String get deletionConfirm => 'Löschen';

  @override
  String get deletionSomeone => 'Jemand';

  @override
  String nameTaken(String name) {
    return '$name gibt es schon. Ergänze einen Anfangsbuchstaben oder einen Spitznamen, damit man euch auseinanderhält.';
  }

  @override
  String get nameIsYours =>
      'Das ist dein eigener Name. Trag hier eine andere Mitbewohnerin oder einen anderen Mitbewohner ein.';

  @override
  String nameUnclaimed(String name) {
    return '$name steht schon auf der Liste. Wenn du das bist, wähl oben deinen Namen; sonst ergänze einen Anfangsbuchstaben oder einen Spitznamen.';
  }

  @override
  String get errorNameTaken =>
      'Diesen Namen hat schon jemand in der WG. Ergänze einen Anfangsbuchstaben oder einen Spitznamen, damit man euch auseinanderhält.';

  @override
  String get fairGuessTitle => 'Bevor du nachschaust';

  @override
  String get fairGuessQuestion =>
      'Was schätzt du: Wie viel vom Putzen hast du in den letzten 4 Wochen gemacht?';

  @override
  String get fairGuessMore => 'Mehr als meinen Anteil';

  @override
  String get fairGuessFair => 'Ungefähr meinen Anteil';

  @override
  String get fairGuessLess => 'Weniger als meinen Anteil';

  @override
  String get fairGuessNote =>
      'Deine Schätzung bleibt nur auf diesem Gerät. Wir fragen in etwa einem Monat wieder.';

  @override
  String get fairGuessSkip => 'Überspringen';

  @override
  String fairGuessYours(String guess) {
    return 'Deine Schätzung: $guess';
  }

  @override
  String get fairGuessRight => 'Richtig geschätzt';

  @override
  String fairGuessWrong(String actual) {
    return 'Nicht ganz: $actual';
  }

  @override
  String get fairActualMore => 'du hast mehr als deinen Anteil gemacht';

  @override
  String get fairActualFair => 'du hast ungefähr deinen Anteil gemacht';

  @override
  String get fairActualLess => 'du hast weniger als deinen Anteil gemacht';

  @override
  String joinSignInHint(String name) {
    return 'Dieses Gerät meldet sich als $name an. Auf deinen anderen Geräten bleibst du angemeldet.';
  }

  @override
  String get signOutAction => 'Auf diesem Gerät abmelden';

  @override
  String get signOutHint =>
      'Du bleibst in der WG und auf deinen anderen Geräten angemeldet.';

  @override
  String get signOutConfirmTitle => 'Auf diesem Gerät abmelden?';

  @override
  String get signOutConfirmBody =>
      'Dieses Gerät vergisst die WG und die WG-Infos. Du bleibst in der WG und auf deinen anderen Geräten angemeldet. Um dich hier wieder anzumelden, öffne die Einladung und wähl deinen Namen.';

  @override
  String get signOutConfirm => 'Abmelden';

  @override
  String memberLogins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auf $count Geräten angemeldet',
      one: 'Auf 1 Gerät angemeldet',
    );
    return '$_temp0';
  }

  @override
  String get fixedChartTitle => 'So setzt es sich zusammen';

  @override
  String get fixedChartIntro =>
      'Jeder Balken ist der Monat einer Person. Die Kosten stehen in jedem Balken in derselben Reihenfolge.';

  @override
  String get fixedChartBuffer => 'Puffer';

  @override
  String fixedChartCommonPart(String amount) {
    return '$amount gleich geteilt';
  }

  @override
  String fixedChartRoomPart(String amount, String size) {
    return '$amount fürs Zimmer ($size m²)';
  }

  @override
  String fixedChartPercent(String pct) {
    return '$pct % Anteil';
  }

  @override
  String fixedChartIncome(String pct) {
    return '$pct % nach Einkommen';
  }

  @override
  String fixedChartSegment(String cost, String amount) {
    return '$cost: $amount';
  }

  @override
  String get notifySetting => 'Benachrichtigungen';

  @override
  String get notifySettingHint =>
      'Am Morgen: Putzplan-Aufgaben, die heute oder morgen fällig oder schon spät sind, und neue wichtige To-dos. Dazu ein Dankeschön, wenn jemand anderes etwas erledigt.';

  @override
  String get notifySettingHintWeb =>
      'Ein Dankeschön, wenn jemand anderes etwas erledigt, und neue wichtige To-dos, solange dieser Tab offen ist. Morgendliche Erinnerungen gibt es in der Android- und iOS-App.';

  @override
  String get notifyDenied =>
      'Benachrichtigungen sind blockiert. Erlaube sie in den Einstellungen des Geräts oder Browsers.';

  @override
  String get notifyChannel => 'Erinnerungen';

  @override
  String get notifyReminderTitle => 'Putzplan: Aufgaben stehen an';

  @override
  String get notifyReminderTitleTomorrow =>
      'Putzplan: Morgen stehen Aufgaben an';

  @override
  String notifyTomorrow(String tasks) {
    return 'Morgen: $tasks';
  }

  @override
  String notifyDueToday(String tasks) {
    return 'Heute bist du dran: $tasks';
  }

  @override
  String notifyOverdue(String tasks) {
    return 'Noch offen: $tasks';
  }

  @override
  String notifyUpForGrabs(String tasks) {
    return 'Wer mag: $tasks';
  }

  @override
  String notifyDoneTitle(String task) {
    return '$task ist erledigt';
  }

  @override
  String notifyThanks1(String name) {
    return 'Dank $name ist das erledigt.';
  }

  @override
  String notifyThanks2(String name) {
    return '$name hat sich darum gekümmert. Starkes Team!';
  }

  @override
  String notifyThanks3(String name) {
    return 'Erledigt von $name. Die WG sagt danke.';
  }

  @override
  String notifyThanks4(String name) {
    return '$name hat\'s gemacht. Eins weniger für alle.';
  }

  @override
  String notifyThanks5(String name) {
    return 'Grosses Dankeschön an $name!';
  }

  @override
  String notifyThanks6(String name) {
    return '$name hat\'s gemacht, die WG ist ein bisschen sauberer.';
  }

  @override
  String get notifyDoneManyTitle => 'Die WG ist ein bisschen sauberer';

  @override
  String notifyDoneBy(String name, String tasks) {
    return '$name hat $tasks erledigt';
  }

  @override
  String notifyTodoTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Neue wichtige To-dos',
      one: 'Neues wichtiges To-do',
    );
    return '$_temp0';
  }

  @override
  String notifyDidItForYou(String name) {
    return '$name hat das für dich gemacht. Vielleicht ein Danke?';
  }

  @override
  String get vaultRequestCheck =>
      'Ist das eure Adresse? Sende nur, wenn du weisst, dass es die Person ist.';

  @override
  String get cleaningClearWeekday => 'Wochentag entfernen';

  @override
  String get cleaningClearInterval => 'Intervall entfernen';

  @override
  String get cleaningScheduleAll => 'Wann, für alle';

  @override
  String get cleaningScheduleAllTitle => 'Wann, für alle Aufgaben';

  @override
  String get cleaningScheduleAllHint =>
      'Setzt Wochentag und Intervall aller angekreuzten Aufgaben auf einmal. Einzelne Aufgaben kannst du danach noch ändern.';

  @override
  String get cleaningDoneByWho => 'Erledigt von';

  @override
  String get awayLeaves => 'Geht';

  @override
  String get awayToday => 'Heute';

  @override
  String get awayBackOn => 'Zurück am';

  @override
  String get awayPickDay => 'Tag wählen';

  @override
  String get settingsBackup => 'Sicherung';

  @override
  String get backupExportAction => 'Sicherung exportieren';

  @override
  String get backupExportHint =>
      'Die ganze WG als Datei: To-dos, Putzplan, Geld und WG-Infos. Nicht verschlüsselt.';

  @override
  String get backupExportTitle => 'Sicherung exportieren?';

  @override
  String get backupExportBody =>
      'Die Datei enthält To-dos, Putzpläne, Strichlisten, Geld und WG-Infos dieser WG. Sie ist nicht verschlüsselt: Wer sie hat, kann die Passwörter in den WG-Infos lesen.';

  @override
  String get backupExport => 'Exportieren';

  @override
  String get backupImportAction => 'Sicherung wiederherstellen';

  @override
  String get backupImportHint =>
      'Ersetzt To-dos, Putzplan und Geld hier. Auch für den Umzug der WG auf einen anderen Server.';

  @override
  String get backupImportTitle => 'Diese Sicherung wiederherstellen?';

  @override
  String backupImportBody(String date) {
    return 'Sie ersetzt To-dos, Putzpläne, Strichlisten und Geld hier durch die Sicherung vom $date. Mitbewohner werden über den Namen zugeordnet, niemand wird entfernt. Die WG-Infos werden mit den Notizen hier zusammengeführt.';
  }

  @override
  String get backupImport => 'Wiederherstellen';

  @override
  String get backupImportInvalid => 'Das ist keine Sicherung von Flatzhare.';

  @override
  String get backupInfoTitle => 'WG-Infos importieren?';

  @override
  String backupRestored(
    int todos,
    int plans,
    int tallies,
    int expenses,
    int fixedCosts,
  ) {
    return 'Sicherung wiederhergestellt.\n\nTo-dos: $todos\nPutzpläne: $plans\nStrichlisten: $tallies\nAusgaben: $expenses\nFixkosten: $fixedCosts';
  }

  @override
  String backupMembersAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mitbewohner wurden über den Namen hinzugefügt.',
      one: '1 Mitbewohner wurde über den Namen hinzugefügt.',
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
      'Flatzhare läuft auch auf einem eigenen Server. Gib die Adresse seiner API ein. Alle in einer WG nutzen denselben Server; Einladungslinks führen die Mitbewohner dorthin.';

  @override
  String get serverFieldLabel => 'API-Adresse';

  @override
  String get serverFieldHelper => 'Leer lassen für den Standardserver.';

  @override
  String get serverUse => 'Verwenden';

  @override
  String get serverInvalid => 'Gib eine https://-Adresse ein.';

  @override
  String get serverUnreachable =>
      'Unter dieser Adresse antwortet kein Flatzhare-Server. Ein eigener Server muss zudem die Webadresse dieser App erlauben (CORS).';

  @override
  String inviteServerNote(String host) {
    return 'Diese WG liegt auf dem Server $host. Einladungslinks führen dorthin; wer den Code eintippt, wählt zuerst unter „Server“ diesen Server.';
  }

  @override
  String vaultOfferTitle(String name) {
    return '$name hat dir die WG-Infos geschickt';
  }

  @override
  String vaultOfferEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String vaultOfferCheck(String name) {
    return 'Wohnt $name wirklich mit dir zusammen? Nimm sie nur an, wenn du sicher bist: Dein Gerät vertraut ab jetzt den Änderungen von dieser Person.';
  }

  @override
  String get vaultOfferTake => 'Annehmen';

  @override
  String get vaultOfferRefuse => 'Nicht aus meiner WG';

  @override
  String vaultOfferDevice(String fingerprint) {
    return 'Gerätecode: $fingerprint. Er sollte zum Code im Tab WG-Infos auf dem anderen Gerät passen.';
  }

  @override
  String infoSyncedWith(String names) {
    return 'Synchronisiert mit $names';
  }

  @override
  String get infoNotSynced => 'Nicht synchronisiert';

  @override
  String infoDeviceCode(String code) {
    return 'Nur auf Geräten. Dein Gerätecode: $code';
  }

  @override
  String get infoAboutTooltip => 'Über die WG-Infos';

  @override
  String get infoAboutTitle => 'So bleiben die WG-Infos privat';

  @override
  String get infoAboutDevices =>
      'Die WG-Infos sind verschlüsselt und liegen nur auf euren Geräten. Der Server sieht sie nie.';

  @override
  String get infoAboutSync =>
      'Änderungen gehen von selbst an alle synchronisierten Geräte. Der Server reicht nur versiegelte Kopien weiter und löscht sie spätestens nach einem Tag.';

  @override
  String get infoAboutJoin =>
      'Neue Mitbewohnende fragen mit der Adresse der WG. Jemand mit synchronisiertem Gerät prüft sie und schickt die Infos von Hand.';

  @override
  String get infoAboutCode =>
      'Jedes Gerät hat einen Code. Vergleicht ihn auf beiden Bildschirmen, bevor ihr die WG-Infos schickt oder annehmt.';

  @override
  String get tallyShortWeek => 'Diese Woche';

  @override
  String get tallyShortMonth => 'Dieser Monat';

  @override
  String get tallyShortRollingWeek => 'Letzte 7 Tage';

  @override
  String get tallyShortRollingMonth => 'Letzte 4 Wochen';

  @override
  String tallyShortSinceReset(String start) {
    return 'Seit $start';
  }

  @override
  String get tallyHint =>
      'Tippe auf ein Feld für einen Strich, halte es gedrückt, um einen zurückzunehmen.';

  @override
  String get tallyShares => 'Wer wie viel gemacht hat';

  @override
  String get tallySharesFair => 'Fair heißt: gleich viel für alle in der WG.';

  @override
  String tallyMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Striche',
      one: '1 Strich',
    );
    return '$_temp0';
  }
}
