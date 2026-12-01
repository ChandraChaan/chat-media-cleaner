import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/widgets.dart';
import '../../../core/app_info.dart';
import '../../../core/l10n.dart';
import '../domain/remote_config.dart';
import 'backend_controller.dart';

/// Opens [uri] outside the app and says so when nothing could.
Future<void> openLink(BuildContext context, WidgetRef ref, Uri uri) async {
  final opened = await ref.read(linkOpenerProvider)(uri);
  if (opened || !context.mounted) return;
  showMessage(context, context.l10n.linkFailed);
}

/// What the backend has to say on the home screen: the one-time question
/// about anonymous statistics, a newer version, and the developer's
/// announcement. Takes no space in a build without a backend.
class BackendNotices extends ConsumerWidget {
  const BackendNotices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(backendControllerProvider).value;
    if (state == null || !state.available) return const SizedBox.shrink();
    final notice = state.notice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.asksAboutUsage) const _UsageQuestion(),
        if (state.update == UpdateState.available) const _UpdateAvailable(),
        if (notice != null) _NoticeCard(notice, key: ValueKey(notice.id)),
      ],
    );
  }
}

class _NoticeFrame extends StatelessWidget {
  const _NoticeFrame({
    required this.icon,
    required this.title,
    required this.body,
    required this.actions,
    this.onClose,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card.filled(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: theme.colorScheme.onSecondaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (onClose != null)
                    IconButton(
                      tooltip: context.l10n.noticeDismiss,
                      onPressed: onClose,
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
              if (body.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 8),
                  child: Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              if (actions.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(spacing: 8, children: actions),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asked once. Nothing is reported until the user has answered.
class _UsageQuestion extends ConsumerWidget {
  const _UsageQuestion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(backendControllerProvider.notifier);
    return _NoticeFrame(
      icon: Icons.insights_outlined,
      title: l10n.usageAskTitle,
      body: l10n.usageAskBody,
      actions: [
        TextButton(
          key: const Key('usage-no'),
          onPressed: () => controller.setShareUsage(false),
          child: Text(l10n.usageAskNo),
        ),
        FilledButton(
          key: const Key('usage-yes'),
          onPressed: () => controller.setShareUsage(true),
          child: Text(l10n.usageAskYes),
        ),
      ],
    );
  }
}

class _UpdateAvailable extends ConsumerWidget {
  const _UpdateAvailable();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return _NoticeFrame(
      icon: Icons.system_update_outlined,
      title: l10n.updateAvailableTitle,
      body: l10n.updateAvailableBody,
      actions: [
        FilledButton(
          key: const Key('update-available'),
          onPressed: () => openLink(context, ref, playStoreUri),
          child: Text(l10n.updateAction),
        ),
      ],
    );
  }
}

class _NoticeCard extends ConsumerWidget {
  const _NoticeCard(this.notice, {super.key});

  final Announcement notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = notice.link;
    return _NoticeFrame(
      icon: Icons.campaign_outlined,
      title: notice.title,
      body: notice.body,
      onClose: () =>
          ref.read(backendControllerProvider.notifier).dismissNotice(),
      actions: [
        if (link != null)
          FilledButton.tonal(
            key: const Key('notice-open'),
            onPressed: () => openLink(context, ref, link),
            child: Text(context.l10n.actionOpen),
          ),
      ],
    );
  }
}
