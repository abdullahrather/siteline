import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../local/sync.dart';
import '../auth/auth_controller.dart';
import '../widgets/async_view.dart';
import '../widgets/messages.dart';
import '../widgets/save_shortcut.dart';
import 'job_dictation.dart';
import 'job_media.dart';

/// What the team did on the job, in their own words, for the job report. Anyone who sees the job
/// can write it: workers on the device, offline too, and the office online.
class JobWorkNotes extends ConsumerWidget {
  const JobWorkNotes({super.key, required this.job, required this.worker});

  final Job job;
  final bool worker;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final notes = await showDialog<String>(
      context: context,
      builder: (_) => WorkNotesDialog(notes: job.workNotes ?? ''),
    );
    if (notes == null) return;
    if (worker) {
      await ref.read(syncProvider.notifier).writeWorkNotes(job, notes);
      return;
    }
    try {
      final request = sl.JobWorkNotesRequest(
        workNotes: notes.trim().isEmpty ? null : notes.trim(),
        changedAt: ref.read(clockProvider)(),
      );
      await Api.call(() => ref.read(apiProvider).jobWorkNotes.jobWorkNotes(job.id, request));
      ref.invalidate(jobProvider(job.id));
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final notes = job.workNotes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: t.workDone),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(notes ?? t.noWorkNotes),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _edit(context, ref),
                icon: Icon(notes == null ? Icons.edit_note : Icons.edit_outlined),
                label: Text(notes == null ? t.writeWorkNotes : t.edit),
              ),
              // Workers record materials too, so dictation is theirs; it needs the server.
              if (worker && (ref.watch(authProvider).value?.user.canDictate ?? false))
                OutlinedButton.icon(
                  onPressed: () => dictate(context, ref, job),
                  icon: const Icon(Icons.mic_none),
                  label: Text(t.dictate),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Asks for the text; returns it on Save, or null when cancelled.
class WorkNotesDialog extends StatefulWidget {
  const WorkNotesDialog({super.key, required this.notes});

  final String notes;

  @override
  State<WorkNotesDialog> createState() => _WorkNotesDialogState();
}

class _WorkNotesDialogState extends State<WorkNotesDialog> {
  late final _notes = TextEditingController(text: widget.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_notes.text);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SaveShortcut(
      onSave: _save,
      child: AlertDialog(
        title: Text(t.workDone),
        content: SizedBox(
          width: 500,
          child: TextField(
            controller: _notes,
            autofocus: true,
            minLines: 4,
            maxLines: 10,
            maxLength: 10000,
            decoration: InputDecoration(hintText: t.workNotesHint),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
          FilledButton(onPressed: _save, child: Text(t.save)),
        ],
      ),
    );
  }
}
