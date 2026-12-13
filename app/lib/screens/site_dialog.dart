import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../l10n/app_localizations.dart';
import '../widgets/messages.dart';
import '../widgets/save_shortcut.dart';

/// Adds a site to a customer, or edits [site]. Pops true once saved.
class SiteDialog extends ConsumerStatefulWidget {
  const SiteDialog({super.key, required this.customerId, this.site, required this.defaultCountry});

  final String customerId;
  final Site? site;
  final String defaultCountry;

  @override
  ConsumerState<SiteDialog> createState() => _SiteDialogState();
}

class _SiteDialogState extends ConsumerState<SiteDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.site?.name);
  late final _street = TextEditingController(text: widget.site?.street);
  late final _postalCode = TextEditingController(text: widget.site?.postalCode);
  late final _city = TextEditingController(text: widget.site?.city);
  late final _country = TextEditingController(text: widget.site?.country ?? widget.defaultCountry);
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  String? _failure;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [_name, _street, _postalCode, _city, _country]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    _errors.clear(); // Earlier answers from the server no longer apply.
    if (_busy || !_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final input = SiteInput(
      name: _name.text.trim().isEmpty ? null : _name.text.trim(),
      street: _street.text.trim(),
      postalCode: _postalCode.text.trim(),
      city: _city.text.trim(),
      country: _country.text.trim().toUpperCase(),
      notes: widget.site?.notes,
    );
    final sites = ref.read(apiProvider).sites;
    setState(() => _busy = true);
    try {
      await Api.call(
        () => widget.site == null
            ? sites.siteStore(widget.customerId, input)
            : sites.sitesUpdate(widget.site!.id, input),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _errors
            ..clear()
            ..addAll(error.fieldErrors);
          _failure = failureMessage(t, error);
        });
        _form.currentState!.validate();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String? required(String? value) => (value ?? '').trim().isEmpty ? t.required : null;

    return SaveShortcut(
      onSave: _busy ? null : _save,
      child: AlertDialog(
        title: Text(widget.site == null ? t.addSite : t.editSite),
        content: SizedBox(
          width: 420,
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: InputDecoration(labelText: t.siteName),
                    validator: serverChecked(_errors, 'name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _street,
                    decoration: InputDecoration(labelText: t.street),
                    validator: serverChecked(_errors, 'street', required),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 130,
                        child: TextFormField(
                          controller: _postalCode,
                          decoration: InputDecoration(labelText: t.postalCode),
                          validator: serverChecked(_errors, 'postal_code', required),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _city,
                          decoration: InputDecoration(labelText: t.city),
                          validator: serverChecked(_errors, 'city', required),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _country,
                    decoration: InputDecoration(labelText: t.country),
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 2,
                    validator: serverChecked(
                      _errors,
                      'country',
                      (value) => RegExp(r'^[A-Za-z]{2}$').hasMatch(value?.trim() ?? '')
                          ? null
                          : t.countryInvalid,
                    ),
                  ),
                  if (_failure != null)
                    Text(_failure!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
        ],
      ),
    );
  }
}
