import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../local/database.dart';
import '../local/sync.dart';
import '../theme.dart';
import 'status_pill.dart';

/// What a worker's device is doing with the server, at a glance.
enum SyncShown { synced, syncing, waiting, offline, failed }

SyncShown syncShown(SyncState sync, int pending) => switch (sync.status) {
  SyncStatus.syncing => SyncShown.syncing,
  SyncStatus.offline => SyncShown.offline,
  SyncStatus.failed => SyncShown.failed,
  SyncStatus.idle when pending > 0 => SyncShown.waiting,
  SyncStatus.idle => SyncShown.synced,
};

const _icons = {
  SyncShown.synced: Icons.cloud_done_outlined,
  SyncShown.syncing: Icons.cloud_sync_outlined,
  SyncShown.waiting: Icons.cloud_queue_outlined,
  SyncShown.offline: Icons.cloud_off_outlined,
  SyncShown.failed: Icons.sync_problem_outlined,
};

const _tones = {
  SyncShown.synced: StatusTone.success,
  SyncShown.syncing: StatusTone.active,
  SyncShown.waiting: StatusTone.open,
  SyncShown.offline: StatusTone.neutral,
  SyncShown.failed: StatusTone.danger,
};

String _label(AppLocalizations t, SyncShown shown) => switch (shown) {
  SyncShown.synced => t.syncStateSynced,
  SyncShown.syncing => t.syncStateSyncing,
  SyncShown.waiting => t.waitingToSend,
  SyncShown.offline => t.syncStateOffline,
  SyncShown.failed => t.syncStateFailed,
};

/// The sync state as an app bar button: a cloud coloured by state, gently pulsing while it
/// syncs, with the number of changes still to send. It opens the sync sheet.
class SyncIndicator extends ConsumerWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final pending = ref.watch(pendingChangesProvider).value?.length ?? 0;
    final shown = syncShown(ref.watch(syncProvider), pending);
    final color = Theme.of(context).extension<StatusColors>()!.foreground(_tones[shown]!);
    return IconButton(
      tooltip: _label(t, shown),
      onPressed: () => showSyncSheet(context),
      icon: Badge(
        isLabelVisible: pending > 0,
        label: Text('$pending'),
        child: _Pulse(
          on: shown == SyncShown.syncing,
          child: Icon(_icons[shown], color: color),
        ),
      ),
    );
  }
}

/// Fades its child in and out while [on], unless the device asks for less motion.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.35,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_Pulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  void _update() {
    if (widget.on && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.value = _controller.upperBound;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _controller, child: widget.child);
}

/// The sync sheet: the state, when the device last synced, a button to sync now, and every
/// change still waiting to be sent.
Future<void> showSyncSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => const _SyncSheet(),
);

class _SyncSheet extends ConsumerWidget {
  const _SyncSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final sync = ref.watch(syncProvider);
    final changes = ref.watch(pendingChangesProvider).value ?? [];
    final shown = syncShown(sync, changes.length);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    String time(DateTime at) => DateFormat.Md(locale).add_Hm().format(at.toLocal());

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(t.syncTitle, style: text.titleLarge)),
                    StatusPill(label: _label(t, shown), tone: _tones[shown]!),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  sync.lastSynced == null ? t.neverSynced : t.lastSynced(time(sync.lastSynced!)),
                  style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: shown == SyncShown.syncing
                      ? null
                      : () => ref.read(syncProvider.notifier).sync(),
                  icon: const Icon(Icons.sync),
                  label: Text(t.syncNow),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (changes.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(t.nothingToSend, textAlign: TextAlign.center),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                    child: Text(t.pendingChanges(changes.length), style: text.titleSmall),
                  ),
                  for (final change in changes)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      leading: const Icon(Icons.schedule_send_outlined),
                      title: Text(
                        // "time" is a reserved word in the translations' select.
                        t.changeKind(
                          change.kind == ChangeKind.time ? 'timeEntry' : change.kind.name,
                        ),
                      ),
                      subtitle: Consumer(
                        builder: (context, ref, _) => Text(
                          [
                            ?ref.watch(localJobProvider(change.jobId)).value?.title,
                            time(change.changedAt),
                          ].join(' · '),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
