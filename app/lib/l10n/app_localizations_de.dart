// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Siteline';

  @override
  String get tagline => 'Aufträge planen, vor Ort arbeiten, Rechnung senden.';

  @override
  String get signInTitle => 'Anmelden';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signOut => 'Abmelden';

  @override
  String get emailRequired => 'Gib deine E-Mail-Adresse ein.';

  @override
  String get emailInvalid => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get passwordRequired => 'Gib dein Passwort ein.';

  @override
  String get invalidCredentials => 'E-Mail und Passwort passen zu keinem Konto.';

  @override
  String get tooManyAttempts => 'Zu viele Versuche. Warte eine Minute und versuche es dann erneut.';

  @override
  String get offline =>
      'Der Server ist nicht erreichbar. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get serverError =>
      'Auf dem Server ist etwas schiefgelaufen. Versuche es gleich noch einmal.';

  @override
  String signedInAs(String email) {
    return 'Angemeldet als $email';
  }

  @override
  String get jobs => 'Aufträge';

  @override
  String get myJobs => 'Meine Aufträge';

  @override
  String get customers => 'Kunden';

  @override
  String get team => 'Team';

  @override
  String get account => 'Konto';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get loadMore => 'Mehr laden';

  @override
  String get required => 'Pflichtfeld.';

  @override
  String get notFound => 'Das gibt es nicht mehr, oder Sie haben keinen Zugriff darauf.';

  @override
  String get forbidden => 'Sie haben keinen Zugriff darauf.';

  @override
  String get checkFields => 'Einige Felder müssen noch korrigiert werden.';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get call => 'Anrufen';

  @override
  String get sendEmail => 'E-Mail schreiben';

  @override
  String get cantOpenLink => 'Keine App auf diesem Gerät kann das öffnen.';

  @override
  String get today => 'Heute';

  @override
  String jobCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufträge',
      one: '1 Auftrag',
    );
    return '$_temp0';
  }

  @override
  String get previousWeek => 'Vorherige Woche';

  @override
  String get nextWeek => 'Nächste Woche';

  @override
  String get noJobsThisWeek => 'Keine Aufträge in dieser Woche.';

  @override
  String get notScheduledYet => 'Noch ohne Termin';

  @override
  String get newJob => 'Neuer Auftrag';

  @override
  String get editJob => 'Auftrag bearbeiten';

  @override
  String get deleteJob => 'Auftrag löschen';

  @override
  String get title => 'Titel';

  @override
  String get description => 'Beschreibung';

  @override
  String get status => 'Status';

  @override
  String get customer => 'Kunde';

  @override
  String get site => 'Einsatzort';

  @override
  String get starts => 'Beginn';

  @override
  String get ends => 'Ende';

  @override
  String get assignees => 'Zugewiesen an';

  @override
  String get nobodyAssigned => 'Noch niemand zugewiesen';

  @override
  String get chooseCustomer => 'Kunden auswählen';

  @override
  String get noSitesForCustomer =>
      'Dieser Kunde hat noch keine Einsatzorte. Legen Sie zuerst einen auf der Kundenseite an.';

  @override
  String get titleRequired => 'Geben Sie einen Titel ein.';

  @override
  String get customerRequired => 'Wählen Sie einen Kunden.';

  @override
  String get siteRequired => 'Wählen Sie einen Einsatzort.';

  @override
  String get endsBeforeStart => 'Das Ende kann nicht vor dem Beginn liegen.';

  @override
  String get notScheduled => 'Nicht geplant';

  @override
  String get statusPlanned => 'Geplant';

  @override
  String get statusInProgress => 'In Arbeit';

  @override
  String get statusDone => 'Erledigt';

  @override
  String get statusCancelled => 'Abgesagt';

  @override
  String get roleOwner => 'Inhaber';

  @override
  String get roleOffice => 'Büro';

  @override
  String get roleWorker => 'Monteur';

  @override
  String get newCustomer => 'Neuer Kunde';

  @override
  String get editCustomer => 'Kunde bearbeiten';

  @override
  String get deleteCustomer => 'Kunde löschen';

  @override
  String get searchCustomers => 'Nach Name, E-Mail oder Telefon suchen';

  @override
  String get noCustomers => 'Noch keine Kunden.';

  @override
  String get noCustomersFound => 'Keine passenden Kunden.';

  @override
  String get customerHasJobs => 'Dieser Kunde hat Aufträge und kann daher nicht gelöscht werden.';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Telefon';

  @override
  String get notes => 'Notizen';

  @override
  String get nameRequired => 'Geben Sie einen Namen ein.';

  @override
  String get sites => 'Einsatzorte';

  @override
  String get noSites => 'Noch keine Einsatzorte.';

  @override
  String get addSite => 'Einsatzort hinzufügen';

  @override
  String get editSite => 'Einsatzort bearbeiten';

  @override
  String get deleteSite => 'Einsatzort löschen';

  @override
  String get siteHasJobs => 'Dieser Einsatzort hat Aufträge und kann daher nicht gelöscht werden.';

  @override
  String get siteName => 'Name (optional), z. B. „Laden“';

  @override
  String get street => 'Straße';

  @override
  String get postalCode => 'Postleitzahl';

  @override
  String get city => 'Ort';

  @override
  String get country => 'Ländercode';

  @override
  String get countryInvalid => 'Verwenden Sie einen Code aus zwei Buchstaben, z. B. DE.';

  @override
  String sitesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einsatzorte',
      one: '1 Einsatzort',
      zero: 'Keine Einsatzorte',
    );
    return '$_temp0';
  }

  @override
  String deleteConfirm(String name) {
    return '„$name“ löschen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String weekOf(String start, String end) {
    return '$start – $end';
  }

  @override
  String get offlineBanner =>
      'Sie sind offline. Das sind die auf diesem Gerät gespeicherten Aufträge; Ihre Änderungen werden gesendet, sobald Sie wieder online sind.';

  @override
  String get syncFailed => 'Abgleich mit dem Server fehlgeschlagen. Neuer Versuch in Kürze.';

  @override
  String get changeRejected =>
      'Eine Änderung konnte nicht gespeichert werden, weil der Auftrag entfernt oder neu vergeben wurde.';

  @override
  String get startJob => 'Auftrag beginnen';

  @override
  String get finishJob => 'Als erledigt markieren';

  @override
  String get waitingToSend => 'Wird noch gesendet';

  @override
  String get notSentTitle => 'Änderungen noch nicht gesendet';

  @override
  String get signOutAnyway => 'Trotzdem abmelden';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen werden noch gesendet',
      one: '1 Änderung wird noch gesendet',
    );
    return '$_temp0';
  }

  @override
  String notSentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Änderungen haben den Server noch nicht erreicht. Wenn Sie sich jetzt abmelden, gehen sie verloren.',
      one: '1 Änderung hat den Server noch nicht erreicht. Wenn Sie sich jetzt abmelden, geht sie verloren.',
    );
    return '$_temp0';
  }

  @override
  String get checklist => 'Checkliste';

  @override
  String checklistProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get checklistItem => 'Punkt';

  @override
  String get addChecklistItem => 'Punkt hinzufügen';

  @override
  String get removeChecklistItem => 'Punkt entfernen';

  @override
  String get timeWorked => 'Arbeitszeit';

  @override
  String get noTimeYet => 'Noch keine Zeit erfasst.';

  @override
  String get startTimer => 'Zeit starten';

  @override
  String get stopTimer => 'Zeit stoppen';

  @override
  String get timerRunning => 'läuft';

  @override
  String hoursMinutes(int hours, String minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get deleteTimeEntry => 'Zeiteintrag löschen';

  @override
  String get photos => 'Fotos';

  @override
  String get noPhotosYet => 'Noch keine Fotos.';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get choosePhoto => 'Foto auswählen';

  @override
  String get deletePhoto => 'Foto löschen';

  @override
  String get notAvailableOffline => 'Offline nicht verfügbar';

  @override
  String get signature => 'Unterschrift des Kunden';

  @override
  String get notSignedYet => 'Noch nicht unterschrieben.';

  @override
  String get getSignature => 'Unterschreiben lassen';

  @override
  String get signAgain => 'Neu unterschreiben';

  @override
  String signedBy(String name, String when) {
    return 'Unterschrieben von $name, $when';
  }

  @override
  String get signerName => 'Name der unterschreibenden Person';

  @override
  String get signHere => 'Hier unterschreiben';

  @override
  String get clearSignature => 'Zurücksetzen';

  @override
  String get signatureRequired => 'Bitte zuerst unterschreiben.';

  @override
  String get map => 'Karte';

  @override
  String get mapOfTheDay => 'Karte des Tages';

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get noJobsThisDay => 'Keine Aufträge an diesem Tag.';

  @override
  String get notOnTheMap => 'Nicht auf der Karte';

  @override
  String get jobReport => 'Arbeitsbericht';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get markAllRead => 'Alle als gelesen markieren';

  @override
  String get noNotifications => 'Nichts Neues.';

  @override
  String noticeAssigned(String job) {
    return 'Dir zugeteilt: $job';
  }

  @override
  String noticeUnassigned(String job) {
    return 'Dir nicht mehr zugeteilt: $job';
  }

  @override
  String noticeCancelled(String job) {
    return 'Abgesagt: $job';
  }

  @override
  String noticeFinished(String job) {
    return 'Erledigt: $job';
  }

  @override
  String noticeStarts(String when) {
    return 'Beginnt $when';
  }

  @override
  String get pushOff =>
      'Erhalte Benachrichtigungen auf diesem Gerät, auch wenn Siteline geschlossen ist.';

  @override
  String get turnOn => 'Einschalten';

  @override
  String get pushBlocked =>
      'Benachrichtigungen sind für Siteline auf diesem Gerät blockiert. Erlaube sie in den Einstellungen des Geräts, um sie auch bei geschlossener App zu erhalten.';

  @override
  String get materials => 'Verwendetes Material';

  @override
  String get noMaterialsYet => 'Noch kein Material erfasst.';

  @override
  String get addMaterial => 'Material hinzufügen';

  @override
  String get editMaterial => 'Material bearbeiten';

  @override
  String get deleteMaterial => 'Material löschen';

  @override
  String get materialDescription => 'Bezeichnung';

  @override
  String get materialDescriptionRequired => 'Geben Sie an, was verwendet wurde.';

  @override
  String get quantity => 'Menge';

  @override
  String get quantityInvalid =>
      'Geben Sie eine Zahl über 0 mit höchstens drei Nachkommastellen ein.';

  @override
  String get unit => 'Einheit';

  @override
  String get unitPiece => 'Stk.';

  @override
  String get unitMetre => 'm';

  @override
  String get unitSquareMetre => 'm²';

  @override
  String get unitCubicMetre => 'm³';

  @override
  String get unitKilogram => 'kg';

  @override
  String get unitLitre => 'l';

  @override
  String get billingAddress => 'Rechnungsadresse';

  @override
  String get billingAddressIncomplete =>
      'Füllen Sie die ganze Adresse aus oder lassen Sie sie leer.';

  @override
  String get companyDetails => 'Firmendaten';

  @override
  String get companyDetailsHint => 'Erscheinen auf Angeboten und Rechnungen.';

  @override
  String get address => 'Anschrift';

  @override
  String get taxAndBank => 'Steuer und Bank';

  @override
  String get invoiceDefaults => 'Rechnungen';

  @override
  String get currency => 'Währungscode';

  @override
  String get currencyInvalid => 'Verwenden Sie einen Code aus drei Buchstaben, z. B. EUR.';

  @override
  String get vatId => 'USt-IdNr.';

  @override
  String get taxNumber => 'Steuernummer';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get hourlyRate => 'Stundensatz, netto';

  @override
  String get vatRate => 'Umsatzsteuersatz in %';

  @override
  String get paymentDays => 'Zahlungsziel in Tagen';

  @override
  String get numberInvalid => 'Geben Sie eine Zahl ein.';

  @override
  String get saved => 'Gespeichert.';

  @override
  String get invoices => 'Rechnungen';

  @override
  String get invoice => 'Rechnung';

  @override
  String get noInvoices => 'Hier gibt es keine Rechnungen. Erstellen Sie eine aus einem Auftrag.';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterDrafts => 'Entwürfe';

  @override
  String get filterUnpaid => 'Offen';

  @override
  String get filterPaid => 'Bezahlt';

  @override
  String get invoiceDraft => 'Entwurf';

  @override
  String get invoiceUnpaid => 'Offen';

  @override
  String get invoicePaid => 'Bezahlt';

  @override
  String get invoiceOverdue => 'Überfällig';

  @override
  String issuedOn(String date) {
    return 'Ausgestellt am $date';
  }

  @override
  String dueOn(String date) {
    return 'Fällig am $date';
  }

  @override
  String paidOn(String date) {
    return 'Bezahlt am $date';
  }

  @override
  String get billTo => 'Rechnung an';

  @override
  String get editInvoice => 'Rechnung bearbeiten';

  @override
  String get deleteInvoice => 'Entwurf löschen';

  @override
  String get issueInvoice => 'Rechnung ausstellen';

  @override
  String get issueConfirmTitle => 'Diese Rechnung ausstellen?';

  @override
  String get issueConfirmBody =>
      'Sie erhält die nächste Nummer und das heutige Datum. Danach lässt sie sich nicht mehr ändern oder löschen.';

  @override
  String get cancelInvoice => 'Rechnung stornieren';

  @override
  String cancelInvoiceTitle(String number) {
    return 'Rechnung $number stornieren?';
  }

  @override
  String get cancelInvoiceBody =>
      'Dabei entsteht eine Stornorechnung mit der nächsten Nummer, die die ganze Rechnung aufhebt. Das lässt sich nicht rückgängig machen. Der Auftrag kann danach eine neue Rechnung bekommen.';

  @override
  String get keepInvoice => 'Behalten';

  @override
  String get creditNote => 'Stornorechnung';

  @override
  String get invoiceCancelled => 'Storniert';

  @override
  String cancelsInvoice(String number) {
    return 'Storniert Rechnung $number';
  }

  @override
  String cancelledBy(String number) {
    return 'Storniert durch Stornorechnung $number';
  }

  @override
  String get finalInvoice => 'Schlussrechnung';

  @override
  String get downPaymentInvoice => 'Abschlagsrechnung';

  @override
  String lessDownPayment(String number) {
    return 'Abzüglich Abschlag $number';
  }

  @override
  String get stillToPay => 'Noch zu zahlen';

  @override
  String get issue => 'Ausstellen';

  @override
  String get issueNeedsCompany =>
      'Tragen Sie zuerst Adresse, USt-IdNr. oder Steuernummer, E-Mail, Telefon und IBAN in den Firmendaten ein.';

  @override
  String get issueNeedsCustomer => 'Ergänzen Sie zuerst die Rechnungsadresse des Kunden.';

  @override
  String get issueNeedsLines => 'Fügen Sie zuerst mindestens eine Position hinzu.';

  @override
  String get markPaid => 'Als bezahlt markieren';

  @override
  String get markUnpaid => 'Als offen markieren';

  @override
  String get invoiceLines => 'Positionen';

  @override
  String get addLine => 'Position hinzufügen';

  @override
  String get removeLine => 'Position entfernen';

  @override
  String get unitPrice => 'Einzelpreis, netto';

  @override
  String get vatPercent => 'USt. %';

  @override
  String get vatTreatment => 'Umsatzsteuer';

  @override
  String get vatStandard => 'Normale Steuersätze';

  @override
  String get vatReverseCharge => 'Reverse-Charge (§ 13b UStG)';

  @override
  String get vatSmallBusiness => 'Kleinunternehmer (§ 19 UStG)';

  @override
  String get reverseChargeNote => 'Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG).';

  @override
  String get smallBusinessNote => 'Gemäß § 19 UStG wird keine Umsatzsteuer berechnet.';

  @override
  String get issueNeedsVatIds =>
      'Für Reverse-Charge braucht es die USt-IdNr. des Unternehmens und des Kunden.';

  @override
  String get smallBusinessHint => 'Neue Rechnungen ohne Umsatzsteuer.';

  @override
  String get vat => 'USt.';

  @override
  String get unitHour => 'Std.';

  @override
  String get netTotal => 'Summe netto';

  @override
  String vatAt(String rate) {
    return 'USt. $rate %';
  }

  @override
  String get grossTotal => 'Rechnungsbetrag';

  @override
  String get priceInvalid => 'Geben Sie einen Betrag mit höchstens zwei Nachkommastellen ein.';

  @override
  String get vatInvalid => 'Geben Sie einen Satz von 0 bis 100 ein.';

  @override
  String get quotes => 'Angebote';

  @override
  String get quote => 'Angebot';

  @override
  String get noQuotes => 'Hier gibt es keine Angebote. Legen Sie eines mit „Neues Angebot“ an.';

  @override
  String get newQuote => 'Neues Angebot';

  @override
  String get editQuote => 'Angebot bearbeiten';

  @override
  String get deleteQuote => 'Entwurf löschen';

  @override
  String get filterOpen => 'Versendet';

  @override
  String get filterAccepted => 'Angenommen';

  @override
  String get quoteDraft => 'Entwurf';

  @override
  String get quoteSent => 'Versendet';

  @override
  String get quoteAccepted => 'Angenommen';

  @override
  String get quoteDeclined => 'Abgelehnt';

  @override
  String validUntil(String date) {
    return 'Gültig bis $date';
  }

  @override
  String get quoteExpired => 'Abgelaufen';

  @override
  String expiredOn(String date) {
    return 'Abgelaufen am $date';
  }

  @override
  String acceptExpiredQuote(String date) {
    return 'Dieses Angebot ist am $date abgelaufen. Trotzdem annehmen?';
  }

  @override
  String get acceptAnyway => 'Trotzdem annehmen';

  @override
  String get declineQuoteConfirmTitle => 'Dieses Angebot als abgelehnt markieren?';

  @override
  String get declineQuoteConfirmBody =>
      'Wenn der Kunde es sich anders überlegt, können Sie es wieder öffnen.';

  @override
  String get markDeclined => 'Als abgelehnt markieren';

  @override
  String get reopenQuote => 'Wieder öffnen';

  @override
  String sentOn(String date) {
    return 'Versendet am $date';
  }

  @override
  String get validUntilLabel => 'Gültig bis';

  @override
  String get noValidUntil => 'Ohne Enddatum';

  @override
  String get sendQuote => 'Als versendet markieren';

  @override
  String get sendQuoteConfirmTitle => 'Dieses Angebot als versendet markieren?';

  @override
  String get sendQuoteConfirmBody =>
      'Es erhält die nächste Nummer und das heutige Datum. Danach lässt es sich nicht mehr ändern oder löschen.';

  @override
  String get acceptQuote => 'Angenommen';

  @override
  String get declineQuote => 'Abgelehnt';

  @override
  String get quoteGrossTotal => 'Gesamtbetrag';

  @override
  String get eInvoices => 'E-Rechnungen';

  @override
  String get eInvoicesHint =>
      'Nur nötig für Kunden, die E-Rechnungen erhalten: Unternehmen und Behörden.';

  @override
  String get buyerReference => 'Käuferreferenz oder Leitweg-ID';

  @override
  String get peppolId => 'Peppol-ID';

  @override
  String get peppolIdInvalid =>
      'Vierstelliges Schema, Doppelpunkt und die ID, etwa 9930:DE123456789.';

  @override
  String get eInvoice => 'E-Rechnung';

  @override
  String get xrechnung => 'XRechnung (Deutschland)';

  @override
  String get peppol => 'Peppol BIS Billing';

  @override
  String get peppolIdHint => 'Etwa 9930:DE123456789 für eine deutsche USt-IdNr.';

  @override
  String get eInvoiceNeedsCompany =>
      'Bei Ausstellung dieser Rechnung fehlten in den Firmendaten E-Mail, Telefon oder IBAN, daher gibt es keine E-Rechnung dazu.';

  @override
  String get eInvoiceNeedsCustomer =>
      'Bei Ausstellung dieser Rechnung hatte der Kunde keine E-Mail-Adresse, daher gibt es keine E-Rechnung dazu.';

  @override
  String get eInvoiceNeedsPeppolIds =>
      'Peppol braucht die Peppol-ID der Firma und des Kunden. Rechnungen, die danach ausgestellt werden, können per Peppol gehen.';

  @override
  String get serviceDate => 'Leistungsdatum';

  @override
  String get serviceUntil => 'Bis, bei Arbeit über mehrere Tage';

  @override
  String get sameDay => 'An einem Tag';

  @override
  String get noServiceDate => 'Tag der Arbeit wählen';

  @override
  String get servicePeriodInvalid => 'Wählen Sie einen Tag nach dem Leistungsdatum.';

  @override
  String get issueNeedsServiceDate => 'Tragen Sie zuerst das Datum der Arbeit ein.';

  @override
  String serviceOn(String date) {
    return 'Leistungsdatum $date';
  }

  @override
  String servicePeriod(String from, String until) {
    return 'Leistungszeitraum $from – $until';
  }

  @override
  String get nothingOpen => 'Wählen Sie links einen Eintrag, um ihn hier zu sehen.';

  @override
  String get workDone => 'Ausgeführte Arbeiten';

  @override
  String get noWorkNotes => 'Noch nichts eingetragen.';

  @override
  String get writeWorkNotes => 'Arbeiten eintragen';

  @override
  String get workNotesHint =>
      'Was erledigt wurde, was noch offen ist und was der Kunde wissen sollte.';

  @override
  String get dictate => 'Diktieren';

  @override
  String get listening => 'Ich höre zu …';

  @override
  String get dictationHint =>
      'Sagen Sie, was Sie gemacht und verbraucht haben und was noch offen ist.';

  @override
  String get stopDictating => 'Fertig';

  @override
  String get writingUp => 'Wird aufgeschrieben …';

  @override
  String get nothingHeard =>
      'Es war nichts zu hören. Versuchen Sie es näher am Mikrofon noch einmal.';

  @override
  String get dictationUnavailable =>
      'Diktieren geht gerade nicht. Versuchen Sie es später oder tippen Sie die Notizen.';

  @override
  String get microphoneNeeded =>
      'Siteline braucht zum Diktieren das Mikrofon. Erlauben Sie es in den Einstellungen.';

  @override
  String get addToJob => 'Zum Auftrag hinzufügen';

  @override
  String get syncTitle => 'Synchronisierung';

  @override
  String get syncStateSynced => 'Synchronisiert';

  @override
  String get syncStateSyncing => 'Synchronisiert gerade';

  @override
  String get syncStateOffline => 'Offline';

  @override
  String get syncStateFailed => 'Fehlgeschlagen';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get neverSynced => 'Noch nicht mit dem Server synchronisiert.';

  @override
  String lastSynced(String time) {
    return 'Zuletzt synchronisiert $time';
  }

  @override
  String get nothingToSend => 'Alles gesendet. Auf diesem Gerät wartet nichts.';

  @override
  String changeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'status': 'Status',
      'check': 'Checkliste',
      'timeEntry': 'Zeit',
      'deleteTime': 'Zeit gelöscht',
      'photo': 'Foto',
      'deletePhoto': 'Foto gelöscht',
      'signature': 'Unterschrift',
      'material': 'Material',
      'deleteMaterial': 'Material gelöscht',
      'workNotes': 'Arbeitsbericht',
      'other': 'Änderung',
    });
    return '$_temp0';
  }

  @override
  String get loading => 'Wird geladen';
}
