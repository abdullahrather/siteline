// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Siteline';

  @override
  String get tagline => 'Plan jobs, work on site, send the invoice.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get invalidCredentials => 'That email and password don\'t match an account.';

  @override
  String get tooManyAttempts => 'Too many attempts. Wait a minute, then try again.';

  @override
  String get offline => 'Can\'t reach the server. Check your connection and try again.';

  @override
  String get serverError => 'Something went wrong on the server. Try again in a moment.';

  @override
  String welcome(String name) {
    return 'Hello, $name';
  }

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get comingSoon => 'Jobs, customers and invoices arrive in the next phases.';
}
