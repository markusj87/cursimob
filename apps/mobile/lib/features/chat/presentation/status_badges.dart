import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/pill.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
    final formatter = NumberFormat.decimalPattern();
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
          Pill(
            label: _modeLabel(l10n, mode!),
            icon: _modeIcon(mode!),
            tone: PillTone.info,
          ),
        if (tokensIn != null)
          Pill(label: '↓ ${formatter.format(tokensIn)}', tone: PillTone.neutral),
        if (tokensOut != null)
          Pill(label: '↑ ${formatter.format(tokensOut)}', tone: PillTone.neutral),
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

  String _modeLabel(AppLocalizations l10n, String mode) {
    return switch (ComposerInteractionMode.fromApi(mode)) {
      ComposerInteractionMode.agent => l10n.composerModeAgent,
      ComposerInteractionMode.plan => l10n.composerModePlan,
      ComposerInteractionMode.ask => l10n.composerModeAsk,
      ComposerInteractionMode.debug => l10n.composerModeDebug,
    };
  }

  IconData _modeIcon(String mode) {
    return switch (ComposerInteractionMode.fromApi(mode)) {
      ComposerInteractionMode.agent => Icons.smart_toy_outlined,
      ComposerInteractionMode.plan => Icons.format_list_bulleted_rounded,
      ComposerInteractionMode.ask => Icons.help_outline_rounded,
      ComposerInteractionMode.debug => Icons.bug_report_outlined,
    };
  }
}
