import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/empty_state.dart';
import 'package:cursimob/features/chat/presentation/chat_screen.dart';
import 'package:flutter/material.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    this.turns = const [],
    required this.userPrompt,
    required this.assistantText,
    required this.toolCalls,
  });

  final List<ChatTurn> turns;
  final String? userPrompt;
  final String assistantText;
  final List<String> toolCalls;

  @override
  Widget build(BuildContext context) {
    final hasCurrent = (userPrompt != null && userPrompt!.isNotEmpty) ||
        assistantText.isNotEmpty ||
        toolCalls.isNotEmpty;

    if (turns.isEmpty && !hasCurrent) {
      final l10n = context.l10n;
      return EmptyState(
        icon: Icons.bolt_rounded,
        title: l10n.chatEmptyTitle,
        description: l10n.chatEmptyBody,
      );
    }

    return Semantics(
      liveRegion: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingMd,
          AppTokens.spacingLg,
          AppTokens.spacingLg,
        ),
        children: [
          for (final turn in turns) ...[
            _UserBubble(text: turn.userPrompt),
            if (turn.assistantText.isNotEmpty)
              _AssistantBubble(text: turn.assistantText),
            ...turn.toolCalls.map(_ToolChip.new),
            const SizedBox(height: AppTokens.spacingMd),
          ],
          if (userPrompt != null && userPrompt!.isNotEmpty)
            _UserBubble(text: userPrompt!),
          if (assistantText.isNotEmpty) _AssistantBubble(text: assistantText),
          ...toolCalls.map(_ToolChip.new),
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: AppTokens.spacingMd),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
          vertical: AppTokens.spacingMd,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppTokens.radiusLg),
            topRight: Radius.circular(AppTokens.radiusLg),
            bottomLeft: Radius.circular(AppTokens.radiusLg),
            bottomRight: Radius.circular(AppTokens.radiusSm),
          ),
        ),
        child: SelectableText(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>();
    final surface = ext?.surfaceElevated ?? theme.colorScheme.surface;
    final border =
        ext?.border ?? theme.colorScheme.outlineVariant;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.9,
        ),
        margin: const EdgeInsets.only(bottom: AppTokens.spacingMd),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
          vertical: AppTokens.spacingMd,
        ),
        decoration: BoxDecoration(
          color: surface,
          border: Border.all(color: border),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppTokens.radiusLg),
            topRight: Radius.circular(AppTokens.radiusLg),
            bottomLeft: Radius.circular(AppTokens.radiusSm),
            bottomRight: Radius.circular(AppTokens.radiusLg),
          ),
        ),
        child: SelectableText(text, style: theme.textTheme.bodyLarge),
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>();
    final background = ext?.surfaceHigh ?? theme.colorScheme.surfaceContainerHigh;
    final border = ext?.border ?? theme.colorScheme.outlineVariant;
    final foreground =
        ext?.textSecondary ?? theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spacingSm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingMd,
          vertical: AppTokens.spacingSm,
        ),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.terminal_rounded, size: 14, color: foreground),
            const SizedBox(width: AppTokens.spacingSm),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: AppTokens.fontFamilyMono,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pure renderer for streamed assistant text — used in widget tests.
class ChatStreamBubble extends StatelessWidget {
  const ChatStreamBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'assistant-message',
      child: Text(text, key: const Key('chat-stream-text')),
    );
  }
}
