import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/messages.dart';
import 'job_materials.dart';

/// The company's own details, as quotes and invoices show them. Only owners change them.
class CompanyScreen extends ConsumerWidget {
  const CompanyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.companyDetails)),
      body: AsyncView(
        value: ref.watch(companyProvider),
        onRetry: () => ref.invalidate(companyProvider),
        // Starts afresh from what the server saved, such as the IBAN without spaces.
        builder: (company) => _CompanyForm(key: ObjectKey(company), company: company),
      ),
    );
  }
}

class _CompanyForm extends ConsumerStatefulWidget {
  const _CompanyForm({super.key, required this.company});

  final CompanyDetails company;

  @override
  ConsumerState<_CompanyForm> createState() => _CompanyFormState();
}

class _CompanyFormState extends ConsumerState<_CompanyForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.company.name);
  late final _street = TextEditingController(text: widget.company.street);
  late final _postalCode = TextEditingController(text: widget.company.postalCode);
  late final _city = TextEditingController(text: widget.company.city);
  late final _country = TextEditingController(text: widget.company.country);
  late final _currency = TextEditingController(text: widget.company.currency);
  late final _email = TextEditingController(text: widget.company.email);
  late final _phone = TextEditingController(text: widget.company.phone);
  late final _vatId = TextEditingController(text: widget.company.vatId);
  late final _taxNumber = TextEditingController(text: widget.company.taxNumber);
  late final _iban = TextEditingController(text: widget.company.iban);
  late final _bic = TextEditingController(text: widget.company.bic);
  late final _peppolId = TextEditingController(text: widget.company.peppolId);
  late final _hourlyRate = TextEditingController();
  late final _vatRate = TextEditingController();
  late final _paymentDays = TextEditingController(text: widget.company.paymentDays?.toString());
  late bool _smallBusiness = widget.company.smallBusiness;
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  bool _busy = false;

  List<TextEditingController> get _all => [
    _name,
    _street,
    _postalCode,
    _city,
    _country,
    _currency,
    _email,
    _phone,
    _vatId,
    _taxNumber,
    _iban,
    _bic,
    _peppolId,
    _hourlyRate,
    _vatRate,
    _paymentDays,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Numbers as people write them in the app's language, such as 68,50 in German.
    final number = NumberFormat('0.##', Localizations.localeOf(context).toString());
    if (widget.company.hourlyRate case final rate? when _hourlyRate.text.isEmpty) {
      _hourlyRate.text = number.format(rate);
    }
    if (widget.company.vatRate case final rate? when _vatRate.text.isEmpty) {
      _vatRate.text = number.format(rate);
    }
  }

  @override
  void dispose() {
    for (final controller in _all) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController controller) =>
      controller.text.trim().isEmpty ? null : controller.text.trim();

  /// Empty is fine; otherwise a number of at least 0.
  String? _number(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final number = parseNumber(value!);
    return number == null || number < 0 ? AppLocalizations.of(context).numberInvalid : null;
  }

  Future<void> _save() async {
    _errors.clear(); // Earlier answers from the server no longer apply.
    if (_busy || !_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final input = CompanyInput(
      name: _name.text.trim(),
      street: _text(_street),
      postalCode: _text(_postalCode),
      city: _text(_city),
      country: _country.text.trim().toUpperCase(),
      currency: _currency.text.trim().toUpperCase(),
      email: _text(_email),
      phone: _text(_phone),
      vatId: _text(_vatId),
      taxNumber: _text(_taxNumber),
      iban: _text(_iban),
      bic: _text(_bic),
      peppolId: _text(_peppolId),
      hourlyRate: parseNumber(_hourlyRate.text),
      vatRate: parseNumber(_vatRate.text),
      paymentDays: int.tryParse(_paymentDays.text.trim()),
      smallBusiness: _smallBusiness,
    );
    setState(() => _busy = true);
    try {
      await Api.call(() => ref.read(apiProvider).company.companyUpdate(input));
      ref.invalidate(companyProvider);
      if (mounted) showMessage(context, t.saved);
      // The name and country also show elsewhere in the app.
      await ref.read(authProvider.notifier).refresh();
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

  Widget _field(
    TextEditingController controller,
    String label,
    String field, {
    FormFieldValidator<String>? validator,
    TextInputType? keyboardType,
    String? helperText,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, helperText: helperText),
      keyboardType: keyboardType,
      validator: serverChecked(_errors, field, validator),
    ),
  );

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return SaveShortcut(
      onSave: _busy ? null : _save,
      child: Form(
        key: _form,
        child: Readable(
          maxWidth: 640,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(t.companyDetailsHint),
              ),
              _field(
                _name,
                t.name,
                'name',
                validator: (value) => (value ?? '').trim().isEmpty ? t.nameRequired : null,
              ),
              _heading(t.address),
              _field(_street, t.street, 'street'),
              _field(_postalCode, t.postalCode, 'postal_code'),
              _field(_city, t.city, 'city'),
              _field(
                _country,
                t.country,
                'country',
                validator: (value) => RegExp(r'^[A-Za-z]{2}$').hasMatch((value ?? '').trim())
                    ? null
                    : t.countryInvalid,
              ),
              _field(_email, t.email, 'email', keyboardType: TextInputType.emailAddress),
              _field(_phone, t.phone, 'phone', keyboardType: TextInputType.phone),
              _heading(t.taxAndBank),
              _field(_vatId, t.vatId, 'vat_id'),
              _field(_taxNumber, t.taxNumber, 'tax_number'),
              _field(_iban, t.iban, 'iban'),
              _field(_bic, t.bic, 'bic'),
              _heading(t.eInvoices),
              _field(
                _peppolId,
                t.peppolId,
                'peppol_id',
                helperText: t.peppolIdHint,
                validator: peppolIdCheck(t),
              ),
              _heading(t.invoiceDefaults),
              _field(
                _currency,
                t.currency,
                'currency',
                validator: (value) => RegExp(r'^[A-Za-z]{3}$').hasMatch((value ?? '').trim())
                    ? null
                    : t.currencyInvalid,
              ),
              _field(
                _hourlyRate,
                t.hourlyRate,
                'hourly_rate',
                validator: _number,
                keyboardType: decimal,
              ),
              _field(_vatRate, t.vatRate, 'vat_rate', validator: _number, keyboardType: decimal),
              _field(
                _paymentDays,
                t.paymentDays,
                'payment_days',
                validator: (value) =>
                    (value ?? '').trim().isEmpty || int.tryParse(value!.trim()) != null
                    ? null
                    : t.numberInvalid,
                keyboardType: TextInputType.number,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.vatSmallBusiness),
                subtitle: Text(t.smallBusinessHint),
                value: _smallBusiness,
                onChanged: (value) => setState(() => _smallBusiness = value),
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}
