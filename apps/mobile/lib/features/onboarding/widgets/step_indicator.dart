import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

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
    return Row(
      children: List.generate(totalSteps, (index) {
        final active = index <= currentStep;
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(
              right: index == totalSteps - 1 ? 0 : AppTokens.spacingSm,
            ),
            decoration: BoxDecoration(
              color: active
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            ),
          ),
        );
      }),
    );
  }
}

class OnboardingStepLabels extends StatelessWidget {
  const OnboardingStepLabels({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.onboardingStep1,
      l10n.onboardingStep2,
      l10n.onboardingStep3,
      l10n.onboardingStep4,
    ];
    return Text(
      labels[step.clamp(0, labels.length - 1)],
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}
