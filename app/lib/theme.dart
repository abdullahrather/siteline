import 'package:material_ui/material_ui.dart';

/// Safety orange on a calm neutral base, readable outdoors in light and dark.
const _brand = Color(0xFFE8590C);

ThemeData sitelineTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: _brand, brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    ),
  );
}
