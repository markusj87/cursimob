import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ChatStatusBadges extends StatelessWidget {
  const ChatStatusBadges({
    super.key,
    required this.status,
    this.mode,
    this.tokensIn,
    this.tokensOut,
  });

  final String status;
  final String? mode;
  final int? tokensIn;
  final int? tokensOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppTokens.spacingSm,
      runSpacing: AppTokens.spacingSm,
      children: [
        _Badge(label: _statusLabel(l10n, status), tone: _toneForStatus(status)),
        if (mode != null) _Badge(label: mode!.toUpperCase()),
        if (tokensIn != null) _Badge(label: '${l10n.tokensIn}: $tokensIn'),
        if (tokensOut != null) _Badge(label: '${l10n.tokensOut}: $tokensOut'),
      ],
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) {
    return switch (status) {
      'queued' => l10n.statusQueued,
      'running' => l10n.statusRunning,
      'done' => l10n.statusDone,
      'error' => l10n.statusError,
      'busy' => l10n.agentBusy,
      _ => status,
    };
  }

  _BadgeTone _toneForStatus(String status) {
    return switch (status) {
      'running' || 'queued' => _BadgeTone.info,
      'done' => _BadgeTone.success,
      'error' || 'busy' => _BadgeTone.error,
      _ => _BadgeTone.neutral,
    };
  }
}

enum _BadgeTone { neutral, info, success, error }

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.tone = _BadgeTone.neutral});

  final String label;
  final _BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>();
    final color = switch (tone) {
      _BadgeTone.info => Theme.of(context).colorScheme.primary,
      _BadgeTone.success => ext?.success ?? Colors.green,
      _BadgeTone.error => Theme.of(context).colorScheme.error,
      _BadgeTone.neutral => Theme.of(context).colorScheme.onSurface,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spacingMd,
        vertical: AppTokens.spacingXs,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(AppTokens.radiusSm),
      ),
      child: Text(label, style: AppTokens.labelMedium.copyWith(color: color)),
    );
  }
}
