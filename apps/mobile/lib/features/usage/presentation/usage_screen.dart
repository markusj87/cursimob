import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/result/error_display.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_card.dart';
import 'package:cursimob/design/widgets/section_header.dart';
import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

final usageProvider = FutureProvider<UsageSummary?>((ref) async {
  final result = await ref.watch(usageRepositoryProvider).getMyUsage();
  return result.valueOrNull;
});

class UsageScreen extends ConsumerStatefulWidget {
  const UsageScreen({super.key});

  @override
  ConsumerState<UsageScreen> createState() => _UsageScreenState();
}

class _UsageScreenState extends ConsumerState<UsageScreen> {
  final _budgetController = TextEditingController(text: '100000');
  bool _savingBudget = false;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final usageAsync = ref.watch(usageProvider);
    final formatter = NumberFormat.decimalPattern();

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
        data: (usage) {
          if (usage == null) {
            return Center(child: Text(l10n.errorGeneric));
          }
          final tokensTotal = usage.totalTokensIn + usage.totalTokensOut;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spacingLg,
              AppTokens.spacingMd,
              AppTokens.spacingLg,
              AppTokens.spacingXxl,
            ),
            children: [
              SectionHeader(
                eyebrow: l10n.usage,
                title: formatter.format(tokensTotal),
                description: l10n.usageSubtitle,
              ),
              const SizedBox(height: AppTokens.spacingLg),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: l10n.tokensIn,
                      value: formatter.format(usage.totalTokensIn),
                      icon: Icons.south_west_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppTokens.spacingMd),
                  Expanded(
                    child: _StatCard(
                      label: l10n.tokensOut,
                      value: formatter.format(usage.totalTokensOut),
                      icon: Icons.north_east_rounded,
                      color: ext.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.spacingMd),
              _StatCard(
                label: l10n.runCount,
                value: formatter.format(usage.runCount),
                icon: Icons.play_circle_outline_rounded,
                color: ext.warning,
              ),
              const SizedBox(height: AppTokens.spacingXxl),
              SectionHeader(
                title: l10n.budget,
                description: l10n.budgetHint,
              ),
              const SizedBox(height: AppTokens.spacingLg),
              TextField(
                controller: _budgetController,
                decoration: InputDecoration(
                  labelText: l10n.tokenCeiling,
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined,
                      size: 20),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppTokens.spacingLg),
              ElevatedButton(
                onPressed: _savingBudget ? null : _saveBudget,
                child: _savingBudget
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
            ],
          );
        },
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
