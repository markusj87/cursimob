import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

/// Slim progress bar with a numeric label, used at the top of onboarding.
class OnboardingStepIndicator extends StatelessWidget {
  const OnboardingStepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final l10n = context.l10n;
    final progress = ((currentStep + 1) / totalSteps).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.onboardingStepCount(currentStep + 1, totalSteps),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: ext.textMuted,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spacingSm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: SizedBox(
            height: 6,
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: ext.surfaceHigh,
              valueColor:
                  AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class OnboardingStepLabels extends StatelessWidget {
  const OnboardingStepLabels({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final labels = [
      l10n.onboardingStep1,
      l10n.onboardingStep2,
      l10n.onboardingStep3,
      l10n.onboardingStep4,
    ];
    return Text(
      labels[step.clamp(0, labels.length - 1)],
      style: theme.textTheme.displayMedium?.copyWith(
        fontSize: 26,
        height: 1.2,
      ),
    );
  }
}
