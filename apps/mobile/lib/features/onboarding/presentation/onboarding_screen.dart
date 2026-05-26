import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/result/error_display.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_background.dart';
import 'package:cursimob/design/widgets/brand_mark.dart';
import 'package:cursimob/features/keys/presentation/cursor_key_screen.dart';
import 'package:cursimob/features/onboarding/widgets/step_indicator.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:cursimob/features/repo_picker/presentation/repo_picker.dart';
import 'package:cursimob/features/sessions/presentation/sessions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _gitConnected = false;
  bool _keyConfigured = false;
  String? _selectedRepo;
  String? _selectedBranch;
  bool _loading = true;
  bool _finishing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final profile = await ref.read(userProfileProvider.future);
    final keyStatus = await ref.read(keysRepositoryProvider).getStatus();
    if (!mounted) return;
    setState(() {
      final savedStep = profile?.onboardingStep ?? 0;
      _step = savedStep.clamp(0, 3);
      _keyConfigured = keyStatus.valueOrNull?.valid ?? false;
      _loading = false;
    });
  }

  Future<void> _advance() async {
    if (_finishing) return;
    if (_step < 3) {
      final nextStep = _step + 1;
      final patch = await ref
          .read(authRepositoryProvider)
          .patchMe({'onboardingStep': nextStep});
      if (!mounted) return;
      if (patch.isErr) {
        setState(() {
          _errorMessage = patch.errorOrNull != null
              ? localizedErrorMessage(context, patch.errorOrNull!)
              : context.l10n.errorGeneric;
        });
        return;
      }
      setState(() {
        _step = nextStep;
        _errorMessage = null;
      });
      ref.invalidate(userProfileProvider);
      return;
    }

    final repo = _selectedRepo;
    final branch = _selectedBranch;
    if (repo == null || branch == null) return;

    setState(() {
      _finishing = true;
      _errorMessage = null;
    });

    final createResult = await ref.read(agentsRepositoryProvider).createAgent(
          repoUrl: repo,
          baseBranch: branch,
          title: repoNameFromUrl(repo),
        );
    if (!mounted) return;
    if (createResult.isErr) {
      setState(() {
        _finishing = false;
        _errorMessage = createResult.errorOrNull?.message;
      });
      return;
    }

    final patch = await ref
        .read(authRepositoryProvider)
        .patchMe({'onboardingStep': 4});
    if (!mounted) return;
    if (patch.isErr) {
      setState(() {
        _finishing = false;
        _errorMessage = patch.errorOrNull?.message;
      });
      return;
    }

    ref.invalidate(userProfileProvider);
    ref.invalidate(agentsListProvider);
    if (mounted) context.go('/sessions');
  }

  Future<void> _back() async {
    if (_step == 0) {
      context.go('/sessions');
      return;
    }
    final previousStep = _step - 1;
    final patch = await ref
        .read(authRepositoryProvider)
        .patchMe({'onboardingStep': previousStep});
    if (!mounted) return;
    if (patch.isErr) {
      setState(() {
        _errorMessage = patch.errorOrNull != null
            ? localizedErrorMessage(context, patch.errorOrNull!)
            : context.l10n.errorGeneric;
      });
      return;
    }
    setState(() {
      _step = previousStep;
      _errorMessage = null;
    });
    ref.invalidate(userProfileProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      body: AppBackground(
        intensity: 0.6,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spacingXl,
              AppTokens.spacingLg,
              AppTokens.spacingXl,
              AppTokens.spacingXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const BrandWordmark(),
                    TextButton(
                      onPressed: () async {
                        await ref.read(authRepositoryProvider).logout();
                        ref.invalidate(authSessionProvider);
                        if (context.mounted) context.go('/');
                      },
                      child: Text(l10n.logout),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spacingXl),
                OnboardingStepIndicator(currentStep: _step, totalSteps: 4),
                const SizedBox(height: AppTokens.spacingXl),
                OnboardingStepLabels(step: _step),
                const SizedBox(height: AppTokens.spacingLg),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: ext.surfaceElevated,
                      borderRadius:
                          BorderRadius.circular(AppTokens.radiusLg),
                      border: Border.all(color: ext.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _buildStep(context),
                  ),
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppTokens.spacingMd),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 16,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: AppTokens.spacingSm),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppTokens.spacingLg),
                Row(
                  children: [
                    if (_step > 0)
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(
                          onPressed: _back,
                          child: Text(l10n.onboardingBack),
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: AppTokens.spacingSm),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        onPressed:
                            _canContinue && !_finishing ? _advance : null,
                        child: _finishing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _step == 3
                                    ? l10n.onboardingFinish
                                    : l10n.onboardingNext,
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _canContinue {
    return switch (_step) {
      0 => true,
      1 => _keyConfigured,
      2 => _gitConnected,
      3 => _selectedRepo != null && _selectedBranch != null,
      _ => false,
    };
  }

  Widget _buildStep(BuildContext context) {
    final l10n = context.l10n;
    return switch (_step) {
      0 => _WelcomeStep(
          title: l10n.onboardingWelcome,
          body: l10n.onboardingWelcomeBody,
        ),
      1 => CursorKeyScreen(
          embedded: true,
          onKeyConfigured: () => setState(() => _keyConfigured = true),
        ),
      2 => _GitConnectStep(
          onConnected: () => setState(() => _gitConnected = true),
        ),
      3 => RepoPicker(
          embedded: true,
          onSelectionChanged: (repo, branch) {
            setState(() {
              _selectedRepo = repo;
              _selectedBranch = branch;
            });
          },
        ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppTokens.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const BrandMark(size: 72),
          const SizedBox(height: AppTokens.spacingXl),
          Text(
            title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTokens.spacingMd),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacingMd,
            ),
            child: Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ext.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _GitConnectStep extends ConsumerStatefulWidget {
  const _GitConnectStep({required this.onConnected});

  final VoidCallback onConnected;

  @override
  ConsumerState<_GitConnectStep> createState() => _GitConnectStepState();
}

class _GitConnectStepState extends ConsumerState<_GitConnectStep> {
  static const _defaultIntegrationsUrl = 'https://cursor.com/settings';

  bool _loading = false;
  bool _connected = false;
  String? _helpUrl;
  String? _errorMessage;

  Future<void> _check() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    final result = await ref.read(reposRepositoryProvider).checkConnection();
    if (!mounted) return;
    if (result.isErr) {
      setState(() {
        _loading = false;
        _errorMessage =
            result.errorOrNull?.message ?? context.l10n.errorGeneric;
      });
      return;
    }
    final status = result.valueOrNull;
    setState(() {
      _loading = false;
      _connected = status?.connected ?? false;
      _helpUrl = status?.helpUrl;
    });
    if (_connected) widget.onConnected();
  }

  Future<void> _openIntegrations() async {
    final uri = Uri.tryParse(_helpUrl ?? _defaultIntegrationsUrl);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      setState(() {
        _errorMessage = context.l10n.errorGeneric;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppTokens.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _connected ? ext.successSoft : ext.accentSoft,
                borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              ),
              child: Icon(
                _connected
                    ? Icons.check_circle_rounded
                    : Icons.hub_outlined,
                size: 32,
                color: _connected ? ext.success : theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spacingLg),
          Text(
            _connected ? l10n.gitConnected : l10n.gitNotConnected,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (!_connected) ...[
            const SizedBox(height: AppTokens.spacingSm),
            Text(
              l10n.gitConnectHelp,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ext.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.spacingXs),
            Text(
              l10n.gitConnectHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: ext.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: AppTokens.spacingMd),
            Text(
              _errorMessage!,
              style: TextStyle(color: theme.colorScheme.error),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppTokens.spacingXl),
          if (!_connected) ...[
            ElevatedButton.icon(
              onPressed: _loading ? null : _openIntegrations,
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l10n.openCursorIntegrations),
            ),
            const SizedBox(height: AppTokens.spacingSm),
            OutlinedButton(
              onPressed: _loading ? null : _check,
              child: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.checkGitAgain),
            ),
          ] else
            OutlinedButton(
              onPressed: _loading ? null : _check,
              child: Text(l10n.checkGitAgain),
            ),
        ],
      ),
    );
  }
}
