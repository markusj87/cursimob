// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatusRunEvent _$StatusRunEventFromJson(Map<String, dynamic> json) =>
    StatusRunEvent(
      state: json['state'] as String,
      mode: json['mode'] as String?,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$StatusRunEventToJson(StatusRunEvent instance) =>
    <String, dynamic>{
      'state': instance.state,
      'mode': instance.mode,
      'type': instance.$type,
    };

MessageRunEvent _$MessageRunEventFromJson(Map<String, dynamic> json) =>
    MessageRunEvent(
      role: json['role'] as String,
      deltaText: json['deltaText'] as String,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$MessageRunEventToJson(MessageRunEvent instance) =>
    <String, dynamic>{
      'role': instance.role,
      'deltaText': instance.deltaText,
      'type': instance.$type,
    };

ThinkingRunEvent _$ThinkingRunEventFromJson(Map<String, dynamic> json) =>
    ThinkingRunEvent(
      deltaText: json['deltaText'] as String?,
      completed: json['completed'] as bool?,
      durationMs: (json['durationMs'] as num?)?.toInt(),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$ThinkingRunEventToJson(ThinkingRunEvent instance) =>
    <String, dynamic>{
      'deltaText': instance.deltaText,
      'completed': instance.completed,
      'durationMs': instance.durationMs,
      'type': instance.$type,
    };

ToolCallRunEvent _$ToolCallRunEventFromJson(Map<String, dynamic> json) =>
    ToolCallRunEvent(
      name: json['name'] as String,
      summary: json['summary'] as String,
      callId: json['callId'] as String?,
      status: json['status'] as String?,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$ToolCallRunEventToJson(ToolCallRunEvent instance) =>
    <String, dynamic>{
      'name': instance.name,
      'summary': instance.summary,
      'callId': instance.callId,
      'status': instance.status,
      'type': instance.$type,
    };

FileDiffRunEvent _$FileDiffRunEventFromJson(Map<String, dynamic> json) =>
    FileDiffRunEvent(
      path: json['path'] as String,
      patch: json['patch'] as String,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$FileDiffRunEventToJson(FileDiffRunEvent instance) =>
    <String, dynamic>{
      'path': instance.path,
      'patch': instance.patch,
      'type': instance.$type,
    };

PlanRunEvent _$PlanRunEventFromJson(Map<String, dynamic> json) => PlanRunEvent(
  markdown: json['markdown'] as String,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$PlanRunEventToJson(PlanRunEvent instance) =>
    <String, dynamic>{'markdown': instance.markdown, 'type': instance.$type};

PullRequestRunEvent _$PullRequestRunEventFromJson(Map<String, dynamic> json) =>
    PullRequestRunEvent(
      number: (json['number'] as num).toInt(),
      url: json['url'] as String,
      branch: json['branch'] as String,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$PullRequestRunEventToJson(
  PullRequestRunEvent instance,
) => <String, dynamic>{
  'number': instance.number,
  'url': instance.url,
  'branch': instance.branch,
  'type': instance.$type,
};

UsageRunEvent _$UsageRunEventFromJson(Map<String, dynamic> json) =>
    UsageRunEvent(
      tokensIn: (json['tokensIn'] as num?)?.toInt(),
      tokensOut: (json['tokensOut'] as num?)?.toInt(),
      cacheReadTokens: (json['cacheReadTokens'] as num?)?.toInt(),
      cacheWriteTokens: (json['cacheWriteTokens'] as num?)?.toInt(),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$UsageRunEventToJson(UsageRunEvent instance) =>
    <String, dynamic>{
      'tokensIn': instance.tokensIn,
      'tokensOut': instance.tokensOut,
      'cacheReadTokens': instance.cacheReadTokens,
      'cacheWriteTokens': instance.cacheWriteTokens,
      'type': instance.$type,
    };

ErrorRunEvent _$ErrorRunEventFromJson(Map<String, dynamic> json) =>
    ErrorRunEvent(
      code: json['code'] as String,
      message: json['message'] as String,
      retryable: json['retryable'] as bool,
      provider: json['provider'] as String?,
      helpUrl: json['helpUrl'] as String?,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$ErrorRunEventToJson(ErrorRunEvent instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'retryable': instance.retryable,
      'provider': instance.provider,
      'helpUrl': instance.helpUrl,
      'type': instance.$type,
    };

_RunEventEnvelope _$RunEventEnvelopeFromJson(Map<String, dynamic> json) =>
    _RunEventEnvelope(
      seq: (json['seq'] as num).toInt(),
      event: RunEvent.fromJson(json['event'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RunEventEnvelopeToJson(_RunEventEnvelope instance) =>
    <String, dynamic>{'seq': instance.seq, 'event': instance.event};

_Agent _$AgentFromJson(Map<String, dynamic> json) => _Agent(
  id: json['id'] as String,
  title: json['title'] as String,
  repoUrl: json['repoUrl'] as String,
  baseBranch: json['baseBranch'] as String,
  defaultModel: json['defaultModel'] as String,
  defaultMode: json['defaultMode'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  defaultParams:
      (json['defaultParams'] as List<dynamic>?)
          ?.map((e) => ModelParameterValue.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  cursorAgentId: json['cursorAgentId'] as String?,
  archivedAt: json['archivedAt'] == null
      ? null
      : DateTime.parse(json['archivedAt'] as String),
);

Map<String, dynamic> _$AgentToJson(_Agent instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'repoUrl': instance.repoUrl,
  'baseBranch': instance.baseBranch,
  'defaultModel': instance.defaultModel,
  'defaultMode': instance.defaultMode,
  'createdAt': instance.createdAt.toIso8601String(),
  'defaultParams': instance.defaultParams,
  'cursorAgentId': instance.cursorAgentId,
  'archivedAt': instance.archivedAt?.toIso8601String(),
};

_ModelParameterValue _$ModelParameterValueFromJson(Map<String, dynamic> json) =>
    _ModelParameterValue(
      value: json['value'] as String,
      id: json['id'] as String?,
      displayName: json['displayName'] as String?,
    );

Map<String, dynamic> _$ModelParameterValueToJson(
  _ModelParameterValue instance,
) => <String, dynamic>{
  'value': instance.value,
  'id': instance.id,
  'displayName': instance.displayName,
};

_ModelParameterDefinition _$ModelParameterDefinitionFromJson(
  Map<String, dynamic> json,
) => _ModelParameterDefinition(
  id: json['id'] as String,
  displayName: json['displayName'] as String?,
  values:
      (json['values'] as List<dynamic>?)
          ?.map((e) => ModelParameterValue.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ModelParameterDefinitionToJson(
  _ModelParameterDefinition instance,
) => <String, dynamic>{
  'id': instance.id,
  'displayName': instance.displayName,
  'values': instance.values,
};

_ModelItem _$ModelItemFromJson(Map<String, dynamic> json) => _ModelItem(
  id: json['id'] as String,
  displayName: json['displayName'] as String,
  description: json['description'] as String?,
  parameters:
      (json['parameters'] as List<dynamic>?)
          ?.map(
            (e) => ModelParameterDefinition.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$ModelItemToJson(_ModelItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'displayName': instance.displayName,
      'description': instance.description,
      'parameters': instance.parameters,
    };
