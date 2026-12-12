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
  String welcome(String name) {
    return 'Hallo, $name';
  }

  @override
  String signedInAs(String email) {
    return 'Angemeldet als $email';
  }

  @override
  String get comingSoon => 'Aufträge, Kunden und Rechnungen kommen in den nächsten Phasen.';
}
