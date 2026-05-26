import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';

class ChatRepository {
  ChatRepository({required DioClient client}) : _client = client;

  final DioClient _client;

  Future<Result<List<AgentRunSummary>>> listAgentRuns(String agentId) async {
    try {
      final items = await _client.getJson(
        '/agents/$agentId/runs',
        parser: (json) => (json['items'] as List<dynamic>)
            .map((e) => AgentRunSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      return ok(items);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<RunDetail>> getRun(String runId) async {
    try {
      final run = await _client.getJson(
        '/runs/$runId',
        parser: RunDetail.fromJson,
      );
      return ok(run);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<List<ModelItem>>> listModels() async {
    try {
      final models = await _client.getJson(
        '/me/models',
        parser: (json) => (json['items'] as List<dynamic>)
            .map((e) => ModelItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      return ok(models);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<String>> startRun({
    required String agentId,
    required String prompt,
    required String idempotencyKey,
    String? model,
    List<ModelParameterValue> params = const [],
    String? mode,
    Map<String, dynamic>? runInput,
  }) async {
    try {
      final run = await _client.postJson(
        '/agents/$agentId/runs',
        data: {
          'prompt': prompt,
          if (model != null) 'model': model,
          if (params.isNotEmpty)
            'params': params
                .map((param) => {'id': param.id, 'value': param.value})
                .toList(),
          if (mode != null) 'mode': mode,
          if (runInput != null) 'runInput': runInput,
        },
        headers: {'Idempotency-Key': idempotencyKey},
        parser: (json) => json['id'] as String,
      );
      return ok(run);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<void>> cancelRun(String runId) async {
    try {
      await _client.postEmpty('/runs/$runId/cancel');
      return ok(null);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<List<RunEventEnvelope>>> fetchEvents({
    required String runId,
    int afterSeq = 0,
  }) async {
    try {
      final events = await _client.getJson(
        '/runs/$runId/events',
        query: {'afterSeq': afterSeq},
        parser: (json) => (json['items'] as List<dynamic>)
            .map((e) => RunEventEnvelope.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      return ok(events);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<List<ChatHistoryTurn>>> fetchAgentHistory(String agentId) async {
    try {
      final items = await _client.getJson(
        '/agents/$agentId/history',
        parser: (json) => (json['items'] as List<dynamic>)
            .map((e) => ChatHistoryTurn.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      return ok(items);
    } on AppError catch (e) {
      return err(e);
    }
  }
}

class ChatHistoryToolCall {
  const ChatHistoryToolCall({
    required this.id,
    required this.name,
    required this.summary,
    required this.status,
  });

  factory ChatHistoryToolCall.fromJson(Map<String, dynamic> json) {
    return ChatHistoryToolCall(
      id: json['id'] as String,
      name: json['name'] as String,
      summary: json['summary'] as String? ?? '',
      status: json['status'] as String? ?? 'running',
    );
  }

  final String id;
  final String name;
  final String summary;
  final String status;
}

class ChatHistoryTurn {
  const ChatHistoryTurn({
    required this.userPrompt,
    required this.assistantText,
    required this.toolCalls,
    required this.thinkingText,
    this.thinkingDurationMs,
  });

  factory ChatHistoryTurn.fromJson(Map<String, dynamic> json) {
    return ChatHistoryTurn(
      userPrompt: json['userPrompt'] as String,
      assistantText: json['assistantText'] as String? ?? '',
      toolCalls: (json['toolCalls'] as List<dynamic>? ?? const [])
          .map((e) => ChatHistoryToolCall.fromJson(e as Map<String, dynamic>))
          .toList(),
      thinkingText: json['thinkingText'] as String? ?? '',
      thinkingDurationMs: json['thinkingDurationMs'] as int?,
    );
  }

  final String userPrompt;
  final String assistantText;
  final List<ChatHistoryToolCall> toolCalls;
  final String thinkingText;
  final int? thinkingDurationMs;
}
