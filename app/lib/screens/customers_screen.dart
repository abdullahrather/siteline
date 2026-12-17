import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/avatar.dart';
import '../widgets/shell.dart';
import 'notifications_screen.dart';

/// All customers, searchable, a page at a time.
class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.customers),
        actions: const [NotificationsButton(), AccountButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/customers/new'),
        icon: const Icon(Icons.add),
        label: Text(t.newCustomer),
      ),
      body: Readable(
        child: CustomerSearch(onTap: (customer) => context.go('/customers/${customer.id}')),
      ),
    );
  }
}

/// Picks a customer for a job.
class CustomerPicker extends StatelessWidget {
  const CustomerPicker({super.key});

  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480, maxHeight: 560),
      child: CustomerSearch(onTap: (customer) => Navigator.pop(context, customer)),
    ),
  );
}

/// A search field over a list of customers.
class CustomerSearch extends ConsumerStatefulWidget {
  const CustomerSearch({super.key, required this.onTap});

  final ValueChanged<Customer> onTap;

  @override
  ConsumerState<CustomerSearch> createState() => _CustomerSearchState();
}

class _CustomerSearchState extends ConsumerState<CustomerSearch> {
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => setState(() => _query = text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = customerListProvider(_query);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: t.searchCustomers,
            ),
            onChanged: _search,
          ),
        ),
        Expanded(
          child: AsyncView(
            value: ref.watch(list),
            onRetry: () => ref.invalidate(list),
            builder: (page) => page.customers.isEmpty
                ? Center(child: Text(_query.isEmpty ? t.noCustomers : t.noCustomersFound))
                : ListView(
                    padding: const EdgeInsets.only(bottom: 88),
                    children: [
                      for (final customer in page.customers)
                        ListTile(
                          leading: Avatar(name: customer.name),
                          title: Text(customer.name),
                          subtitle: Text(
                            [
                              ?customer.email,
                              ?customer.phone,
                              t.sitesCount(customer.sitesCount ?? 0),
                            ].join(' · '),
                          ),
                          selected: OpenItem.idOf(context) == customer.id,
                          onTap: () => widget.onTap(customer),
                        ),
                      if (page.hasMore)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: () => ref.read(list.notifier).loadMore(),
                              child: Text(t.loadMore),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
