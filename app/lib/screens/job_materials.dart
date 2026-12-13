import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../l10n/app_localizations.dart';
import '../local/sync.dart';
import '../widgets/async_view.dart';
import '../widgets/save_shortcut.dart';
import 'job_media.dart';

/// Material used on the job, such as cable or sockets. Workers record it on site, offline too,
/// and correct or delete what they recorded themselves.
class JobMaterials extends ConsumerWidget {
  const JobMaterials({super.key, required this.job, required this.worker});

  final Job job;
  final bool worker;

  Future<void> _edit(BuildContext context, WidgetRef ref, {JobMaterial? material}) async {
    final result = await showDialog<_MaterialInput>(
      context: context,
      builder: (_) => MaterialDialog(material: material),
    );
    if (result == null) return;
    await ref
        .read(syncProvider.notifier)
        .saveMaterial(
          job,
          material: material,
          description: result.description,
          quantity: result.quantity,
          unit: result.unit,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final me = ref.watch(authProvider).value?.user.id;
    final number = quantityFormat(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: t.materials),
        if (job.materials.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(t.noMaterialsYet),
          ),
        for (final material in job.materials)
          Builder(
            builder: (context) {
              final mine = worker && material.user.id == me;
              return ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(material.description),
                subtitle: Text(material.user.name),
                onTap: mine ? () => _edit(context, ref, material: material) : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${number.format(material.quantity)} ${unitLabel(t, material.unit)}'),
                    if (mine)
                      IconButton(
                        tooltip: t.deleteMaterial,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirmDelete(
                            context,
                            title: t.deleteMaterial,
                            name: material.description,
                          )) {
                            await ref.read(syncProvider.notifier).deleteMaterial(job, material);
                          }
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        if (worker && me != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => _edit(context, ref),
              icon: const Icon(Icons.add),
              label: Text(t.addMaterial),
            ),
          ),
      ],
    );
  }
}

/// "12.5" or "12,5": up to three decimals, in the app's language.
NumberFormat quantityFormat(BuildContext context) =>
    NumberFormat('#,##0.###', Localizations.localeOf(context).toString());

String unitLabel(AppLocalizations t, Unit unit) => switch (unit) {
  Unit.piece => t.unitPiece,
  Unit.metre => t.unitMetre,
  Unit.squareMetre => t.unitSquareMetre,
  Unit.cubicMetre => t.unitCubicMetre,
  Unit.kilogram => t.unitKilogram,
  Unit.litre => t.unitLitre,
  Unit.hour => t.unitHour,
};

/// A number typed with a decimal point or comma, as people write it in English or German.
num? parseNumber(String text) => num.tryParse(text.trim().replaceAll(',', '.'));

typedef _MaterialInput = ({String description, num quantity, Unit unit});

/// Asks what was used and how much; starts from [material] when correcting it.
class MaterialDialog extends StatefulWidget {
  const MaterialDialog({super.key, this.material});

  final JobMaterial? material;

  @override
  State<MaterialDialog> createState() => _MaterialDialogState();
}

class _MaterialDialogState extends State<MaterialDialog> {
  final _form = GlobalKey<FormState>();
  late final _description = TextEditingController(text: widget.material?.description);
  late final _quantity = TextEditingController();
  late Unit _unit = widget.material?.unit ?? Unit.piece;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.material case final material? when _quantity.text.isEmpty) {
      // Without thousands separators, so it reads back as typed.
      final locale = Localizations.localeOf(context).toString();
      _quantity.text = NumberFormat('0.###', locale).format(material.quantity);
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop<_MaterialInput>(context, (
      description: _description.text.trim(),
      quantity: parseNumber(_quantity.text)!,
      unit: _unit,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SaveShortcut(
      onSave: _save,
      child: AlertDialog(
        title: Text(widget.material == null ? t.addMaterial : t.editMaterial),
        content: Form(
          key: _form,
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _description,
                  autofocus: true,
                  decoration: InputDecoration(labelText: t.materialDescription),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? t.materialDescriptionRequired : null,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantity,
                        decoration: InputDecoration(labelText: t.quantity),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          final quantity = parseNumber(value ?? '');
                          final decimals = (value ?? '').trim().split(RegExp('[.,]')).skip(1);
                          return quantity == null ||
                                  quantity <= 0 ||
                                  (decimals.isNotEmpty && decimals.first.length > 3)
                              ? t.quantityInvalid
                              : null;
                        },
                        onFieldSubmitted: (_) => _save(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 120,
                      child: DropdownButtonFormField<Unit>(
                        initialValue: _unit,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: t.unit),
                        items: [
                          // Hours are for work on invoices, not for material.
                          for (final unit in Unit.values.where((unit) => unit != Unit.hour))
                            DropdownMenuItem(
                              value: unit,
                              child: Text(unitLabel(t, unit), overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (unit) => setState(() => _unit = unit!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          FilledButton(onPressed: _save, child: Text(t.save)),
        ],
      ),
    );
  }
}
