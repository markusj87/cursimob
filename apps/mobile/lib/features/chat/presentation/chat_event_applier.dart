import 'package:cursimob/features/chat/domain/chat_run_content.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';

/// Applies a streamed [RunEvent] onto [ChatState].
ChatState applyRunEvent(ChatState state, RunEvent event) {
  var next = state;

  event.when(
    status: (state_, mode) {
      next = next.copyWith(status: state_, mode: mode ?? next.mode);
      if (state_ == 'done' || state_ == 'error') {
        next = next.copyWith(isBusy: false, thinkingCompleted: true);
      }
    },
    message: (_, __) {},
    thinking: (_, __, ___) {},
    toolCall: (_, __, ___, ____) {},
    fileDiff: (path, patch) {
      next = next.copyWith(diffs: [...next.diffs, (path, patch)]);
    },
    plan: (markdown) {
      next = next.copyWith(planMarkdown: markdown);
    },
    pullRequest: (number, url, branch) {
      next = next.copyWith(prNumber: number, prUrl: url, prBranch: branch);
    },
    usage: (tokensIn, tokensOut, _, __) {
      next = next.copyWith(tokensIn: tokensIn, tokensOut: tokensOut);
    },
    error: (code, message, retryable, _, helpUrl) {
      next = next.copyWith(
        isBusy: false,
        status: 'error',
        errorCode: code,
        errorMessage: message,
        errorRetryable: retryable || code == 'agent_not_found',
        errorHelpUrl: helpUrl,
        thinkingCompleted: true,
      );
    },
  );

  final content = ChatRunContent(
    assistantText: next.assistantText,
    toolCalls: next.toolCalls,
    thinkingText: next.thinkingText,
    thinkingDurationMs: next.thinkingDurationMs,
    thinkingCompleted: next.thinkingCompleted,
  ).applyEvent(event);

  return next.copyWith(
    assistantText: content.assistantText,
    toolCalls: content.toolCalls,
    thinkingText: content.thinkingText,
    thinkingDurationMs: content.thinkingDurationMs,
    thinkingCompleted: content.thinkingCompleted,
  );
}
