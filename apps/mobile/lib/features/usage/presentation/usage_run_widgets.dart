import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_card.dart';
import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UsageRecentRunCard extends StatelessWidget {
  const UsageRecentRunCard({super.key, required this.run});

  final UsageRunSummary run;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final formatter = NumberFormat.decimalPattern();
    final currency = NumberFormat.simpleCurrency();
    final timeFormatter = DateFormat.MMMd().add_Hm();

    return AppCard(
      padding: const EdgeInsets.all(AppTokens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  run.promptPreview.isNotEmpty ? run.promptPreview : run.id,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: AppTokens.spacingSm),
              UsageRunStatusChip(status: run.status),
            ],
          ),
          const SizedBox(height: AppTokens.spacingSm),
          Text(
            timeFormatter.format(run.createdAt.toLocal()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: ext.textSecondary,
            ),
          ),
          const SizedBox(height: AppTokens.spacingSm),
          Text(
            l10n.usageRunTokens(
              formatter.format(run.tokensIn),
              formatter.format(run.tokensOut),
            ),
            style: theme.textTheme.bodyMedium,
          ),
          if (run.costUsd != null) ...[
            const SizedBox(height: 2),
            Text(
              l10n.usageRunCost(currency.format(run.costUsd)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: ext.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class UsageRunStatusChip extends StatelessWidget {
  const UsageRunStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final color = switch (status) {
      'done' => ext.success,
      'error' => theme.colorScheme.error,
      'running' || 'queued' || 'cancelling' => theme.colorScheme.primary,
      _ => ext.textSecondary,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spacingSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.radiusSm),
      ),
      child: Text(
        status,
        style: theme.textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class UsageStatCard extends StatelessWidget {
  const UsageStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppTokens.spacingLg),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppTokens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ext.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
