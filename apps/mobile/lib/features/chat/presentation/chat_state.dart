import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/composer_skills.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';

const _unset = Object();

/// Riverpod state for an active agent chat session.
class ChatState {
  const ChatState({
    this.runId,
    this.status = 'idle',
    this.mode,
    this.isBusy = false,
    this.isInitializing = false,
    this.turns = const [],
    this.userPrompt,
    this.assistantText = '',
    this.toolCalls = const [],
    this.thinkingText = '',
    this.thinkingDurationMs,
    this.thinkingCompleted = false,
    this.diffs = const [],
    this.planMarkdown,
    this.prNumber,
    this.prUrl,
    this.prBranch,
    this.tokensIn,
    this.tokensOut,
    this.errorMessage,
    this.errorCode,
    this.errorRetryable = false,
    this.errorHelpUrl,
    this.models = const [],
    this.selectedModelId,
    this.selectedParams = const [],
    this.lastSeq = 0,
    this.streamDisconnected = false,
    this.streamReconnecting = false,
    this.pendingImages = const [],
    this.selectedSkills = const [],
    this.repoUrl,
    this.baseBranch,
  });

  final String? runId;
  final String status;
  final String? mode;
  final bool isBusy;
  final bool isInitializing;
  final List<ChatTurn> turns;
  final String? userPrompt;
  final String assistantText;
  final List<ChatToolCall> toolCalls;
  final String thinkingText;
  final int? thinkingDurationMs;
  final bool thinkingCompleted;
  final List<(String path, String patch)> diffs;
  final String? planMarkdown;
  final int? prNumber;
  final String? prUrl;
  final String? prBranch;
  final int? tokensIn;
  final int? tokensOut;
  final String? errorMessage;
  final String? errorCode;
  final bool errorRetryable;
  final String? errorHelpUrl;
  final List<ModelItem> models;
  final String? selectedModelId;
  final List<ModelParameterValue> selectedParams;
  final int lastSeq;
  final bool streamDisconnected;
  final bool streamReconnecting;
  final List<ComposerImageAttachment> pendingImages;
  final List<ComposerSkill> selectedSkills;
  final String? repoUrl;
  final String? baseBranch;

  ChatState copyWith({
    String? runId,
    String? status,
    String? mode,
    bool? isBusy,
    bool? isInitializing,
    List<ChatTurn>? turns,
    Object? userPrompt = _unset,
    String? assistantText,
    List<ChatToolCall>? toolCalls,
    String? thinkingText,
    Object? thinkingDurationMs = _unset,
    bool? thinkingCompleted,
    List<(String, String)>? diffs,
    String? planMarkdown,
    int? prNumber,
    String? prUrl,
    String? prBranch,
    int? tokensIn,
    int? tokensOut,
    String? errorMessage,
    Object? errorCode = _unset,
    bool? errorRetryable,
    Object? errorHelpUrl = _unset,
    List<ModelItem>? models,
    Object? selectedModelId = _unset,
    List<ModelParameterValue>? selectedParams,
    int? lastSeq,
    bool? streamDisconnected,
    bool? streamReconnecting,
    List<ComposerImageAttachment>? pendingImages,
    List<ComposerSkill>? selectedSkills,
    String? repoUrl,
    String? baseBranch,
  }) {
    return ChatState(
      runId: runId ?? this.runId,
      status: status ?? this.status,
      mode: mode ?? this.mode,
      isBusy: isBusy ?? this.isBusy,
      isInitializing: isInitializing ?? this.isInitializing,
      turns: turns ?? this.turns,
      userPrompt: identical(userPrompt, _unset)
          ? this.userPrompt
          : userPrompt as String?,
      assistantText: assistantText ?? this.assistantText,
      toolCalls: toolCalls ?? this.toolCalls,
      thinkingText: thinkingText ?? this.thinkingText,
      thinkingDurationMs: identical(thinkingDurationMs, _unset)
          ? this.thinkingDurationMs
          : thinkingDurationMs as int?,
      thinkingCompleted: thinkingCompleted ?? this.thinkingCompleted,
      diffs: diffs ?? this.diffs,
      planMarkdown: planMarkdown ?? this.planMarkdown,
      prNumber: prNumber ?? this.prNumber,
      prUrl: prUrl ?? this.prUrl,
      prBranch: prBranch ?? this.prBranch,
      tokensIn: tokensIn ?? this.tokensIn,
      tokensOut: tokensOut ?? this.tokensOut,
      errorMessage: errorMessage ?? this.errorMessage,
      errorCode: identical(errorCode, _unset)
          ? this.errorCode
          : errorCode as String?,
      errorRetryable: errorRetryable ?? this.errorRetryable,
      errorHelpUrl: identical(errorHelpUrl, _unset)
          ? this.errorHelpUrl
          : errorHelpUrl as String?,
      models: models ?? this.models,
      selectedModelId: identical(selectedModelId, _unset)
          ? this.selectedModelId
          : selectedModelId as String?,
      selectedParams: selectedParams ?? this.selectedParams,
      lastSeq: lastSeq ?? this.lastSeq,
      streamDisconnected: streamDisconnected ?? this.streamDisconnected,
      streamReconnecting: streamReconnecting ?? this.streamReconnecting,
      pendingImages: pendingImages ?? this.pendingImages,
      selectedSkills: selectedSkills ?? this.selectedSkills,
      repoUrl: repoUrl ?? this.repoUrl,
      baseBranch: baseBranch ?? this.baseBranch,
    );
  }
}
