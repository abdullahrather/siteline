import 'package:material_ui/material_ui.dart';

/// A person or company as their initials on a colour of their own, the same each time.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  /// Backgrounds and text colours that read well together, in light and in dark.
  static const _light = [
    (Color(0xFFDCE8FB), Color(0xFF1B4B98)),
    (Color(0xFFD7F1DF), Color(0xFF15613A)),
    (Color(0xFFFFE4CF), Color(0xFF953604)),
    (Color(0xFFEDE1FA), Color(0xFF5B2A99)),
    (Color(0xFFD5F0F2), Color(0xFF125B63)),
    (Color(0xFFFBE0EC), Color(0xFF9A1F56)),
  ];
  static const _dark = [
    (Color(0xFF1A2E4D), Color(0xFFAECBFA)),
    (Color(0xFF16392A), Color(0xFF97DFB3)),
    (Color(0xFF4A2610), Color(0xFFFFC39E)),
    (Color(0xFF33204D), Color(0xFFD8BDF8)),
    (Color(0xFF113538), Color(0xFF9BDDE3)),
    (Color(0xFF4A1830), Color(0xFFF7B0CF)),
  ];

  /// The colours for [name] in [brightness].
  static (Color, Color) colorsFor(String name, Brightness brightness) {
    final palette = brightness == Brightness.light ? _light : _dark;
    final seed = name.codeUnits.fold(0, (sum, unit) => (sum * 31 + unit) & 0x7fffffff);
    return palette[seed % palette.length];
  }

  /// "Hoffmann Bakery" to "HB", "Leo" to "L".
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    return words.take(2).map((word) => word.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (background, foreground) = colorsFor(name, theme.brightness);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Text(
          initials(name),
          style: theme.textTheme.labelLarge?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.38,
          ),
          textScaler: TextScaler.noScaling, // The circle doesn't grow with the text.
        ),
      ),
    );
  }
}
