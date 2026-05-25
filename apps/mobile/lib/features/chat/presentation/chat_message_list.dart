import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/empty_state.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/presentation/chat_activity_panel.dart';
import 'package:cursimob/features/chat/presentation/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    this.turns = const [],
    required this.userPrompt,
    required this.assistantText,
    required this.toolCalls,
    this.thinkingText = '',
    this.thinkingCompleted = false,
    this.thinkingDurationMs,
    this.activityExpanded = true,
  });

  final List<ChatTurn> turns;
  final String? userPrompt;
  final String assistantText;
  final List<ChatToolCall> toolCalls;
  final String thinkingText;
  final bool thinkingCompleted;
  final int? thinkingDurationMs;
  final bool activityExpanded;

  @override
  Widget build(BuildContext context) {
    final hasCurrent = (userPrompt != null && userPrompt!.isNotEmpty) ||
        assistantText.isNotEmpty ||
        toolCalls.isNotEmpty ||
        thinkingText.isNotEmpty;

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
            if (turn.hasActivity)
              ChatActivityPanel(
                thinkingText: turn.thinkingText,
                thinkingCompleted: true,
                thinkingDurationMs: turn.thinkingDurationMs,
                toolCalls: turn.toolCalls,
                expanded: false,
              ),
            if (turn.assistantText.isNotEmpty)
              _AssistantBubble(text: turn.assistantText),
            const SizedBox(height: AppTokens.spacingMd),
          ],
          if (userPrompt != null && userPrompt!.isNotEmpty)
            _UserBubble(text: userPrompt!),
          if (thinkingText.isNotEmpty ||
              toolCalls.isNotEmpty ||
              !thinkingCompleted)
            ChatActivityPanel(
              thinkingText: thinkingText,
              thinkingCompleted: thinkingCompleted,
              thinkingDurationMs: thinkingDurationMs,
              toolCalls: toolCalls,
              expanded: activityExpanded,
            ),
          if (assistantText.isNotEmpty) _AssistantBubble(text: assistantText),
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
        child: MarkdownBody(
          data: text,
          selectable: true,
          shrinkWrap: true,
          styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
            p: theme.textTheme.bodyLarge,
            h1: theme.textTheme.titleLarge,
            h2: theme.textTheme.titleMedium,
            h3: theme.textTheme.titleSmall,
            code: theme.textTheme.bodyMedium?.copyWith(
              fontFamily: AppTokens.fontFamilyMono,
            ),
          ),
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
