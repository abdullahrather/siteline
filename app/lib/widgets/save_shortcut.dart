import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Ctrl+S, or ⌘S on Apple keyboards, saves the form inside, as the Save button does.
class SaveShortcut extends StatelessWidget {
  const SaveShortcut({super.key, required this.onSave, required this.child});

  /// Null while saving isn't possible, as with a disabled Save button.
  final VoidCallback? onSave;
  final Widget child;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => onSave?.call(),
      const SingleActivator(LogicalKeyboardKey.keyS, meta: true): () => onSave?.call(),
    },
    // Takes the focus when the form opens, so the shortcut works before a field is chosen.
    child: Focus(autofocus: true, child: child),
  );
}
