import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/theme.dart';
import 'package:siteline/widgets/avatar.dart';
import 'package:siteline/widgets/status_pill.dart';

/// The WCAG contrast ratio of two colours.
double contrast(Color a, Color b) {
  final (light, dark) = a.computeLuminance() > b.computeLuminance()
      ? (a.computeLuminance(), b.computeLuminance())
      : (b.computeLuminance(), a.computeLuminance());
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  test('every status is readable on its pill, in light and dark', () {
    for (final brightness in Brightness.values) {
      final colors = sitelineTheme(brightness).extension<StatusColors>()!;
      for (final tone in StatusTone.values) {
        expect(
          contrast(colors.foreground(tone), colors.background(tone)),
          greaterThanOrEqualTo(4.5),
          reason: '$tone in $brightness',
        );
      }
    }
  });

  testWidgets('page transitions stay still when the device asks for less motion', (tester) async {
    final route = MaterialPageRoute<void>(builder: (_) => const SizedBox());
    const page = SizedBox(key: Key('page'));
    for (final reduce in [false, true]) {
      late Widget built;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Builder(
            builder: (context) {
              built = const CalmTransitions(FadeForwardsPageTransitionsBuilder()).buildTransitions(
                route,
                context,
                kAlwaysDismissedAnimation,
                kAlwaysDismissedAnimation,
                page,
              );
              return const SizedBox();
            },
          ),
        ),
      );
      expect(identical(built, page), reduce);
    }
    for (final platform in TargetPlatform.values) {
      expect(
        sitelineTheme(Brightness.light).pageTransitionsTheme.builders[platform],
        isA<CalmTransitions>(),
      );
    }
  });

  test('avatars show up to two initials, readable on their colour', () {
    expect(Avatar.initials('Hoffmann Bakery'), 'HB');
    expect(Avatar.initials('Leo'), 'L');
    expect(Avatar.initials('  greta   maria wolf '), 'GM');
    for (final brightness in Brightness.values) {
      for (final name in ['Hoffmann Bakery', 'Greta Wolf', 'Leo Brandt', 'Mara', 'Jonas', 'Kaya']) {
        final (background, foreground) = Avatar.colorsFor(name, brightness);
        expect(contrast(foreground, background), greaterThanOrEqualTo(4.5), reason: name);
      }
      expect(
        Avatar.colorsFor('Greta Wolf', brightness),
        Avatar.colorsFor('Greta Wolf', brightness),
      );
    }
  });

  test('the high-contrast theme raises the contrast of secondary text', () {
    for (final brightness in Brightness.values) {
      ColorScheme scheme(bool highContrast) =>
          sitelineTheme(brightness, highContrast: highContrast).colorScheme;
      expect(
        contrast(scheme(true).onSurfaceVariant, scheme(true).surface),
        greaterThan(contrast(scheme(false).onSurfaceVariant, scheme(false).surface)),
        reason: '$brightness',
      );
    }
  });

  test('text is set in Inter', () {
    expect(sitelineTheme(Brightness.light).textTheme.bodyLarge?.fontFamily, 'Inter');
  });

  testWidgets('the app bar title and navigation labels have their own sizes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: sitelineTheme(Brightness.light),
        home: Scaffold(
          appBar: AppBar(title: const Text('Jobs')),
          bottomNavigationBar: NavigationBar(
            destinations: const [
              NavigationDestination(icon: Icon(Icons.work), label: 'Work'),
              NavigationDestination(icon: Icon(Icons.people), label: 'People'),
            ],
          ),
        ),
      ),
    );

    TextStyle style(String text) => tester
        .widget<RichText>(find.descendant(of: find.text(text), matching: find.byType(RichText)))
        .text
        .style!;
    expect(style('Jobs').fontSize, 22);
    expect(style('Work').fontSize, 12);
  });

  testWidgets('a status pill shows its label in its tone\'s colours', (tester) async {
    final theme = sitelineTheme(Brightness.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: StatusPill(label: 'Overdue', tone: StatusTone.danger),
        ),
      ),
    );

    final colors = theme.extension<StatusColors>()!;
    expect(
      tester.widget<Text>(find.text('Overdue')).style?.color,
      colors.foreground(StatusTone.danger),
    );
    final pill = tester.widget<DecoratedBox>(
      find.ancestor(of: find.text('Overdue'), matching: find.byType(DecoratedBox)).last,
    );
    expect((pill.decoration as BoxDecoration).color, colors.background(StatusTone.danger));
  });

  testWidgets('field actions are at least 56 px tall, other buttons at least 48 px', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: sitelineTheme(Brightness.light),
        home: Scaffold(
          body: Column(
            children: [
              FilledButton(onPressed: () {}, child: const Text('Start job')),
              OutlinedButton(onPressed: () {}, child: const Text('Edit')),
              TextButton(onPressed: () {}, child: const Text('Cancel')),
            ],
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(FilledButton)).height, greaterThanOrEqualTo(56));
    expect(tester.getSize(find.byType(OutlinedButton)).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(find.byType(TextButton)).height, greaterThanOrEqualTo(48));
  });
}
