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
import 'package:intl/intl.dart';

class UsageDashboardBody extends StatelessWidget {
  const UsageDashboardBody({
    super.key,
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
              child: UsageStatCard(
                label: l10n.tokensIn,
                value: formatter.format(dashboard.totalTokensIn),
                icon: Icons.south_west_rounded,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppTokens.spacingMd),
            Expanded(
              child: UsageStatCard(
                label: l10n.tokensOut,
                value: formatter.format(dashboard.totalTokensOut),
                icon: Icons.north_east_rounded,
                color: ext.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spacingMd),
        UsageStatCard(
          label: l10n.runCount,
          value: formatter.format(dashboard.runCount),
          icon: Icons.play_circle_outline_rounded,
          color: ext.warning,
        ),
        if (dashboard.totalCostUsd != null) ...[
          const SizedBox(height: AppTokens.spacingMd),
          UsageStatCard(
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
        UsageBudgetProgressCard(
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
        UsageRecentRunsSection(
          key: ValueKey('${dashboard.runCount}-${dashboard.recentRunsTotal}'),
          initialRuns: dashboard.recentRuns,
          pageSize: dashboard.recentRunsPageSize,
          hasMore: dashboard.recentRunsHasMore,
          totalRuns: dashboard.recentRunsTotal,
        ),
      ],
    );
  }
}

class UsageRecentRunsSection extends ConsumerStatefulWidget {
  const UsageRecentRunsSection({
    super.key,
    required this.initialRuns,
    required this.pageSize,
    required this.hasMore,
    required this.totalRuns,
  });

  final List<UsageRunSummary> initialRuns;
  final int pageSize;
  final bool hasMore;
  final int totalRuns;

  @override
  ConsumerState<UsageRecentRunsSection> createState() =>
      _UsageRecentRunsSectionState();
}

class _UsageRecentRunsSectionState extends ConsumerState<UsageRecentRunsSection> {
  late List<UsageRunSummary> _runs;
  late int _nextPage;
  late bool _hasMore;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _resetFromWidget();
  }

  @override
  void didUpdateWidget(covariant UsageRecentRunsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.totalRuns != widget.totalRuns ||
        oldWidget.initialRuns != widget.initialRuns) {
      _resetFromWidget();
    }
  }

  void _resetFromWidget() {
    _runs = List<UsageRunSummary>.from(widget.initialRuns);
    _nextPage = 1;
    _hasMore = widget.hasMore;
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    final result = await ref.read(usageRepositoryProvider).getMyUsage(
          runsPage: _nextPage,
          runsPageSize: widget.pageSize,
          recentRunsOnly: true,
        );
    if (!mounted) return;
    setState(() => _loadingMore = false);
    if (result.isErr) {
      final error = result.errorOrNull;
      if (error != null) {
        showAppErrorSnackBar(context, error);
      }
      return;
    }
    final page = result.valueOrNull;
    if (page == null) return;
    setState(() {
      _runs = [..._runs, ...page.recentRuns];
      _nextPage += 1;
      _hasMore = page.recentRunsHasMore;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.usageRecentRuns),
        if (widget.totalRuns > 0) ...[
          const SizedBox(height: AppTokens.spacingSm),
          Text(
            l10n.usageRecentRunsCount(widget.totalRuns),
            style: theme.textTheme.bodySmall?.copyWith(
              color: ext.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: AppTokens.spacingMd),
        if (_runs.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppTokens.spacingLg),
            child: Text(
              l10n.usageNoRuns,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ext.textSecondary,
              ),
            ),
          )
        else ...[
          ..._runs.map(
            (run) => Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.spacingMd),
              child: UsageRecentRunCard(run: run),
            ),
          ),
          if (_hasMore)
            OutlinedButton(
              onPressed: _loadingMore ? null : _loadMore,
              child: _loadingMore
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.usageLoadMoreRuns),
            ),
        ],
      ],
    );
  }
}

class UsageBudgetProgressCard extends StatelessWidget {
  const UsageBudgetProgressCard({
    super.key,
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
