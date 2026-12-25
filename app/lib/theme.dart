import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// Safety orange on a calm neutral base, readable outdoors in light and dark.
const _brand = Color(0xFFE8590C);

/// The theme for [brightness]. [highContrast] raises the contrast of every colour, for bright
/// sunlight and for people who turn it on in their device's accessibility settings.
ThemeData sitelineTheme(Brightness brightness, {bool highContrast = false}) {
  final contrastLevel = highContrast ? 1.0 : 0.0;
  // Containers (selection, avatars) come from the brand colour's softer tones; primary actions
  // get a vivid orange that still holds white text; surfaces and text are warm greys, so
  // statuses and actions stand out instead of everything being tinted.
  final light = brightness == Brightness.light;
  final tonal = ColorScheme.fromSeed(
    seedColor: _brand,
    brightness: brightness,
    contrastLevel: contrastLevel,
  );
  final scheme = tonal.copyWith(
    primary: light ? const Color(0xFFC2410C) : const Color(0xFFFF9A5C),
    onPrimary: light ? Colors.white : const Color(0xFF3A1200),
    surface: light ? const Color(0xFFFAFAF9) : const Color(0xFF121110),
    surfaceDim: light ? const Color(0xFFE4E2DF) : const Color(0xFF121110),
    surfaceBright: light ? const Color(0xFFFAFAF9) : const Color(0xFF34312F),
    surfaceContainerLowest: light ? Colors.white : const Color(0xFF0C0B0A),
    surfaceContainerLow: light ? const Color(0xFFF5F5F4) : const Color(0xFF1A1918),
    surfaceContainer: light ? const Color(0xFFF0EFEE) : const Color(0xFF1F1D1C),
    surfaceContainerHigh: light ? const Color(0xFFEAE8E6) : const Color(0xFF292725),
    surfaceContainerHighest: light ? const Color(0xFFE4E2DF) : const Color(0xFF34312F),
    onSurface: light ? const Color(0xFF1C1917) : const Color(0xFFEDEBE9),
    onSurfaceVariant: switch ((light, highContrast)) {
      (true, false) => const Color(0xFF57534E),
      (true, true) => const Color(0xFF2E2A27),
      (false, false) => const Color(0xFFB8B2AC),
      (false, true) => const Color(0xFFE0DBD6),
    },
    outline: switch ((light, highContrast)) {
      (true, false) => const Color(0xFF8A847E),
      (true, true) => const Color(0xFF4A4540),
      (false, false) => const Color(0xFF857F79),
      (false, true) => const Color(0xFFB8B2AC),
    },
    outlineVariant: light ? const Color(0xFFE2DFDC) : const Color(0xFF3A3734),
    inverseSurface: light ? const Color(0xFF292524) : const Color(0xFFEDEBE9),
    onInverseSurface: light ? const Color(0xFFF5F5F4) : const Color(0xFF1C1917),
  );

  final base = ThemeData(colorScheme: scheme, fontFamily: 'Inter');
  // ThemeData's own text theme has no sizes yet (Theme.of adds them later), so styles built
  // from it here, such as the app bar's title, would fall back to 14 px.
  final text = Typography.material2021().englishLike.merge(base.textTheme);
  final textTheme = text.copyWith(
    headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
    titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.3),
    titleMedium: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
    titleSmall: text.titleSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    bodyLarge: text.bodyLarge?.copyWith(fontSize: 17, height: 1.45, letterSpacing: 0),
    bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, height: 1.45, letterSpacing: 0),
    bodySmall: text.bodySmall?.copyWith(fontSize: 13, height: 1.4, letterSpacing: 0),
    labelLarge: text.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
  );

  final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  return base.copyWith(
    textTheme: textTheme,
    extensions: [StatusColors.of(brightness)],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
    ),
    // Field actions get 56 px, every other button at least 48 px, for gloves and wet fingers.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 56), shape: rounded),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: rounded,
        side: BorderSide(color: scheme.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: rounded),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(48, 48),
        // Room for four filters side by side on a phone.
        padding: const EdgeInsets.symmetric(horizontal: 4),
        textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w500),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: 56,
      // Trailing amounts, durations and quantities: as large as the title (Material's default is
      // its smallest label), in figures that line up.
      leadingAndTrailingTextStyle: textTheme.bodyLarge?.copyWith(
        color: scheme.onSurfaceVariant,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      side: BorderSide(color: scheme.outlineVariant),
      labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(
        textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.primaryContainer,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      showDragHandle: true,
      backgroundColor: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        // Phones keep their own back gestures; desktop and web fade forwards along the axis
        // instead of zooming.
        TargetPlatform.android: CalmTransitions(PredictiveBackPageTransitionsBuilder()),
        TargetPlatform.iOS: CalmTransitions(CupertinoPageTransitionsBuilder()),
        TargetPlatform.macOS: CalmTransitions(CupertinoPageTransitionsBuilder()),
        TargetPlatform.windows: CalmTransitions(FadeForwardsPageTransitionsBuilder()),
        TargetPlatform.linux: CalmTransitions(FadeForwardsPageTransitionsBuilder()),
        TargetPlatform.fuchsia: CalmTransitions(FadeForwardsPageTransitionsBuilder()),
      },
    ),
  );
}

/// What a status means, so jobs, quotes and invoices colour their statuses the same way.
enum StatusTone {
  /// Drafts, cancelled and other inactive states.
  neutral,

  /// Planned, sent or waiting for payment: open, nothing wrong.
  open,

  /// Work going on right now.
  active,

  /// Done, accepted or paid.
  success,

  /// Overdue, expired or declined: needs attention.
  danger,
}

/// The colours of each [StatusTone]: a soft background and a strong foreground for the text.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors(this._colors);

  factory StatusColors.of(Brightness brightness) => brightness == Brightness.light
      ? const StatusColors({
          StatusTone.neutral: (Color(0xFFECEAE7), Color(0xFF47433F)),
          StatusTone.open: (Color(0xFFDCE8FB), Color(0xFF1B4B98)),
          StatusTone.active: (Color(0xFFFFE4CF), Color(0xFF953604)),
          StatusTone.success: (Color(0xFFD7F1DF), Color(0xFF15613A)),
          StatusTone.danger: (Color(0xFFFCDEDB), Color(0xFFA21F18)),
        })
      : const StatusColors({
          StatusTone.neutral: (Color(0xFF34312E), Color(0xFFD9D5D0)),
          StatusTone.open: (Color(0xFF1A2E4D), Color(0xFFAECBFA)),
          StatusTone.active: (Color(0xFF4A2610), Color(0xFFFFC39E)),
          StatusTone.success: (Color(0xFF16392A), Color(0xFF97DFB3)),
          StatusTone.danger: (Color(0xFF4A1C1A), Color(0xFFFFB5AF)),
        });

  final Map<StatusTone, (Color, Color)> _colors;

  Color background(StatusTone tone) => _colors[tone]!.$1;
  Color foreground(StatusTone tone) => _colors[tone]!.$2;

  @override
  StatusColors copyWith() => this;

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors({
      for (final tone in StatusTone.values)
        tone: (
          Color.lerp(background(tone), other.background(tone), t)!,
          Color.lerp(foreground(tone), other.foreground(tone), t)!,
        ),
    });
  }
}

/// [builder]'s page transition, or none when the device asks for less motion.
class CalmTransitions extends PageTransitionsBuilder {
  const CalmTransitions(this.builder);

  final PageTransitionsBuilder builder;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => MediaQuery.disableAnimationsOf(context)
      ? child
      : builder.buildTransitions(route, context, animation, secondaryAnimation, child);
}
