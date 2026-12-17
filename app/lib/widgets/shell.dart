import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../l10n/app_localizations.dart';
import '../live/live.dart';
import '../local/database.dart';
import '../push/push.dart';
import '../screens/customers_screen.dart';
import '../screens/invoices_screen.dart';
import '../screens/jobs_screen.dart';
import '../screens/quotes_screen.dart';

/// Wide screens (desktop, web, tablets) get a side rail; phones a bottom bar.
const wideLayout = 720.0;

/// Wide enough to show a list beside the item open from it.
const twoPaneLayout = 1080.0;

/// The id of the item open beside the list, so the list can mark it.
class OpenItem extends InheritedWidget {
  const OpenItem({super.key, required this.id, required super.child});

  final String? id;

  static String? idOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OpenItem>()?.id;

  @override
  bool updateShouldNotify(OpenItem oldWidget) => id != oldWidget.id;
}

/// On wide screens, a list with the item open from it (or its form) beside it.
class _TwoPanes extends StatelessWidget {
  const _TwoPanes({required this.location, required this.child});

  final String location;
  final Widget child;

  static const _lists = {
    'jobs': JobsScreen(),
    'customers': CustomersScreen(),
    'quotes': QuotesScreen(),
    'invoices': InvoicesScreen(),
  };

  @override
  Widget build(BuildContext context) {
    final segments = Uri.parse(location).pathSegments;
    final list = segments.isEmpty ? null : _lists[segments.first];
    if (list == null || MediaQuery.sizeOf(context).width < twoPaneLayout) return child;

    final open = segments.length > 1;
    return Row(
      children: [
        SizedBox(
          width: 400,
          child: OpenItem(id: open ? segments[1] : null, child: list),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Stack(
            children: [
              // The router's pages stay in place, hidden, while nothing is open.
              Offstage(
                offstage: !open,
                child: ExcludeFocus(excluding: !open, child: child),
              ),
              if (!open) const _NothingOpen(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The empty side of two panes, until something is picked from the list.
class _NothingOpen extends StatelessWidget {
  const _NothingOpen();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Icon(Icons.west_rounded, size: 32, color: colors.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).nothingOpen,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// The frame around the signed-in screens, which keeps them up to date live. Workers only have
/// their jobs, so no navigation.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _paths = ['/jobs', '/customers', '/quotes', '/invoices', '/team'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(liveProvider); // Live updates while signed in.
    ref.watch(pushProvider); // Push notifications, where the device has them.
    final session = ref.watch(authProvider).value;
    final body = _TwoPanes(location: location, child: child);
    if (session == null || !session.managesWork) return body;

    final t = AppLocalizations.of(context);
    final selected = _paths.indexWhere(location.startsWith).clamp(0, _paths.length - 1);
    void go(int index) => context.go(_paths[index]);
    final destinations = [
      (Icons.event_note_outlined, Icons.event_note, t.jobs),
      (Icons.people_outline, Icons.people, t.customers),
      (Icons.request_quote_outlined, Icons.request_quote, t.quotes),
      (Icons.receipt_long_outlined, Icons.receipt_long, t.invoices),
      (Icons.badge_outlined, Icons.badge, t.team),
    ];

    if (MediaQuery.sizeOf(context).width < wideLayout) {
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: go,
          destinations: [
            for (final (icon, selectedIcon, label) in destinations)
              NavigationDestination(
                icon: Icon(icon),
                selectedIcon: Icon(selectedIcon),
                label: label,
              ),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selected,
            onDestinationSelected: go,
            labelType: NavigationRailLabelType.all,
            destinations: [
              for (final (icon, selectedIcon, label) in destinations)
                NavigationRailDestination(
                  icon: Icon(icon),
                  selectedIcon: Icon(selectedIcon),
                  label: Text(label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Who is signed in, with sign-out. Sits in every main screen's app bar.
class AccountButton extends ConsumerWidget {
  const AccountButton({super.key});

  /// Signs out, after asking when changes made offline haven't reached the server yet.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final waiting = (await ref.read(databaseProvider).pendingChanges()).length;
    if (waiting > 0 && context.mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.notSentTitle),
          content: Text(t.notSentBody(waiting)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.signOutAnyway),
            ),
          ],
        ),
      );
      if (!(confirmed ?? false)) return;
    }
    await ref.read(authProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final user = ref.watch(authProvider).value?.user;
    if (user == null) return const SizedBox.shrink();

    return MenuAnchor(
      builder: (context, controller, _) => IconButton(
        tooltip: t.account,
        icon: CircleAvatar(radius: 16, child: Text(user.name.characters.first)),
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name, style: Theme.of(context).textTheme.titleSmall),
              Text(t.signedInAs(user.email), style: Theme.of(context).textTheme.bodySmall),
              Text(user.company.name, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        if (user.role == Role.owner)
          MenuItemButton(
            leadingIcon: const Icon(Icons.business_outlined),
            onPressed: () => context.push('/company'),
            child: Text(t.companyDetails),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.logout),
          onPressed: () => _signOut(context, ref),
          child: Text(t.signOut),
        ),
      ],
    );
  }
}
