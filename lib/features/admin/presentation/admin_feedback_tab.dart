import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/widgets.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../backend/domain/app_backend.dart';
import '../../backend/domain/feedback.dart';
import '../../backend/presentation/feedback_screen.dart';
import 'admin_controller.dart';

/// What users wrote, open notes first.
class AdminFeedbackTab extends ConsumerStatefulWidget {
  const AdminFeedbackTab({super.key});

  @override
  ConsumerState<AdminFeedbackTab> createState() => _AdminFeedbackTabState();
}

class _AdminFeedbackTabState extends ConsumerState<AdminFeedbackTab> {
  bool _showDone = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final feedback = ref.watch(adminFeedbackControllerProvider);
    return switch (feedback) {
      AsyncData(:final value) => () {
        final shown = [
          for (final item in value)
            if (item.done == _showDone) item,
        ];
        final open = value.where((item) => !item.done).length;
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(adminFeedbackControllerProvider.notifier).refresh(),
          child: ListView.builder(
            key: const Key('admin-feedback'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            // The filter, then the notes, or one line saying there are none.
            itemCount: shown.isEmpty ? 2 : shown.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(l10n.adminFeedbackOpen(open)),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(
                          l10n.adminFeedbackDone(value.length - open),
                        ),
                      ),
                    ],
                    selected: {_showDone},
                    onSelectionChanged: (picked) =>
                        setState(() => _showDone = picked.first),
                  ),
                );
              }
              if (shown.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.adminNoFeedback,
                    textAlign: TextAlign.center,
                  ),
                );
              }
              final item = shown[index - 1];
              return _FeedbackCard(item, key: ValueKey(item.id));
            },
          ),
        );
      }(),
      AsyncError() => ErrorPanel(
        message: l10n.adminActionFailed,
        onRetry: () => ref.invalidate(adminFeedbackControllerProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _FeedbackCard extends ConsumerWidget {
  const _FeedbackCard(this.item, {super.key});

  final FeedbackItem item;

  /// Runs a change and says so when the backend refused it.
  Future<void> _run(
    BuildContext context,
    Future<void> Function() change,
  ) async {
    try {
      await change();
    } on BackendException {
      if (!context.mounted) return;
      showMessage(context, context.l10n.adminActionFailed);
    }
  }

  Future<void> _editNote(BuildContext context, WidgetRef ref) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: item.note),
    );
    if (note == null || !context.mounted) return;
    await _run(
      context,
      () => ref
          .read(adminFeedbackControllerProvider.notifier)
          .mark(item, done: item.done, note: note),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.adminDeleteFeedbackConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('admin-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteForever),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      context,
      () => ref.read(adminFeedbackControllerProvider.notifier).delete(item),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final controller = ref.read(adminFeedbackControllerProvider.notifier);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card.outlined(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(item.kind.icon, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.kind.label(l10n),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.adminFeedbackMeta(
                  formatDateTime(item.at, context.localeName),
                  item.version,
                  item.build,
                  item.lang,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              SelectableText(item.text),
              if (item.note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.adminNoteValue(item.note),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    key: Key('admin-done-${item.id}'),
                    onPressed: () => _run(
                      context,
                      () => controller.mark(
                        item,
                        done: !item.done,
                        note: item.note,
                      ),
                    ),
                    child: Text(
                      item.done ? l10n.adminReopen : l10n.adminMarkDone,
                    ),
                  ),
                  TextButton(
                    key: Key('admin-note-${item.id}'),
                    onPressed: () => _editNote(context, ref),
                    child: Text(l10n.adminNote),
                  ),
                  IconButton(
                    key: Key('admin-delete-${item.id}'),
                    tooltip: l10n.adminDeleteFeedback,
                    onPressed: () => _delete(context, ref),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the developer's own note on a piece of feedback.
class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});

  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.adminNote),
      content: TextField(
        key: const Key('admin-note-field'),
        controller: _note,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        maxLength: FeedbackItem.maxNote,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('admin-note-save'),
          onPressed: () => Navigator.of(context).pop(_note.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
