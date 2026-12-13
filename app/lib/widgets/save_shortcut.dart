import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Ctrl+S, or ⌘S on Apple keyboards, saves the form inside, as the Save button does.
class SaveShortcut extends StatefulWidget {
  const SaveShortcut({super.key, required this.onSave, required this.child});

  /// Null while saving isn't possible, as with a disabled Save button.
  final VoidCallback? onSave;
  final Widget child;

  @override
  State<SaveShortcut> createState() => _SaveShortcutState();
}

class _SaveShortcutState extends State<SaveShortcut> {
  final _focus = FocusNode(debugLabel: 'SaveShortcut');

  @override
  void initState() {
    super.initState();
    // Takes the focus when the form opens, so the shortcut works before a field is chosen, but
    // leaves it with a field that asked for it (autofocus), so typing goes straight in.
    // A field's autofocus is applied just after the first frame, so this looks after that.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(() {
        if (mounted && !_focus.hasFocus) _focus.requestFocus();
      }),
    );
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => widget.onSave?.call(),
      const SingleActivator(LogicalKeyboardKey.keyS, meta: true): () => widget.onSave?.call(),
    },
    child: Focus(focusNode: _focus, child: widget.child),
  );
}
