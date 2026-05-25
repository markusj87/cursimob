import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:flutter/material.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.assistantText,
    required this.toolCalls,
  });

  final String assistantText;
  final List<String> toolCalls;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (assistantText.isEmpty && toolCalls.isEmpty) {
      return Center(
        child: Text(
          context.l10n.composerHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppTokens.spacingLg),
      children: [
        if (assistantText.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTokens.spacingLg),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: SelectableText(
              assistantText,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ...toolCalls.map(
          (call) => Padding(
            padding: const EdgeInsets.only(top: AppTokens.spacingSm),
            child: Chip(
              avatar: const Icon(Icons.build, size: 16),
              label: Text(call, style: AppTokens.bodyMedium),
            ),
          ),
        ),
      ],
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
