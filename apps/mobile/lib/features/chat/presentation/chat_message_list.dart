import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.userPrompt,
    required this.assistantText,
    required this.toolCalls,
  });

  final String? userPrompt;
  final String assistantText;
  final List<String> toolCalls;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (userPrompt == null && assistantText.isEmpty && toolCalls.isEmpty) {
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
          if (userPrompt != null && userPrompt!.isNotEmpty)
            Align(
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
                child: SelectableText(
                  userPrompt!,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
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
