import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/widgets.dart';
import '../../../core/app_info.dart';
import '../../../core/l10n.dart';
import '../../backend/domain/app_backend.dart';
import '../../backend/domain/remote_config.dart';
import 'admin_controller.dart';

/// The remote settings: which builds must or may update, and the
/// announcement on everyone's home screen.
class AdminConfigTab extends ConsumerWidget {
  const AdminConfigTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(adminConfigControllerProvider);
    return switch (config) {
      // Keyed by what is stored, so the fields start over after a save.
      AsyncData(:final value) => _ConfigForm(value, key: ValueKey(value)),
      AsyncError() => ErrorPanel(
        message: context.l10n.adminActionFailed,
        onRetry: () => ref.invalidate(adminConfigControllerProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _ConfigForm extends ConsumerStatefulWidget {
  const _ConfigForm(this.config, {super.key});

  final RemoteConfig config;

  @override
  ConsumerState<_ConfigForm> createState() => _ConfigFormState();
}

class _ConfigFormState extends ConsumerState<_ConfigForm> {
  late final _latest = TextEditingController(
    text: '${widget.config.latestBuild}',
  );
  late final _min = TextEditingController(text: '${widget.config.minBuild}');
  late final _title = TextEditingController(
    text: widget.config.notice?.title ?? '',
  );
  late final _body = TextEditingController(
    text: widget.config.notice?.body ?? '',
  );
  late final _link = TextEditingController(
    text: widget.config.notice?.link?.toString() ?? '',
  );
  bool _saving = false;

  @override
  void dispose() {
    _latest.dispose();
    _min.dispose();
    _title.dispose();
    _body.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final draft = ConfigDraft(
      minBuild: int.tryParse(_min.text.trim()) ?? 0,
      latestBuild: int.tryParse(_latest.text.trim()) ?? 0,
      title: _title.text,
      body: _body.text,
      link: _link.text,
    );
    if (draft.problem == null && draft.blocksMoreThan(widget.config)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.adminBlockTitle),
          content: Text(l10n.adminBlockBody(draft.minBuild)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const Key('admin-block-confirm'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.adminBlockConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _saving = true);
    String message;
    try {
      final problem = await ref
          .read(adminConfigControllerProvider.notifier)
          .save(draft);
      message = switch (problem) {
        null => l10n.adminSaved,
        ConfigProblem.minAboveLatest => l10n.adminProblemMinAboveLatest,
        ConfigProblem.noticeWithoutTitle => l10n.adminProblemNoTitle,
        ConfigProblem.badLink => l10n.adminProblemBadLink,
      };
    } on BackendException {
      message = l10n.adminActionFailed;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      key: const Key('admin-config'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(l10n.adminThisBuild(appBuild)),
        const SizedBox(height: 16),
        _BuildField(
          key: const Key('admin-latest-build'),
          controller: _latest,
          label: l10n.adminLatestBuild,
          help: l10n.adminLatestBuildHelp,
        ),
        const SizedBox(height: 16),
        _BuildField(
          key: const Key('admin-min-build'),
          controller: _min,
          label: l10n.adminMinBuild,
          help: l10n.adminMinBuildHelp,
        ),
        SectionTitle(l10n.adminAnnouncement),
        Text(
          l10n.adminAnnouncementHelp,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('admin-notice-title'),
          controller: _title,
          maxLength: Announcement.maxTitle,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.adminNoticeTitle,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('admin-notice-body'),
          controller: _body,
          maxLength: Announcement.maxBody,
          minLines: 2,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.adminNoticeBody,
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('admin-notice-link'),
          controller: _link,
          maxLength: Announcement.maxLink,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.adminNoticeLink,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('admin-save'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

/// A field for a build number: digits only.
class _BuildField extends StatelessWidget {
  const _BuildField({
    required this.controller,
    required this.label,
    required this.help,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String help;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      decoration: InputDecoration(
        labelText: label,
        helperText: help,
        helperMaxLines: 3,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
