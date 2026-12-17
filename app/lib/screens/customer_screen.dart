import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/avatar.dart';
import '../widgets/messages.dart';
import 'site_dialog.dart';

/// A customer's details and their sites.
class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref, CustomerDetail customer) async {
    final t = AppLocalizations.of(context);
    if (!await confirmDelete(context, title: t.deleteCustomer, name: customer.name)) return;
    try {
      await Api.send(() => ref.read(apiProvider).customers.customersDestroy(customer.id));
    } on ApiException catch (error) {
      if (context.mounted) {
        showMessage(
          context,
          error.failure == ApiFailure.conflict ? t.customerHasJobs : failureMessage(t, error),
        );
      }
      return;
    }
    ref.invalidate(customerListProvider);
    if (context.mounted) context.pop();
  }

  Future<void> _deleteSite(BuildContext context, WidgetRef ref, Site site) async {
    final t = AppLocalizations.of(context);
    if (!await confirmDelete(context, title: t.deleteSite, name: site.name ?? site.street)) return;
    try {
      await Api.send(() => ref.read(apiProvider).sites.sitesDestroy(site.id));
    } on ApiException catch (error) {
      if (context.mounted) {
        showMessage(
          context,
          error.failure == ApiFailure.conflict ? t.siteHasJobs : failureMessage(t, error),
        );
      }
      return;
    }
    ref.invalidate(customerProvider(id));
    ref.invalidate(customerListProvider);
  }

  Future<void> _editSite(BuildContext context, WidgetRef ref, {Site? site}) async {
    final country = ref.read(authProvider).value!.user.company.country;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => SiteDialog(customerId: id, site: site, defaultCountry: country),
    );
    if (saved ?? false) {
      ref.invalidate(customerProvider(id));
      ref.invalidate(customerListProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final customer = ref.watch(customerProvider(id));

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.value?.name ?? ''),
        actions: [
          if (customer.value case final loaded?) ...[
            IconButton(
              tooltip: t.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/customers/$id/edit'),
            ),
            IconButton(
              tooltip: t.deleteCustomer,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, loaded),
            ),
          ],
        ],
      ),
      floatingActionButton: customer.hasValue
          ? FloatingActionButton.extended(
              onPressed: () => _editSite(context, ref),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(t.addSite),
            )
          : null,
      body: AsyncView(
        value: customer,
        onRetry: () => ref.invalidate(customerProvider(id)),
        builder: (customer) => Readable(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              _Contact(name: customer.name, email: customer.email, phone: customer.phone),
              if (customer.street case final street?)
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(t.billingAddress),
                  subtitle: Text(
                    '$street\n${customer.postalCode} ${customer.city}, ${customer.country}',
                  ),
                ),
              if ([
                    (t.vatId, customer.vatId),
                    (t.buyerReference, customer.buyerReference),
                    (t.peppolId, customer.peppolId),
                  ].where((detail) => detail.$2 != null).toList()
                  case final details when details.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(t.eInvoices),
                  subtitle: Text(
                    [for (final (label, value) in details) '$label: $value'].join('\n'),
                  ),
                ),
              if (customer.notes case final notes? when notes.isNotEmpty)
                ListTile(leading: const Icon(Icons.notes), title: Text(notes)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(t.sites, style: Theme.of(context).textTheme.titleSmall),
              ),
              if (customer.sites.isEmpty)
                Padding(padding: const EdgeInsets.all(16), child: Text(t.noSites)),
              for (final site in customer.sites)
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(site.name ?? site.street),
                  subtitle: Text(
                    [
                      if (site.name != null) site.street,
                      '${site.postalCode} ${site.city}',
                    ].join(', '),
                  ),
                  onTap: () => _editSite(context, ref, site: site),
                  trailing: IconButton(
                    tooltip: t.deleteSite,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteSite(context, ref, site),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The customer's initials, how to reach them, and buttons that call or email them.
class _Contact extends ConsumerWidget {
  const _Contact({required this.name, this.email, this.phone});

  final String name;
  final String? email;
  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Future<void> open(Uri link) async {
      if (!await ref.read(openLinkProvider)(link) && context.mounted) {
        showMessage(context, t.cantOpenLink);
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Avatar(name: name, size: 56),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (phone != null) SelectableText(phone!, style: theme.textTheme.bodyLarge),
                if (email != null)
                  SelectableText(
                    email!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (phone != null)
            IconButton.filledTonal(
              tooltip: t.call,
              icon: const Icon(Icons.phone_outlined),
              onPressed: () => open(Uri(scheme: 'tel', path: phone!.replaceAll(' ', ''))),
            ),
          if (email != null)
            IconButton.filledTonal(
              tooltip: t.sendEmail,
              icon: const Icon(Icons.email_outlined),
              onPressed: () => open(Uri(scheme: 'mailto', path: email)),
            ),
        ],
      ),
    );
  }
}
