import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/keys/presentation/cursor_key_screen.dart';
import 'package:cursimob/features/onboarding/widgets/step_indicator.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:cursimob/features/repo_picker/presentation/repo_picker.dart';
import 'package:cursimob/features/sessions/presentation/sessions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
          _errorMessage = patch.errorOrNull?.message ?? context.l10n.errorGeneric;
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
    setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.onboardingTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.onboardingTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spacingXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OnboardingStepIndicator(currentStep: _step, totalSteps: 4),
              const SizedBox(height: AppTokens.spacingXl),
              OnboardingStepLabels(step: _step),
              const SizedBox(height: AppTokens.spacingXl),
              Expanded(child: _buildStep(context)),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.spacingMd),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              Row(
                children: [
                  if (_step > 0)
                    TextButton(onPressed: _back, child: Text(l10n.onboardingBack)),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _canContinue && !_finishing ? _advance : null,
                    child: _finishing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _step == 3 ? l10n.onboardingFinish : l10n.onboardingNext,
                          ),
                  ),
                ],
              ),
            ],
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
      0 => Center(
          child: Text(
            l10n.onboardingStep1,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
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

class _GitConnectStep extends ConsumerStatefulWidget {
  const _GitConnectStep({required this.onConnected});

  final VoidCallback onConnected;

  @override
  ConsumerState<_GitConnectStep> createState() => _GitConnectStepState();
}

class _GitConnectStepState extends ConsumerState<_GitConnectStep> {
  bool _loading = false;
  bool _connected = false;

  Future<void> _check() async {
    setState(() => _loading = true);
    final result = await ref.read(reposRepositoryProvider).checkConnection();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _connected = result.valueOrNull?.connected ?? false;
    });
    if (_connected) widget.onConnected();
  }

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _connected ? Icons.check_circle : Icons.link_off,
          size: 64,
          color: _connected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
        ),
        const SizedBox(height: AppTokens.spacingLg),
        Text(
          _connected ? l10n.gitConnected : l10n.gitNotConnected,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppTokens.spacingXl),
        ElevatedButton(
          onPressed: _loading ? null : _check,
          child: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.reconnectGit),
        ),
      ],
    );
  }
}
