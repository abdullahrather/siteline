import 'package:material_ui/material_ui.dart';

/// A quote or invoice in a list: number and customer, the amount, its title, and its status.
class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.heading,
    required this.amount,
    required this.title,
    required this.status,
    required this.state,
    required this.selected,
    required this.onTap,
  });

  /// "2026-0001 · Hoffmann Bakery".
  final String heading;
  final String amount;
  final String title;

  /// The status pill.
  final Widget status;

  /// What the status means for this document: when it was sent, when it's due.
  final String state;

  /// Open beside the list.
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = TextStyle(color: colors.onSurfaceVariant);

    return Semantics(
      selected: selected,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        clipBehavior: Clip.antiAlias,
        color: selected ? colors.secondaryContainer : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(heading, style: theme.textTheme.titleMedium)),
                    const SizedBox(width: 12),
                    Text(
                      amount,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(title, style: theme.textTheme.bodyMedium?.merge(muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    status,
                    Text(state, style: theme.textTheme.bodySmall?.merge(muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
