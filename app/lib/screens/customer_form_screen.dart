import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/messages.dart';

/// Creates a customer, or edits the customer with [id].
class CustomerFormScreen extends ConsumerWidget {
  const CustomerFormScreen({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(id == null ? t.newCustomer : t.editCustomer)),
      body: id == null
          ? const _CustomerForm(customer: null)
          : AsyncView(
              value: ref.watch(customerProvider(id!)),
              onRetry: () => ref.invalidate(customerProvider(id!)),
              builder: (customer) => _CustomerForm(customer: customer),
            ),
    );
  }
}

class _CustomerForm extends ConsumerStatefulWidget {
  const _CustomerForm({required this.customer});

  final CustomerDetail? customer;

  @override
  ConsumerState<_CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends ConsumerState<_CustomerForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _email = TextEditingController(text: widget.customer?.email);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  late final _notes = TextEditingController(text: widget.customer?.notes);
  late final _street = TextEditingController(text: widget.customer?.street);
  late final _postalCode = TextEditingController(text: widget.customer?.postalCode);
  late final _city = TextEditingController(text: widget.customer?.city);
  late final _country = TextEditingController(
    text: widget.customer?.country ?? ref.read(authProvider).value?.user.company.country,
  );
  late final _vatId = TextEditingController(text: widget.customer?.vatId);
  late final _buyerReference = TextEditingController(text: widget.customer?.buyerReference);
  late final _peppolId = TextEditingController(text: widget.customer?.peppolId);
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _email,
      _phone,
      _notes,
      _street,
      _postalCode,
      _city,
      _country,
      _vatId,
      _buyerReference,
      _peppolId,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController controller) =>
      controller.text.trim().isEmpty ? null : controller.text.trim();

  /// The billing address goes whole or not at all; the country alone, filled in from the
  /// company, doesn't count.
  bool get _hasAddress => [_street, _postalCode, _city].any((field) => _text(field) != null);

  String? _addressPart(String? value) => _hasAddress && (value ?? '').trim().isEmpty
      ? AppLocalizations.of(context).billingAddressIncomplete
      : null;

  Future<void> _save() async {
    _errors.clear(); // Earlier answers from the server no longer apply.
    if (_busy || !_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final input = CustomerInput(
      name: _name.text.trim(),
      email: _text(_email),
      phone: _text(_phone),
      notes: _text(_notes),
      street: _hasAddress ? _text(_street) : null,
      postalCode: _hasAddress ? _text(_postalCode) : null,
      city: _hasAddress ? _text(_city) : null,
      country: _hasAddress ? _country.text.trim().toUpperCase() : null,
      vatId: _text(_vatId),
      buyerReference: _text(_buyerReference),
      peppolId: _text(_peppolId),
    );
    final customers = ref.read(apiProvider).customers;
    final existing = widget.customer;
    setState(() => _busy = true);
    try {
      final saved = await Api.call(
        () => existing == null
            ? customers.customersStore(input)
            : customers.customersUpdate(existing.id, input),
      );
      ref.invalidate(customerListProvider);
      ref.invalidate(customerProvider(saved.data.id));
      if (!mounted) return;
      existing == null ? context.pushReplacement('/customers/${saved.data.id}') : context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _errors
          ..clear()
          ..addAll(error.fieldErrors),
      );
      _form.currentState!.validate();
      showMessage(context, failureMessage(t, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SaveShortcut(
      onSave: _busy ? null : _save,
      child: Form(
        key: _form,
        child: Readable(
          maxWidth: 640,
          // Not a ListView: fields scrolled far out of view would be dropped, with their errors.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(labelText: t.name),
                  validator: serverChecked(
                    _errors,
                    'name',
                    (value) => (value ?? '').trim().isEmpty ? t.nameRequired : null,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  decoration: InputDecoration(labelText: t.email),
                  keyboardType: TextInputType.emailAddress,
                  validator: serverChecked(_errors, 'email', (value) {
                    final email = value?.trim() ?? '';
                    return email.isEmpty || email.contains('@') ? null : t.emailInvalid;
                  }),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phone,
                  decoration: InputDecoration(labelText: t.phone),
                  validator: serverChecked(_errors, 'phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notes,
                  decoration: InputDecoration(labelText: t.notes, alignLabelWithHint: true),
                  minLines: 3,
                  maxLines: 8,
                ),
                const SizedBox(height: 24),
                Text(t.billingAddress, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _street,
                  decoration: InputDecoration(labelText: t.street),
                  validator: serverChecked(_errors, 'street', _addressPart),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 140,
                      child: TextFormField(
                        controller: _postalCode,
                        decoration: InputDecoration(labelText: t.postalCode),
                        validator: serverChecked(_errors, 'postal_code', _addressPart),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _city,
                        decoration: InputDecoration(labelText: t.city),
                        validator: serverChecked(_errors, 'city', _addressPart),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _country,
                  decoration: InputDecoration(labelText: t.country),
                  validator: serverChecked(
                    _errors,
                    'country',
                    (value) =>
                        !_hasAddress || RegExp(r'^[A-Za-z]{2}$').hasMatch((value ?? '').trim())
                        ? null
                        : t.countryInvalid,
                  ),
                ),
                const SizedBox(height: 24),
                Text(t.eInvoices, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(t.eInvoicesHint),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _vatId,
                  decoration: InputDecoration(labelText: t.vatId),
                  validator: serverChecked(_errors, 'vat_id'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _buyerReference,
                  decoration: InputDecoration(labelText: t.buyerReference),
                  validator: serverChecked(_errors, 'buyer_reference'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _peppolId,
                  decoration: InputDecoration(labelText: t.peppolId, helperText: t.peppolIdHint),
                  validator: serverChecked(_errors, 'peppol_id', peppolIdCheck(t)),
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
