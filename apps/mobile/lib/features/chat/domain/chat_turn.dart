import 'package:cursimob/features/chat/domain/chat_tool_call.dart';

/// One completed user prompt + agent activity/response in chat history.
class ChatTurn {
  const ChatTurn({
    required this.userPrompt,
    this.assistantText = '',
    this.toolCalls = const [],
    this.thinkingText = '',
    this.thinkingDurationMs,
  });

  final String userPrompt;
  final String assistantText;
  final List<ChatToolCall> toolCalls;
  final String thinkingText;
  final int? thinkingDurationMs;

  bool get hasActivity => thinkingText.isNotEmpty || toolCalls.isNotEmpty;
}
