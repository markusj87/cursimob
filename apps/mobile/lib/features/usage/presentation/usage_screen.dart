import 'package:cursimob/core/result/error_display.dart';
import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final usageAsync = ref.watch(usageProvider);
    final formatter = NumberFormat.decimalPattern();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.usage)),
      body: usageAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (usage) {
          if (usage == null) {
            return Center(child: Text(l10n.errorGeneric));
          }
          return ListView(
            padding: const EdgeInsets.all(AppTokens.spacingXl),
            children: [
              Text(l10n.usage, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppTokens.spacingLg),
              _StatRow(
                label: l10n.tokensIn,
                value: formatter.format(usage.totalTokensIn),
              ),
              _StatRow(
                label: l10n.tokensOut,
                value: formatter.format(usage.totalTokensOut),
              ),
              _StatRow(
                label: l10n.runCount,
                value: usage.runCount.toString(),
              ),
              const SizedBox(height: AppTokens.spacingXxl),
              Text(l10n.budget, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppTokens.spacingLg),
              TextField(
                controller: _budgetController,
                decoration: InputDecoration(labelText: l10n.tokenCeiling),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppTokens.spacingLg),
              ElevatedButton(
                onPressed: _savingBudget ? null : _saveBudget,
                child: _savingBudget
                    ? const CircularProgressIndicator(strokeWidth: 2)
                    : Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spacingMd),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(value, style: AppTokens.titleMedium),
        ],
      ),
    );
  }
}
