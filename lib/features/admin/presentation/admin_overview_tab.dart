import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/widgets.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../domain/admin_stats.dart';
import 'admin_controller.dart';

/// Installs and active users, worked out from the install records.
class AdminOverviewTab extends ConsumerWidget {
  const AdminOverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(adminOverviewControllerProvider);
    return switch (stats) {
      AsyncData(:final value) => RefreshIndicator(
        onRefresh: () =>
            ref.read(adminOverviewControllerProvider.notifier).refresh(),
        child: _Overview(value),
      ),
      AsyncError() => ErrorPanel(
        message: context.l10n.adminActionFailed,
        onRetry: () => ref.invalidate(adminOverviewControllerProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _Overview extends StatelessWidget {
  const _Overview(this.stats);

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = context.localeName;
    final busiest = stats.newByDay.fold(0, (m, d) => d.count > m ? d.count : m);
    return ListView(
      key: const Key('admin-overview'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (stats.total == 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(l10n.adminNoInstalls),
          ),
        // Two tiles a row on a phone, more on wider screens, all one width.
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final columns = (constraints.maxWidth / 180).floor().clamp(2, 6);
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            final tiles = [
              (l10n.adminInstalls, stats.total),
              (l10n.adminNewToday, stats.newToday),
              (l10n.adminNew7, stats.new7),
              (l10n.adminNew30, stats.new30),
              (l10n.adminActiveToday, stats.activeToday),
              (l10n.adminActive7, stats.active7),
              (l10n.adminActive30, stats.active30),
              (l10n.adminAway30, stats.away30),
              (l10n.adminOpenedOnce, stats.openedOnce),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (label, value) in tiles)
                  SizedBox(width: width, child: _StatTile(label, value)),
              ],
            );
          },
        ),
        SectionTitle(l10n.adminNewByDay),
        for (final day in stats.newByDay)
          _BarRow(
            label: DateFormat.MMMd(locale).format(day.day),
            count: day.count,
            max: busiest,
          ),
        if (stats.versions.isNotEmpty) ...[
          SectionTitle(l10n.adminVersions),
          for (final share in stats.versions)
            _BarRow(label: share.label, count: share.count, max: stats.total),
        ],
        if (stats.languages.isNotEmpty) ...[
          SectionTitle(l10n.adminLanguages),
          for (final share in stats.languages)
            _BarRow(label: share.label, count: share.count, max: stats.total),
        ],
        const SizedBox(height: 24),
        Text(
          l10n.adminOverviewNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatCount(value, context.localeName),
                  style: theme.textTheme.headlineSmall,
                ),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A label, a bar as long as [count] is of [max], and the number itself:
/// the bar never carries the value alone.
class _BarRow extends StatelessWidget {
  const _BarRow({required this.label, required this.count, required this.max});

  final String label;
  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(flex: 3, child: Text(label)),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: max <= 0 ? 0 : count / max,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 40),
              child: Text(
                formatCount(count, context.localeName),
                textAlign: TextAlign.end,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
