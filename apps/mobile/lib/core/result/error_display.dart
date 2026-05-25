import 'package:cursimob/app/localization.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Maps API error codes to localized user-facing messages.
String localizedErrorMessage(BuildContext context, AppError error) {
  final l10n = context.l10n;
  return switch (error.code) {
    'network_error' => l10n.errorNetwork,
    'unauthorized' => l10n.errorUnauthorized,
    'validation_error' => l10n.errorValidation,
    'agent_busy' => l10n.agentBusy,
    'agent_not_found' => l10n.errorAgentNotFound,
    _ => error.message.isNotEmpty ? error.message : l10n.errorGeneric,
  };
}

void showAppErrorSnackBar(BuildContext context, AppError error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(localizedErrorMessage(context, error))),
  );
}

extension AppErrorL10n on AppLocalizations {
  String messageFor(AppError error) {
    return switch (error.code) {
      'network_error' => errorNetwork,
      'unauthorized' => errorUnauthorized,
      'validation_error' => errorValidation,
      'agent_busy' => agentBusy,
      _ => error.message.isNotEmpty ? error.message : errorGeneric,
    };
  }
}
