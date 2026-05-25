import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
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
    final theme = Theme.of(context);
    final hasCurrent = (userPrompt != null && userPrompt!.isNotEmpty) ||
        assistantText.isNotEmpty ||
        toolCalls.isNotEmpty;

    if (turns.isEmpty && !hasCurrent) {
      return Center(
        child: Text(
          context.l10n.composerHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return Semantics(
      liveRegion: true,
      child: ListView(
        padding: const EdgeInsets.all(AppTokens.spacingLg),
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
          maxWidth: MediaQuery.sizeOf(context).width * 0.85,
        ),
        margin: const EdgeInsets.only(bottom: AppTokens.spacingMd),
        padding: const EdgeInsets.all(AppTokens.spacingLg),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
        child: SelectableText(text, style: theme.textTheme.bodyLarge),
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
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppTokens.spacingMd),
      padding: const EdgeInsets.all(AppTokens.spacingLg),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: SelectableText(text, style: theme.textTheme.bodyLarge),
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.spacingSm),
      child: Chip(
        avatar: const Icon(Icons.build, size: 16),
        label: Text(label, style: AppTokens.bodyMedium),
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
