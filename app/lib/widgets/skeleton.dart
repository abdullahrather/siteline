import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Placeholder cards in the shape of the content on its way, instead of a spinner. They fade
/// in, so a quick load doesn't flash them, unless the device asks for less motion.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.rows = 5});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );

    final cards = Semantics(
      label: AppLocalizations.of(context).loading,
      child: ExcludeSemantics(
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var row = 0; row < rows; row++)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(row.isEven ? 0.55 : 0.4, 14),
                    const SizedBox(height: 10),
                    bar(0.8, 10),
                    const SizedBox(height: 6),
                    bar(0.3, 10),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return cards;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: const Interval(0.4, 1, curve: Curves.easeOut),
      builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
      child: cards,
    );
  }
}
