import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/messages.dart';
import '../widgets/shell.dart';
import 'notifications_screen.dart';

/// Everyone in the company and their role.
class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.team), actions: const [NotificationsButton(), AccountButton()]),
      body: AsyncView(
        value: ref.watch(teamProvider),
        onRetry: () => ref.invalidate(teamProvider),
        builder: (team) => Readable(
          child: ListView(
            children: [
              for (final member in team)
                ListTile(
                  leading: CircleAvatar(child: Text(member.name.characters.first)),
                  title: Text(member.name),
                  subtitle: Text(member.email),
                  trailing: Text(roleLabel(t, member.role)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
