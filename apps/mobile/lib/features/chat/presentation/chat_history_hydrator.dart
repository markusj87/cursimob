import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/chat_run_content.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';

/// Loads completed agent runs into chat history turns.
Future<List<ChatTurn>> loadChatHistoryTurns(
  ChatRepository chatRepo,
  String agentId,
) async {
  final runsResult = await chatRepo.listAgentRuns(agentId);
  if (runsResult.isErr) {
    return [];
  }

  final runs = runsResult.valueOrNull ?? [];
  final completed = runs
      .where((run) => run.status == 'done' || run.status == 'error')
      .toList()
      .reversed
      .toList();

  final turns = <ChatTurn>[];
  for (final run in completed) {
    final detail = await chatRepo.getRun(run.id);
    final events = await chatRepo.fetchEvents(runId: run.id);
    if (detail.isErr || events.isErr) continue;

    var content = ChatRunContent.empty;
    for (final envelope in events.valueOrNull ?? const <RunEventEnvelope>[]) {
      content = content.applyEvent(envelope.event);
    }

    final prompt = detail.valueOrNull?.prompt ?? '';
    if (prompt.isNotEmpty) {
      turns.add(
        ChatTurn(
          userPrompt: prompt,
          assistantText: content.assistantText,
          toolCalls: List.unmodifiable(content.toolCalls),
          thinkingText: content.thinkingText,
          thinkingDurationMs: content.thinkingDurationMs,
        ),
      );
    }
  }

  return turns;
}
