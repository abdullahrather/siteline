import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../push/push.dart';
import '../widgets/async_view.dart';
import '../widgets/messages.dart';

/// What happened to the signed-in person's jobs, newest first.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _readAll(BuildContext context, WidgetRef ref) async {
    try {
      await Api.send(() => ref.read(apiProvider).notifications.notificationReadAll());
    } on ApiException catch (error) {
      if (context.mounted) {
        showMessage(context, failureMessage(AppLocalizations.of(context), error));
      }
      return;
    }
    ref.invalidate(notificationsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final notices = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.notifications),
        actions: [
          if ((notices.value?.unreadCount ?? 0) > 0)
            TextButton(onPressed: () => _readAll(context, ref), child: Text(t.markAllRead)),
        ],
      ),
      body: Readable(
        child: Column(
          children: [
            const _PushBanner(),
            Expanded(
              child: AsyncView(
                value: notices,
                onRetry: () => ref.invalidate(notificationsProvider),
                builder: (result) => result.data.isEmpty
                    ? Center(child: Text(t.noNotifications))
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(notificationsProvider.future),
                        child: ListView(
                          children: [for (final notice in result.data) _NoticeTile(notice: notice)],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeTile extends ConsumerWidget {
  const _NoticeTile({required this.notice});

  final Notice notice;

  /// Marks it read on the server, and opens the job unless it's no longer the person's.
  void _open(BuildContext context, WidgetRef ref) {
    if (notice.readAt == null) {
      unawaited(
        Api.send(() => ref.read(apiProvider).notifications.notificationRead(notice.id))
            .then((_) => ref.invalidate(notificationsProvider))
            .catchError((Object _) {}), // Stays unread; it can be opened again.
      );
    }
    if (notice.kind != NoticeKind.unassigned) context.push('/jobs/${notice.jobId}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final unread = notice.readAt == null;
    final (icon, title) = switch (notice.kind) {
      NoticeKind.assigned => (Icons.assignment_ind_outlined, t.noticeAssigned(notice.jobTitle)),
      NoticeKind.unassigned => (Icons.person_remove_outlined, t.noticeUnassigned(notice.jobTitle)),
      NoticeKind.cancelled => (Icons.event_busy_outlined, t.noticeCancelled(notice.jobTitle)),
      _ => (Icons.task_alt, t.noticeFinished(notice.jobTitle)),
    };
    final starts = DateTime.tryParse(notice.startsAt ?? '')?.toLocal();
    final details = [
      if (starts != null) t.noticeStarts(DateFormat.MMMEd(locale).add_Hm().format(starts)),
      ?notice.by,
    ].join(' · ');

    return ListTile(
      leading: Badge(isLabelVisible: unread, smallSize: 8, child: Icon(icon)),
      title: Text(title, style: unread ? const TextStyle(fontWeight: FontWeight.w600) : null),
      subtitle: details.isEmpty ? null : Text(details),
      trailing: notice.createdAt == null
          ? null
          : Text(
              DateFormat.MMMd(locale).add_Hm().format(notice.createdAt!.toLocal()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
      onTap: () => _open(context, ref),
    );
  }
}

/// Offers push notifications on this device, or says they're blocked in its settings.
class _PushBanner extends ConsumerWidget {
  const _PushBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final state = ref.watch(pushProvider).value;
    if (state != PushState.off && state != PushState.blocked) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(16),
      child: ListTile(
        leading: Icon(
          state == PushState.off
              ? Icons.notifications_active_outlined
              : Icons.notifications_off_outlined,
        ),
        title: Text(state == PushState.off ? t.pushOff : t.pushBlocked),
        trailing: state == PushState.off
            ? FilledButton(
                onPressed: () => ref.read(pushProvider.notifier).turnOn(),
                child: Text(t.turnOn),
              )
            : null,
      ),
    );
  }
}

/// The bell in the app bar, with how many notifications are unread.
class NotificationsButton extends ConsumerWidget {
  const NotificationsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final unread = ref.watch(notificationsProvider).value?.unreadCount ?? 0;

    return IconButton(
      tooltip: t.notifications,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () => context.push('/notifications'),
    );
  }
}
