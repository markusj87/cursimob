import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/result/error_display.dart';
import 'package:cursimob/design/widgets/empty_state.dart';
import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:cursimob/features/usage/presentation/usage_screen_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
        error: (_, __) => Center(
          child: EmptyState(
            icon: Icons.error_outline_rounded,
            title: l10n.errorGeneric,
            action: OutlinedButton(
              onPressed: () => ref.invalidate(usageProvider),
              child: Text(l10n.retry),
            ),
          ),
        ),
        data: (dashboard) {
          if (dashboard == null) {
            return Center(child: Text(l10n.errorGeneric));
          }
          _syncBudgetField(dashboard);
          return UsageDashboardBody(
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
