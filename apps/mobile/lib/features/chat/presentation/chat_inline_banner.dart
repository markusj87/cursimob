import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

/// Inline status banner shown above the chat message list.
class ChatInlineBanner extends StatelessWidget {
  const ChatInlineBanner({
    super.key,
    required this.leading,
    required this.content,
    this.actions = const [],
  });

  final Widget leading;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingSm,
          AppTokens.spacingMd,
          AppTokens.spacingSm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leading,
            const SizedBox(width: AppTokens.spacingMd),
            Expanded(child: content),
            for (final action in actions) action,
          ],
        ),
      ),
    );
  }
}
