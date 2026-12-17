import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'auth/auth_controller.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

void main() => runApp(const ProviderScope(child: SitelineApp()));

class SitelineApp extends ConsumerWidget {
  const SitelineApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restoring = ref.watch(authProvider.select((auth) => auth.isLoading && !auth.hasValue));

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: sitelineTheme(Brightness.light),
      darkTheme: sitelineTheme(Brightness.dark),
      highContrastTheme: sitelineTheme(Brightness.light, highContrast: true),
      highContrastDarkTheme: sitelineTheme(Brightness.dark, highContrast: true),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          restoring ? const Scaffold(body: Center(child: CircularProgressIndicator())) : child!,
    );
  }
}
