import 'package:freezed_annotation/freezed_annotation.dart';

part 'run_event.freezed.dart';
part 'run_event.g.dart';

@Freezed(unionKey: 'type')
sealed class RunEvent with _$RunEvent {
  @FreezedUnionValue('status')
  const factory RunEvent.status({required String state, String? mode}) =
      StatusRunEvent;

  @FreezedUnionValue('message')
  const factory RunEvent.message({
    required String role,
    required String deltaText,
  }) = MessageRunEvent;

  @FreezedUnionValue('thinking')
  const factory RunEvent.thinking({
    String? deltaText,
    bool? completed,
    int? durationMs,
  }) = ThinkingRunEvent;

  @FreezedUnionValue('tool_call')
  const factory RunEvent.toolCall({
    required String name,
    required String summary,
    String? callId,
    String? status,
  }) = ToolCallRunEvent;

  @FreezedUnionValue('file_diff')
  const factory RunEvent.fileDiff({
    required String path,
    required String patch,
  }) = FileDiffRunEvent;

  @FreezedUnionValue('plan')
  const factory RunEvent.plan({required String markdown}) = PlanRunEvent;

  @FreezedUnionValue('pull_request')
  const factory RunEvent.pullRequest({
    required int number,
    required String url,
    required String branch,
  }) = PullRequestRunEvent;

  @FreezedUnionValue('usage')
  const factory RunEvent.usage({
    int? tokensIn,
    int? tokensOut,
    int? cacheReadTokens,
    int? cacheWriteTokens,
  }) = UsageRunEvent;

  @FreezedUnionValue('error')
  const factory RunEvent.error({
    required String code,
    required String message,
    required bool retryable,
    String? provider,
    String? helpUrl,
  }) = ErrorRunEvent;

  factory RunEvent.fromJson(Map<String, dynamic> json) =>
      _$RunEventFromJson(json);
}

@freezed
abstract class RunEventEnvelope with _$RunEventEnvelope {
  const factory RunEventEnvelope({required int seq, required RunEvent event}) =
      _RunEventEnvelope;

  factory RunEventEnvelope.fromJson(Map<String, dynamic> json) =>
      _$RunEventEnvelopeFromJson(json);
}

class AgentRunSummary {
  const AgentRunSummary({
    required this.id,
    required this.status,
    required this.createdAt,
  });

  factory AgentRunSummary.fromJson(Map<String, dynamic> json) {
    return AgentRunSummary(
      id: json['id'] as String,
      status: json['status'] as String,
      createdAt: json['createdAt'] == null
          ? DateTime.fromMillisecondsSinceEpoch(0)
          : DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String status;
  final DateTime createdAt;
}

class RunDetail {
  const RunDetail({
    required this.id,
    required this.status,
    required this.prompt,
  });

  factory RunDetail.fromJson(Map<String, dynamic> json) {
    return RunDetail(
      id: json['id'] as String,
      status: json['status'] as String,
      prompt: json['prompt'] as String? ?? '',
    );
  }

  final String id;
  final String status;
  final String prompt;
}

@freezed
abstract class Agent with _$Agent {
  const factory Agent({
    required String id,
    required String title,
    required String repoUrl,
    required String baseBranch,
    required String defaultModel,
    required String defaultMode,
    required DateTime createdAt,
    @Default([]) List<ModelParameterValue> defaultParams,
    String? cursorAgentId,
    DateTime? archivedAt,
  }) = _Agent;

  factory Agent.fromJson(Map<String, dynamic> json) => _$AgentFromJson(json);
}

@freezed
abstract class ModelParameterValue with _$ModelParameterValue {
  const factory ModelParameterValue({
    required String value,
    String? id,
    String? displayName,
  }) = _ModelParameterValue;

  factory ModelParameterValue.fromJson(Map<String, dynamic> json) =>
      _$ModelParameterValueFromJson(json);
}

@freezed
abstract class ModelParameterDefinition with _$ModelParameterDefinition {
  const factory ModelParameterDefinition({
    required String id,
    String? displayName,
    @Default([]) List<ModelParameterValue> values,
  }) = _ModelParameterDefinition;

  factory ModelParameterDefinition.fromJson(Map<String, dynamic> json) =>
      _$ModelParameterDefinitionFromJson(json);
}

@freezed
abstract class ModelItem with _$ModelItem {
  const factory ModelItem({
    required String id,
    required String displayName,
    String? description,
    @Default([]) List<ModelParameterDefinition> parameters,
  }) = _ModelItem;

  factory ModelItem.fromJson(Map<String, dynamic> json) =>
      _$ModelItemFromJson(json);
}
