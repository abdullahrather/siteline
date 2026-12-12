import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_controller.dart';
import '../l10n/app_localizations.dart';

/// A placeholder until jobs arrive in Phase 2.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final user = ref.watch(authProvider).value?.user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: [
          TextButton.icon(
            onPressed: () => ref.read(authProvider.notifier).signOut(),
            icon: const Icon(Icons.logout),
            label: Text(t.signOut),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.welcome(user.name), style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(t.signedInAs(user.email)),
              const SizedBox(height: 24),
              Text(t.comingSoon, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
