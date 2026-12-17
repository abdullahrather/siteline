import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/avatar.dart';
import '../widgets/messages.dart';
import '../widgets/shell.dart';
import '../widgets/status_pill.dart';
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
                  leading: Avatar(name: member.name),
                  title: Text(member.name),
                  subtitle: Text(member.email),
                  trailing: StatusPill(label: roleLabel(t, member.role), tone: StatusTone.neutral),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
