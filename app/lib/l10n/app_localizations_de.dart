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
  String get tabComingSoon => 'Kommt bald';

  @override
  String get tabComingSoonBody =>
      'Dieser Tab kommt in einer späteren Version. Zum Aktualisieren nach unten ziehen.';

  @override
  String get welcomeTagline =>
      'To-dos, Putzplan, Geld und WG-Infos (WLAN, Codes, Kontakte) für eure WG. Ohne Konto, ohne Aufwand.';

  @override
  String get welcomeCreate => 'WG erstellen';

  @override
  String get welcomeJoin => 'Mit WG-Code beitreten';

  @override
  String get createTitle => 'WG erstellen';

  @override
  String get createBody =>
      'Flatzhare wählt einen Code aus 4 Wörtern für eure WG. Er ist ihr Name, und damit treten deine Mitbewohner bei.';

  @override
  String get yourNameLabel => 'Dein Name';

  @override
  String get yourNameHint => 'So kennen dich deine Mitbewohner';

  @override
  String get createAction => 'WG erstellen';

  @override
  String get createCodeLabel => 'Euer WG-Code';

  @override
  String get createCodeNew => 'Andere Wörter';

  @override
  String get createCodeExpired =>
      'Der Code ist abgelaufen. Hier ist ein neuer, tippe nochmal auf «WG erstellen».';

  @override
  String get joinTitle => 'WG beitreten';

  @override
  String get joinBody =>
      'Frag eine Mitbewohnerin nach dem WG-Code: vier Wörter, z. B. tulip-otter-maple-crane.';

  @override
  String get flatCodeLabel => 'WG-Code';

  @override
  String get flatCodeHint => 'tulip-otter-maple-crane';

  @override
  String get flatCodeInvalid => 'Ein WG-Code besteht aus vier Wörtern.';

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
  String get inviteCopied => 'WG-Code kopiert';

  @override
  String inviteShareText(String code, String link) {
    return 'Tritt unserer WG auf Flatzhare bei, mit dem Code $code: $link';
  }

  @override
  String inviteShareTextNoLink(String code) {
    return 'Tritt unserer WG auf Flatzhare bei, mit dem Code $code';
  }

  @override
  String get done => 'Fertig';

  @override
  String get settingsTitle => 'WG-Einstellungen';

  @override
  String get settingsFlat => 'WG';

  @override
  String get settingsMe => 'Du';

  @override
  String get settingsMembers => 'Mitglieder';

  @override
  String get save => 'Speichern';

  @override
  String get saved => 'Gespeichert';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get inviteAction => 'Mitbewohner einladen';

  @override
  String get rotateAction => 'Neuer WG-Code';

  @override
  String get rotateHint =>
      'Alte Einladungslinks funktionieren dann nicht mehr. Mitglieder bleiben in der WG.';

  @override
  String get rotateConfirmTitle => 'Neuen WG-Code erstellen?';

  @override
  String get rotateConfirmBody =>
      'Der aktuelle Code und alle Einladungslinks funktionieren sofort nicht mehr. Niemand wird aus der WG entfernt.';

  @override
  String get rotateConfirm => 'Neuer Code';

  @override
  String get rotated => 'Neuer WG-Code ist aktiv';

  @override
  String get memberYou => 'du';

  @override
  String get memberAway => 'Abwesend';

  @override
  String memberAwayUntil(String date) {
    return 'Abwesend bis $date';
  }

  @override
  String memberAwayRange(String from, String until) {
    return 'Abwesend $from – $until';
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
      'Das Gerät verliert den Zugang zur WG. Mit dem WG-Code ist ein erneuter Beitritt möglich, erstelle also bei Bedarf einen neuen Code.';

  @override
  String get removeConfirm => 'Entfernen';

  @override
  String get awayPickDates => 'Daten wählen';

  @override
  String get awayNoDates => 'Bis ich zurück bin';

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
      'Dieses Gerät verliert den Zugang. Mit dem WG-Code kannst du wieder beitreten.';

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
  String get todoDeleted => 'To-do gelöscht';

  @override
  String get undo => 'Rückgängig';

  @override
  String todoMetaAddedBy(String name) {
    return 'Von $name';
  }

  @override
  String get todoMetaAddedByMe => 'Von dir';

  @override
  String todoMetaDoneBy(String name) {
    return 'Erledigt von $name';
  }

  @override
  String get todoMetaDoneByMe => 'Von dir erledigt';

  @override
  String todosDoneHint(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Erledigt · weg nach $days Tagen',
      one: 'Erledigt · weg nach 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get retry => 'Nochmal versuchen';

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
  String get errorServer => 'Auf dem Server ist etwas schiefgelaufen.';

  @override
  String get offlineBanner => 'Offline: zeigt den zuletzt gespeicherten Stand.';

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
  String get cleaningWhoIsHomeHint =>
      'Wer weg ist, bekommt keine Putzaufgaben. Alle können das für alle setzen, z. B. wenn jemand es vergessen hat.';

  @override
  String get cleaningPresent => 'In der WG';

  @override
  String get cleaningAwayToggle => 'Weg';

  @override
  String get cleaningPlanSoon =>
      'Der Putzplan selbst kommt in einer späteren Version.';
}
