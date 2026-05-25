import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ChatActivityPanel extends StatelessWidget {
  const ChatActivityPanel({
    super.key,
    required this.thinkingText,
    required this.thinkingCompleted,
    required this.thinkingDurationMs,
    required this.toolCalls,
    this.expanded = true,
  });

  final String thinkingText;
  final bool thinkingCompleted;
  final int? thinkingDurationMs;
  final List<ChatToolCall> toolCalls;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    if (thinkingText.isEmpty && toolCalls.isEmpty && thinkingCompleted) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final completedTools =
        toolCalls.where((tool) => tool.isCompleted).length;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppTokens.spacingMd),
      decoration: BoxDecoration(
        color: ext.surfaceHigh,
        border: Border.all(color: ext.border),
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: expanded,
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spacingMd,
            vertical: AppTokens.spacingXs,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppTokens.spacingMd,
            0,
            AppTokens.spacingMd,
            AppTokens.spacingMd,
          ),
          leading: Icon(
            Icons.auto_awesome_outlined,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          title: Text(
            _headerLabel(l10n),
            style: theme.textTheme.labelLarge,
          ),
          subtitle: toolCalls.isNotEmpty
              ? Text(
                  l10n.chatActivitySteps(completedTools, toolCalls.length),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ext.textSecondary,
                  ),
                )
              : null,
          children: [
            if (thinkingText.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.chatThinking,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ext.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spacingXs),
              Text(
                thinkingText.trim(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ext.textSecondary,
                  height: 1.4,
                ),
              ),
              if (toolCalls.isNotEmpty)
                const SizedBox(height: AppTokens.spacingMd),
            ],
            for (final tool in toolCalls) _ToolRow(tool: tool),
          ],
        ),
      ),
    );
  }

  String _headerLabel(AppLocalizations l10n) {
    if (!thinkingCompleted && thinkingText.isEmpty && toolCalls.isNotEmpty) {
      return l10n.chatWorking;
    }
    if (thinkingDurationMs != null && thinkingDurationMs! > 0) {
      final seconds = (thinkingDurationMs! / 1000).ceil();
      return l10n.chatThoughtForSeconds(seconds);
    }
    if (thinkingCompleted) {
      return l10n.chatThoughtComplete;
    }
    return l10n.chatThinking;
  }
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({required this.tool});

  final ChatToolCall tool;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final icon = switch (tool.status) {
      'completed' => Icons.check_circle_outline_rounded,
      'error' => Icons.error_outline_rounded,
      _ => Icons.more_horiz_rounded,
    };
    final iconColor = switch (tool.status) {
      'completed' => theme.colorScheme.primary,
      'error' => theme.colorScheme.error,
      _ => ext.textMuted,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spacingSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tool.isRunning)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.primary,
              ),
            )
          else
            Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: AppTokens.spacingSm),
          Expanded(
            child: Text(
              tool.label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: AppTokens.fontFamilyMono,
                color: ext.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
