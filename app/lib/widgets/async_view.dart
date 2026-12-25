import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'messages.dart';
import 'skeleton.dart';

/// Shows [value]'s data, placeholder cards (or a spinner, inline) while it loads, or what went wrong with a retry button.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.onRetry, required this.builder});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncValue(:final value?, hasValue: true) => builder(value),
    AsyncError(:final error) => ErrorView(
      message: failureMessage(AppLocalizations.of(context), error),
      onRetry: onRetry,
    ),
    // Inside a scrolling form there's no height to fill, so a small spinner instead.
    _ => LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedHeight
          ? const Skeleton()
          : const Center(child: CircularProgressIndicator()),
    ),
  };
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).retry)),
        ],
      ),
    ),
  );
}

/// Keeps content at a readable width on large screens.
class Readable extends StatelessWidget {
  const Readable({super.key, required this.child, this.maxWidth = 760});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// A short label that stays on one line, a little smaller where it doesn't fit, instead of breaking
/// inside a word.
class OneLine extends StatelessWidget {
  const OneLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, softWrap: false));
}

/// Asks before something is deleted. True means go ahead.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String name,
}) async {
  final t = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(t.deleteConfirm(name)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Shows [message] at the bottom, replacing any message still showing.
void showMessage(BuildContext context, String message) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));
