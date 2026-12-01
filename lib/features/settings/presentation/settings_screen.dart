import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/widgets.dart';
import '../../../core/app_info.dart';
import '../../../core/l10n.dart';
import '../../../core/media_labels.dart';
import '../../access/presentation/access_screen.dart';
import '../../access/presentation/storage_access_controller.dart';
import '../../admin/presentation/admin_screen.dart';
import '../../backend/domain/app_backend.dart';
import '../../backend/presentation/backend_controller.dart';
import '../../backend/presentation/feedback_screen.dart';
import '../../browse/presentation/browse_home.dart';
import '../../media/domain/media_source.dart';
import '../../trash/presentation/trash_controller.dart';
import '../domain/app_settings.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final online = ref.watch(backendAvailableProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: switch (settings) {
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            SectionTitle(l10n.settingsTrash),
            _ChoiceTile<int>(
              key: const Key('trash-days'),
              title: l10n.trashDaysSetting,
              value: value.trashDays,
              choices: AppSettings.trashDayChoices,
              label: l10n.days,
              onChanged: (days) async {
                await controller.setTrashDays(days);
                await ref
                    .read(trashControllerProvider.notifier)
                    .deleteExpired();
              },
            ),
            SectionTitle(l10n.settingsGroups),
            _ChoiceTile<int>(
              key: const Key('old-months'),
              title: l10n.oldMonthsSetting,
              value: value.oldAfterMonths,
              choices: AppSettings.oldAfterMonthChoices,
              label: l10n.months,
              onChanged: controller.setOldAfterMonths,
            ),
            SectionTitle(l10n.settingsFolders),
            const _AllFilesTile(),
            for (final source in value.sources)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_outlined),
                title: Text(source.label(l10n)),
                subtitle: Text(SourceLocator.pathOf(source.rootId)),
                trailing: IconButton(
                  tooltip: l10n.removeAccess,
                  icon: const Icon(Icons.link_off),
                  onPressed: () => _remove(context, ref, source),
                ),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.add),
              title: Text(l10n.addFolder),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AccessScreen(pushed: true),
                ),
              ),
            ),
            if (online) ...[
              SectionTitle(l10n.settingsPrivacy),
              const _ShareUsageTile(),
              ListTile(
                key: const Key('send-feedback'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.rate_review_outlined),
                title: Text(l10n.feedbackTitle),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FeedbackScreen(),
                  ),
                ),
              ),
              ListTile(
                key: const Key('delete-my-data'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.deleteDataTitle),
                subtitle: Text(l10n.deleteDataBody),
                onTap: () => _deleteMyData(context, ref),
              ),
            ],
            SectionTitle(l10n.settingsAbout),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.privacyTitle),
              subtitle: Text(
                online ? l10n.privacyBodyOnline : l10n.privacyBody,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.notAffiliatedTitle),
              subtitle: Text(l10n.notAffiliated),
            ),
            AboutListTile(
              icon: const Icon(Icons.description_outlined),
              applicationName: l10n.appTitle,
              applicationVersion: appVersion,
              applicationLegalese: l10n.legalese,
              child: Text(l10n.aboutAndLicenses),
            ),
            const _VersionTile(),
          ],
        ),
        AsyncError() => ErrorPanel(
          onRetry: () => ref.invalidate(settingsControllerProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Future<void> _deleteMyData(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteDataTitle),
        content: Text(l10n.deleteDataBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('delete-my-data-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteDataConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    String message;
    try {
      await ref.read(backendControllerProvider.notifier).deleteMyData();
      message = l10n.deleteDataDone;
    } on BackendException {
      message = l10n.deleteDataFailed;
    }
    if (!context.mounted) return;
    showMessage(context, message);
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    MediaSource source,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeAccessTitle(source.label(l10n))),
        content: Text(l10n.removeAccessBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.removeAccess),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(trashControllerProvider.notifier).deleteForSource(source.id);
    await ref.read(settingsControllerProvider.notifier).removeSource(source);
  }
}

/// A title with a drop-down of number choices, for example days.
class _ChoiceTile<T extends Object> extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.value,
    required this.choices,
    required this.label,
    required this.onChanged,
    super.key,
  });

  final String title;
  final T value;
  final List<T> choices;
  final String Function(T value) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Not a ListTile: its trailing slot can't wrap, and with large text on
    // a narrow phone the drop-down is wider than the tile allows. Here the
    // choice sits beside the title when both fit, and under it when not.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          // As wide as its longest choice, but never wider than the row:
          // past that the label is cut short instead of overflowing.
          IntrinsicWidth(
            child: DropdownButton<T>(
              isExpanded: true,
              value: value,
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
              items: [
                for (final c in choices)
                  DropdownMenuItem(
                    value: c,
                    child: Text(
                      label(c),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether the app has all-files access, and a way to ask for it.
class _AllFilesTile extends ConsumerWidget {
  const _AllFilesTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final granted = ref.watch(allFilesAccessControllerProvider).value ?? false;
    return ListTile(
      key: const Key('settings-all-files'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(granted ? Icons.folder_copy : Icons.folder_copy_outlined),
      title: Text(l10n.allFilesSetting),
      subtitle: Text(
        granted ? l10n.allFilesSettingOn : l10n.allFilesSettingOff,
      ),
      onTap: granted ? null : () => requestAllFiles(context, ref),
    );
  }
}

/// Anonymous statistics on or off. Off until the user has said yes.
class _ShareUsageTile extends ConsumerWidget {
  const _ShareUsageTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final share = ref.watch(
      backendControllerProvider.select((s) => s.value?.shareUsage ?? false),
    );
    return SwitchListTile(
      key: const Key('share-usage'),
      contentPadding: EdgeInsets.zero,
      secondary: const Icon(Icons.insights_outlined),
      title: Text(l10n.usageSetting),
      subtitle: Text(l10n.usageSettingBody),
      value: share,
      onChanged: (on) =>
          ref.read(backendControllerProvider.notifier).setShareUsage(on),
    );
  }
}

/// The version line. Seven taps open the owner's console: a shortcut, not
/// a lock. What the console can read is decided by the backend's security
/// rules (docs/ADMIN.md).
class _VersionTile extends StatefulWidget {
  const _VersionTile();

  @override
  State<_VersionTile> createState() => _VersionTileState();
}

class _VersionTileState extends State<_VersionTile> {
  static const _tapsToOpen = 7;
  int _taps = 0;

  void _tap() {
    if (++_taps < _tapsToOpen) return;
    _taps = 0;
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AdminScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: const Key('version'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.tag),
      title: Text(context.l10n.versionLine(appVersion, appBuild)),
      onTap: _tap,
    );
  }
}
