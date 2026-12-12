import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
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
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [_name, _email, _phone, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController controller) =>
      controller.text.trim().isEmpty ? null : controller.text.trim();

  Future<void> _save() async {
    _errors.clear(); // Earlier answers from the server no longer apply.
    if (_busy || !_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final input = CustomerInput(
      name: _name.text.trim(),
      email: _text(_email),
      phone: _text(_phone),
      notes: _text(_notes),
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

    return Form(
      key: _form,
      child: Readable(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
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
            FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
          ],
        ),
      ),
    );
  }
}
