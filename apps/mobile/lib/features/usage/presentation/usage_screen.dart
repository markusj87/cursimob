import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/result/error_display.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_card.dart';
import 'package:cursimob/design/widgets/section_header.dart';
import 'package:cursimob/design/widgets/settings_tile.dart';
import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

final usageProvider = FutureProvider<UsageDashboard?>((ref) async {
  final result = await ref.watch(usageRepositoryProvider).getMyUsage();
  return result.valueOrNull;
});

class UsageScreen extends ConsumerStatefulWidget {
  const UsageScreen({super.key});

  @override
  ConsumerState<UsageScreen> createState() => _UsageScreenState();
}

class _UsageScreenState extends ConsumerState<UsageScreen> {
  final _budgetController = TextEditingController();
  bool _budgetInitialized = false;
  bool _savingBudget = false;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  void _syncBudgetField(UsageDashboard dashboard) {
    if (_budgetInitialized) {
      return;
    }
    final ceiling = dashboard.budget?.tokenCeiling;
    if (ceiling != null) {
      _budgetController.text = ceiling.toString();
    }
    _budgetInitialized = true;
  }

  Future<void> _saveBudget() async {
    final ceiling = int.tryParse(_budgetController.text.trim());
    if (ceiling == null) return;
    setState(() => _savingBudget = true);
    final result = await ref.read(usageRepositoryProvider).putMyBudget(
          tokenCeiling: ceiling,
          period: 'daily',
        );
    if (!mounted) return;
    setState(() => _savingBudget = false);
    if (result.isOk) {
      ref.invalidate(usageProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.budgetSaved)),
      );
      return;
    }
    final error = result.errorOrNull;
    if (error != null) {
      showAppErrorSnackBar(context, error);
    }
  }

  Future<void> _openCursorSettings() async {
    final uri = Uri.parse('https://cursor.com/settings');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errorGeneric)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final usageAsync = ref.watch(usageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.usage),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: usageAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (dashboard) {
          if (dashboard == null) {
            return Center(child: Text(l10n.errorGeneric));
          }
          _syncBudgetField(dashboard);
          return _UsageBody(
            dashboard: dashboard,
            budgetController: _budgetController,
            savingBudget: _savingBudget,
            onSaveBudget: _saveBudget,
            onOpenCursorSettings: _openCursorSettings,
          );
        },
      ),
    );
  }
}

class _UsageBody extends StatelessWidget {
  const _UsageBody({
    required this.dashboard,
    required this.budgetController,
    required this.savingBudget,
    required this.onSaveBudget,
    required this.onOpenCursorSettings,
  });

  final UsageDashboard dashboard;
  final TextEditingController budgetController;
  final bool savingBudget;
  final VoidCallback onSaveBudget;
  final VoidCallback onOpenCursorSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final formatter = NumberFormat.decimalPattern();
    final currency = NumberFormat.simpleCurrency();
    final dateFormatter = DateFormat.yMMMd();

    final periodLabel = dashboard.periodStart != null &&
            dashboard.periodEnd != null
        ? l10n.usagePeriodRange(
            dateFormatter.format(dashboard.periodStart!.toLocal()),
            dateFormatter.format(dashboard.periodEnd!.toLocal()),
          )
        : l10n.usagePeriodDays(dashboard.periodDays);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.spacingLg,
        AppTokens.spacingMd,
        AppTokens.spacingLg,
        AppTokens.spacingXxl,
      ),
      children: [
        GroupLabel(l10n.cursorAccountSection),
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.open_in_new_rounded,
              title: l10n.cursorPlanManage,
              subtitle: l10n.cursorPlanManageSubtitle,
              onTap: onOpenCursorSettings,
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spacingXl),
        SectionHeader(
          eyebrow: l10n.usage,
          title: formatter.format(dashboard.totalTokens),
          description: l10n.usageTotalTokens,
        ),
        const SizedBox(height: AppTokens.spacingSm),
        Text(
          periodLabel,
          style: theme.textTheme.bodySmall?.copyWith(
            color: ext.textSecondary,
          ),
        ),
        const SizedBox(height: AppTokens.spacingLg),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: l10n.tokensIn,
                value: formatter.format(dashboard.totalTokensIn),
                icon: Icons.south_west_rounded,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppTokens.spacingMd),
            Expanded(
              child: _StatCard(
                label: l10n.tokensOut,
                value: formatter.format(dashboard.totalTokensOut),
                icon: Icons.north_east_rounded,
                color: ext.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spacingMd),
        _StatCard(
          label: l10n.runCount,
          value: formatter.format(dashboard.runCount),
          icon: Icons.play_circle_outline_rounded,
          color: ext.warning,
        ),
        if (dashboard.totalCostUsd != null) ...[
          const SizedBox(height: AppTokens.spacingMd),
          _StatCard(
            label: l10n.usageEstimatedCost,
            value: currency.format(dashboard.totalCostUsd),
            icon: Icons.payments_outlined,
            color: theme.colorScheme.secondary,
          ),
        ],
        const SizedBox(height: AppTokens.spacingXxl),
        SectionHeader(
          title: l10n.budget,
          description: l10n.budgetHint,
        ),
        const SizedBox(height: AppTokens.spacingLg),
        _BudgetProgressCard(
          budget: dashboard.budget,
          formatter: formatter,
        ),
        const SizedBox(height: AppTokens.spacingLg),
        TextField(
          controller: budgetController,
          decoration: InputDecoration(
            labelText: l10n.tokenCeiling,
            prefixIcon: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 20,
            ),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppTokens.spacingLg),
        ElevatedButton(
          onPressed: savingBudget ? null : onSaveBudget,
          child: savingBudget
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.save),
        ),
        const SizedBox(height: AppTokens.spacingXxl),
        SectionHeader(title: l10n.usageRecentRuns),
        const SizedBox(height: AppTokens.spacingMd),
        if (dashboard.recentRuns.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppTokens.spacingLg),
            child: Text(
              l10n.usageNoRuns,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ext.textSecondary,
              ),
            ),
          )
        else
          ...dashboard.recentRuns.map(
            (run) => Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.spacingMd),
              child: _RecentRunCard(run: run),
            ),
          ),
      ],
    );
  }
}

class _BudgetProgressCard extends StatelessWidget {
  const _BudgetProgressCard({
    required this.budget,
    required this.formatter,
  });

  final UsageBudgetStatus? budget;
  final NumberFormat formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    if (budget == null) {
      return AppCard(
        padding: const EdgeInsets.all(AppTokens.spacingLg),
        child: Text(
          l10n.usageBudgetUnset,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: ext.textSecondary,
          ),
        ),
      );
    }

    final progress = (budget!.percentUsed / 100).clamp(0.0, 1.0);
    final barColor = budget!.percentUsed >= budget!.warnAtPct
        ? theme.colorScheme.error
        : theme.colorScheme.primary;

    return AppCard(
      padding: const EdgeInsets.all(AppTokens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.usageBudgetProgress(
              formatter.format(budget!.tokensUsed),
              formatter.format(budget!.tokenCeiling),
            ),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: AppTokens.spacingSm),
          Text(
            l10n.usageBudgetPercent(budget!.percentUsed),
            style: theme.textTheme.bodySmall?.copyWith(
              color: ext.textSecondary,
            ),
          ),
          const SizedBox(height: AppTokens.spacingMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: ext.surfaceElevated,
              color: barColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentRunCard extends StatelessWidget {
  const _RecentRunCard({required this.run});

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
              _StatusChip(status: run.status),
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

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

class _StatCard extends StatelessWidget {
  const _StatCard({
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
