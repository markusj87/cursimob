import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';

/// Loads completed agent runs into chat history turns via a single API call.
Future<List<ChatTurn>> loadChatHistoryTurns(
  ChatRepository chatRepo,
  String agentId,
) async {
  final historyResult = await chatRepo.fetchAgentHistory(agentId);
  if (historyResult.isErr) {
    return [];
  }

  return (historyResult.valueOrNull ?? [])
      .map(
        (item) => ChatTurn(
          userPrompt: item.userPrompt,
          assistantText: item.assistantText,
          toolCalls: item.toolCalls
              .map(
                (call) => ChatToolCall(
                  id: call.id,
                  name: call.name,
                  summary: call.summary,
                  status: call.status,
                ),
              )
              .toList(growable: false),
          thinkingText: item.thinkingText,
          thinkingDurationMs: item.thinkingDurationMs,
        ),
      )
      .toList(growable: false);
}
