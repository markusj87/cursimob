import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';

class ChatRunContent {
  const ChatRunContent({
    this.assistantText = '',
    this.toolCalls = const [],
    this.thinkingText = '',
    this.thinkingDurationMs,
    this.thinkingCompleted = false,
  });

  final String assistantText;
  final List<ChatToolCall> toolCalls;
  final String thinkingText;
  final int? thinkingDurationMs;
  final bool thinkingCompleted;

  bool get hasActivity =>
      thinkingText.isNotEmpty || toolCalls.isNotEmpty || !thinkingCompleted;

  ChatRunContent applyEvent(RunEvent event) {
    return event.when(
      status: (_, __) => this,
      message: (_, deltaText) => copyWith(
        assistantText: assistantText + deltaText,
      ),
      thinking: (deltaText, completed, durationMs) {
        if (completed ?? false) {
          return copyWith(
            thinkingCompleted: true,
            thinkingDurationMs: durationMs ?? thinkingDurationMs,
          );
        }
        if (deltaText == null || deltaText.isEmpty) {
          return this;
        }
        return copyWith(thinkingText: thinkingText + deltaText);
      },
      toolCall: (name, summary, callId, status) {
        final id = callId ?? '$name-${toolCalls.length}';
        final next = [...toolCalls];
        final item = ChatToolCall(
          id: id,
          name: name,
          summary: summary,
          status: status ?? 'running',
        );
        final index = next.indexWhere((entry) => entry.id == id);
        if (index >= 0) {
          next[index] = item;
        } else {
          next.add(item);
        }
        return copyWith(toolCalls: next);
      },
      fileDiff: (_, __) => this,
      plan: (_) => this,
      pullRequest: (_, __, ___) => this,
      usage: (_, __, ___, ____) => this,
      error: (_, __, ___, ____, _____) => this,
    );
  }

  ChatRunContent copyWith({
    String? assistantText,
    List<ChatToolCall>? toolCalls,
    String? thinkingText,
    int? thinkingDurationMs,
    bool? thinkingCompleted,
  }) {
    return ChatRunContent(
      assistantText: assistantText ?? this.assistantText,
      toolCalls: toolCalls ?? this.toolCalls,
      thinkingText: thinkingText ?? this.thinkingText,
      thinkingDurationMs: thinkingDurationMs ?? this.thinkingDurationMs,
      thinkingCompleted: thinkingCompleted ?? this.thinkingCompleted,
    );
  }

  static const empty = ChatRunContent();
}
