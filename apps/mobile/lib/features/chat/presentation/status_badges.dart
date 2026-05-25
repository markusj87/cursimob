import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/pill.dart';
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
        Pill(
          label: _statusLabel(l10n, status),
          icon: _statusIcon(status),
          tone: _toneForStatus(status),
        ),
        if (mode != null)
          Pill(label: mode!.toUpperCase(), icon: Icons.layers_rounded),
        if (tokensIn != null)
          Pill(label: '↓ $tokensIn', tone: PillTone.neutral),
        if (tokensOut != null)
          Pill(label: '↑ $tokensOut', tone: PillTone.neutral),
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
      'idle' => l10n.statusIdle,
      _ => status,
    };
  }

  IconData _statusIcon(String status) {
    return switch (status) {
      'queued' => Icons.hourglass_empty_rounded,
      'running' => Icons.auto_awesome_rounded,
      'done' => Icons.check_circle_rounded,
      'error' || 'busy' => Icons.error_outline_rounded,
      _ => Icons.circle_outlined,
    };
  }

  PillTone _toneForStatus(String status) {
    return switch (status) {
      'running' || 'queued' => PillTone.info,
      'done' => PillTone.success,
      'error' || 'busy' => PillTone.error,
      _ => PillTone.neutral,
    };
  }
}
