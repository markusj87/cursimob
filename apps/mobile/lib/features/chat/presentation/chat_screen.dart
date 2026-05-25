import 'package:cursimob/app/connectivity_provider.dart';
import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/chat_run_content.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_composer.dart';
import 'package:cursimob/features/chat/presentation/chat_message_list.dart';
import 'package:cursimob/features/chat/presentation/model_param_display.dart';
import 'package:cursimob/features/chat/presentation/model_picker_sheet.dart';
import 'package:cursimob/features/chat/presentation/status_badges.dart';
import 'package:cursimob/features/plan_diff/presentation/plan_diff_sheet.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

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

class ChatController extends StateNotifier<ChatState> {
  ChatController({
    required this.agentId,
    required ChatRepository chatRepo,
    required AgentsRepository agentsRepo,
    required AuthRepository authRepo,
    required TokenStorage tokenStorage,
    WsClient? wsClient,
  })  : _chatRepo = chatRepo,
        _agentsRepo = agentsRepo,
        _authRepo = authRepo,
        _tokenStorage = tokenStorage,
        _wsClient = wsClient ?? WsClient(),
        super(const ChatState()) {
    _init();
  }

  final String agentId;
  final ChatRepository _chatRepo;
  final AgentsRepository _agentsRepo;
  final AuthRepository _authRepo;
  final TokenStorage _tokenStorage;
  final WsClient _wsClient;
  int _streamGeneration = 0;

  Future<void> _init() async {
    await Future.wait([
      _loadModels(),
      _loadAgentDefaults(),
      _hydrateHistory(),
    ]);
  }

  Future<void> _loadModels() async {
    final result = await _chatRepo.listModels();
    if (result.isErr) {
      state = state.copyWith(
        errorMessage: result.errorOrNull?.message,
      );
      return;
    }
    state = state.copyWith(models: result.valueOrNull ?? []);
  }

  Future<void> _loadAgentDefaults() async {
    final result = await _agentsRepo.getAgent(agentId);
    if (result.isErr) return;
    final agent = result.valueOrNull;
    if (agent == null) return;
    final defaultModel = agent.defaultModel.isNotEmpty
        ? agent.defaultModel
        : null;
    state = state.copyWith(
      selectedModelId: defaultModel,
      selectedParams: agent.defaultParams,
      mode: ComposerInteractionMode.fromApi(agent.defaultMode).apiValue,
      repoUrl: agent.repoUrl,
      baseBranch: agent.baseBranch,
    );
  }

  void setInteractionMode(ComposerInteractionMode mode) {
    state = state.copyWith(mode: mode.apiValue);
  }

  void setSelectedSkills(List<ComposerSkill> skills) {
    state = state.copyWith(selectedSkills: skills);
  }

  void removePendingImage(int index) {
    final images = [...state.pendingImages]..removeAt(index);
    state = state.copyWith(pendingImages: images);
  }

  Future<void> pickImages() async {
    if (state.isBusy) return;
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 85);
    if (files.isEmpty) return;
    final next = [...state.pendingImages];
    for (final file in files) {
      if (next.length >= 4) break;
      final bytes = await file.readAsBytes();
      next.add(
        ComposerImageAttachment(
          bytes: bytes,
          mimeType: _mimeTypeForPath(file.path),
          fileName: file.name,
        ),
      );
    }
    state = state.copyWith(pendingImages: next);
  }

  String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  Future<void> sendPayload(
    ChatSendPayload payload, {
    bool repairIfMissing = false,
  }) async {
    await send(
      payload.prompt,
      mode: payload.mode,
      images: payload.images,
      skills: payload.skills,
      repairIfMissing: repairIfMissing,
    );
  }

  Future<void> send(
    String prompt, {
    ComposerInteractionMode? mode,
    List<ComposerImageAttachment> images = const [],
    List<ComposerSkill> skills = const [],
    bool repairIfMissing = false,
  }) async {
    if (state.isBusy) return;
    _commitCurrentTurnIfNeeded();

    final needsRepair = repairIfMissing || state.errorCode == 'agent_not_found';

    final interactionMode =
        mode ?? ComposerInteractionMode.fromApi(state.mode);
    final runInput = ChatSendPayload(
      prompt: prompt,
      mode: interactionMode,
      images: images,
      skills: skills,
    ).runInputJson();

    state = state.copyWith(
      isBusy: true,
      status: 'queued',
      userPrompt: prompt,
      assistantText: '',
      toolCalls: const [],
      thinkingText: '',
      thinkingDurationMs: null,
      thinkingCompleted: false,
      diffs: const [],
      planMarkdown: null,
      prNumber: null,
      prUrl: null,
      prBranch: null,
      errorMessage: null,
      errorCode: null,
      errorRetryable: false,
      errorHelpUrl: null,
      streamDisconnected: false,
      mode: interactionMode.apiValue,
      pendingImages: const [],
      selectedSkills: const [],
    );

    if (needsRepair && !await _repairCloudAgent()) {
      return;
    }

    final idempotencyKey = DateTime.now().millisecondsSinceEpoch.toString();
    final result = await _chatRepo.startRun(
      agentId: agentId,
      prompt: prompt,
      model: state.selectedModelId,
      params: state.selectedParams,
      mode: interactionMode.apiValue,
      runInput: runInput,
      idempotencyKey: idempotencyKey,
    );
    if (result.isErr) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: result.errorOrNull?.message,
        status: result.errorOrNull?.code == 'agent_busy' ? 'busy' : 'error',
      );
      return;
    }
    final runId = result.valueOrNull!;
    state = state.copyWith(runId: runId, status: 'running', lastSeq: 0);
    await _connectStream(runId);
  }

  Future<void> _hydrateHistory() async {
    final runsResult = await _chatRepo.listAgentRuns(agentId);
    if (runsResult.isErr) {
      state = state.copyWith(errorMessage: runsResult.errorOrNull?.message);
      return;
    }
    final runs = runsResult.valueOrNull ?? [];
    final completed = runs
        .where((run) => run.status == 'done' || run.status == 'error')
        .toList()
        .reversed
        .toList();

    final turns = <ChatTurn>[];
    for (final run in completed) {
      final detail = await _chatRepo.getRun(run.id);
      final events = await _chatRepo.fetchEvents(runId: run.id);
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

    if (turns.isNotEmpty) {
      state = state.copyWith(turns: turns);
    }
  }

  Future<void> retryPrompt() async {
    final prompt = state.userPrompt;
    if (prompt == null || prompt.isEmpty || state.isBusy) return;
    await send(prompt, repairIfMissing: true);
  }

  Future<bool> _repairCloudAgent() async {
    final repaired = await _agentsRepo.repairAgent(agentId);
    if (repaired.isOk) {
      return true;
    }
    final error = repaired.errorOrNull;
    state = state.copyWith(
      isBusy: false,
      status: 'error',
      errorCode: error?.code,
      errorMessage: error?.message,
      errorRetryable: error?.code == 'agent_not_found',
    );
    return false;
  }

  void _commitCurrentTurnIfNeeded() {
    final prompt = state.userPrompt;
    if (prompt == null || prompt.isEmpty) return;
    if (state.assistantText.isEmpty &&
        state.toolCalls.isEmpty &&
        state.thinkingText.isEmpty &&
        state.status != 'done' &&
        state.status != 'error') {
      return;
    }
    state = state.copyWith(
      turns: [
        ...state.turns,
        ChatTurn(
          userPrompt: prompt,
          assistantText: state.assistantText,
          toolCalls: state.toolCalls,
          thinkingText: state.thinkingText,
          thinkingDurationMs: state.thinkingDurationMs,
        ),
      ],
    );
  }

  ChatRunContent get _runContent => ChatRunContent(
        assistantText: state.assistantText,
        toolCalls: state.toolCalls,
        thinkingText: state.thinkingText,
        thinkingDurationMs: state.thinkingDurationMs,
        thinkingCompleted: state.thinkingCompleted,
      );

  void _applyRunContent(ChatRunContent content) {
    state = state.copyWith(
      assistantText: content.assistantText,
      toolCalls: content.toolCalls,
      thinkingText: content.thinkingText,
      thinkingDurationMs: content.thinkingDurationMs,
      thinkingCompleted: content.thinkingCompleted,
    );
  }

  Future<String?> _ensureAccessToken() async {
    var token = await _tokenStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      return token;
    }
    final refreshed = await _authRepo.refreshSession();
    if (refreshed.isErr) {
      return null;
    }
    token = await _tokenStorage.readAccessToken();
    return token;
  }

  Future<void> _connectStream(String runId) async {
    final generation = ++_streamGeneration;
    _wsClient.disconnect();

    final replay = await _chatRepo.fetchEvents(
      runId: runId,
      afterSeq: state.lastSeq,
    );
    if (generation != _streamGeneration) return;
    if (replay.isErr) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: replay.errorOrNull?.message,
        status: 'error',
      );
      return;
    }
    for (final envelope in replay.valueOrNull!) {
      state = state.copyWith(lastSeq: envelope.seq);
      _applyEvent(envelope.event);
    }

    if (generation != _streamGeneration) return;

    if (state.status == 'done' || state.status == 'error') {
      state = state.copyWith(isBusy: false, streamDisconnected: false);
      return;
    }

    final token = await _ensureAccessToken();
    if (generation != _streamGeneration) return;
    if (token == null) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Session expired. Please log in again.',
        status: 'error',
        errorRetryable: false,
      );
      return;
    }

    _wsClient.connect(
      runId: runId,
      accessToken: token,
      afterSeq: state.lastSeq,
    );

    try {
      await for (final frame in _wsClient.messages) {
        if (generation != _streamGeneration) break;
        if (frame['type'] == '_reconnecting') {
          final freshToken = await _ensureAccessToken();
          if (freshToken != null) {
            _wsClient.updateAccessToken(freshToken);
          }
          state = state.copyWith(
            streamReconnecting: true,
            streamDisconnected: false,
            errorMessage: null,
            errorCode: null,
          );
          continue;
        }
        if (frame['type'] == '_closed') {
          state = state.copyWith(
            isBusy: false,
            streamDisconnected: true,
            streamReconnecting: false,
            errorMessage: null,
            errorCode: null,
          );
          break;
        }
        if (frame.containsKey('error')) {
          state = state.copyWith(
            isBusy: false,
            status: 'error',
            errorMessage: frame['error'] as String? ?? 'Stream unauthorized',
            streamReconnecting: false,
            streamDisconnected: false,
          );
          break;
        }
        state = state.copyWith(
          streamReconnecting: false,
          streamDisconnected: false,
        );
        _handleFrame(frame);
      }
    } on Object {
      if (generation != _streamGeneration) return;
      state = state.copyWith(
        isBusy: false,
        streamDisconnected: true,
        streamReconnecting: false,
        errorMessage: null,
        errorCode: null,
      );
    }
  }

  Future<void> retryStream() async {
    final runId = state.runId;
    if (runId == null) return;

    _wsClient.disconnect();
    state = state.copyWith(
      streamDisconnected: false,
      streamReconnecting: false,
      errorMessage: null,
      errorCode: null,
    );

    final run = await _chatRepo.getRun(runId);
    if (run.isOk) {
      final status = run.valueOrNull?.status;
      if (status == 'done' || status == 'error') {
        state = state.copyWith(isBusy: false, status: status);
        return;
      }
    }

    state = state.copyWith(isBusy: true, status: 'running');
    await _connectStream(runId);
  }

  void _handleFrame(Map<String, dynamic> frame) {
    if (frame.containsKey('seq')) {
      final seq = frame['seq'] as int;
      final eventJson = frame['event'] as Map<String, dynamic>;
      final event = RunEvent.fromJson(eventJson);
      state = state.copyWith(lastSeq: seq);
      _applyEvent(event);
      return;
    }
    if (frame.containsKey('event')) {
      final event = RunEvent.fromJson(frame['event'] as Map<String, dynamic>);
      _applyEvent(event);
    }
  }

  void _applyEvent(RunEvent event) {
    event.when(
      status: (state_, mode) {
        var next = state.copyWith(status: state_, mode: mode ?? state.mode);
        if (state_ == 'done' || state_ == 'error') {
          next = next.copyWith(isBusy: false, thinkingCompleted: true);
        }
        state = next;
      },
      message: (_, __) {},
      thinking: (_, __, ___) {},
      toolCall: (_, __, ___, ____) {},
      fileDiff: (path, patch) {
        state = state.copyWith(
          diffs: [...state.diffs, (path, patch)],
        );
      },
      plan: (markdown) {
        state = state.copyWith(planMarkdown: markdown);
      },
      pullRequest: (number, url, branch) {
        state = state.copyWith(
          prNumber: number,
          prUrl: url,
          prBranch: branch,
        );
      },
      usage: (tokensIn, tokensOut, _, __) {
        state = state.copyWith(
          tokensIn: tokensIn,
          tokensOut: tokensOut,
        );
      },
      error: (code, message, retryable, _, helpUrl) {
        state = state.copyWith(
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

    _applyRunContent(_runContent.applyEvent(event));
  }

  Future<void> stop() async {
    final runId = state.runId;
    if (runId == null) return;
    final result = await _chatRepo.cancelRun(runId);
    _wsClient.disconnect();
    if (result.isErr) {
      state = state.copyWith(
        errorMessage: result.errorOrNull?.message,
        status: 'error',
        isBusy: false,
      );
      return;
    }
    state = state.copyWith(isBusy: false, status: 'done');
  }

  void selectModel(String? modelId) {
    state = state.copyWith(selectedModelId: modelId, selectedParams: const []);
  }

  void selectModelWithParams(
    String? modelId,
    List<ModelParameterValue> params,
  ) {
    state = state.copyWith(
      selectedModelId: modelId,
      selectedParams: List.unmodifiable(params),
    );
  }

  void applyTestEvent(RunEvent event) => _applyEvent(event);

  @override
  void dispose() {
    _streamGeneration += 1;
    _wsClient.dispose();
    super.dispose();
  }
}

const _unset = Object();

class ChatState {
  const ChatState({
    this.runId,
    this.status = 'idle',
    this.mode,
    this.isBusy = false,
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
    List<ChatTurn>? turns,
    String? userPrompt,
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
      turns: turns ?? this.turns,
      userPrompt: userPrompt ?? this.userPrompt,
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

ModelItem? _modelForId(List<ModelItem> models, String? id) {
  if (id == null) return null;
  for (final model in models) {
    if (model.id == id) return model;
  }
  return null;
}

final chatControllerProvider =
    StateNotifierProvider.family<ChatController, ChatState, String>(
  (ref, agentId) {
    return ChatController(
      agentId: agentId,
      chatRepo: ref.watch(chatRepositoryProvider),
      agentsRepo: ref.watch(agentsRepositoryProvider),
      authRepo: ref.watch(authRepositoryProvider),
      tokenStorage: ref.watch(tokenStorageProvider),
    );
  },
);

class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.agentId});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(chatControllerProvider(agentId));
    final controller = ref.read(chatControllerProvider(agentId).notifier);
    final online = ref.watch(connectivityOnlineProvider).valueOrNull ?? true;
    final selectedModel = _modelForId(state.models, state.selectedModelId);
    final modelParamLabels = modelParamDisplayLabels(
      selectedModel,
      state.selectedParams,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              Navigator.of(context).canPop() ? Navigator.pop(context) : null,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.chat, style: Theme.of(context).textTheme.titleMedium),
            if (state.repoUrl != null && state.baseBranch != null)
              Text(
                '${repoNameFromUrl(state.repoUrl!)} · ${state.baseBranch!}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ChatModelSubtitle(
              modelName: selectedModel?.displayName ?? l10n.modelAuto,
              paramLabels: modelParamLabels,
            ),
          ],
        ),
        actions: [
          if (state.planMarkdown != null ||
              state.diffs.isNotEmpty ||
              state.prUrl != null)
            IconButton(
              icon: const Icon(Icons.article_outlined),
              tooltip: l10n.plan,
              onPressed: () => showPlanDiffSheet(context, state),
            ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: l10n.modelPicker,
            onPressed: () => showModelPickerSheet(
              context,
              models: state.models,
              selectedId: state.selectedModelId,
              selectedParams: state.selectedParams,
              onSelected: controller.selectModelWithParams,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spacingLg,
              AppTokens.spacingSm,
              AppTokens.spacingLg,
              AppTokens.spacingSm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ChatStatusBadges(
                status: state.status,
                mode: state.mode,
                tokensIn: state.tokensIn,
                tokensOut: state.tokensOut,
              ),
            ),
          ),
          if (!online)
            _ChatInlineBanner(
              leading: const Icon(Icons.cloud_off),
              content: Text(l10n.errorNetwork),
            ),
          if (state.status == 'busy')
            _ChatInlineBanner(
              leading: const Icon(Icons.hourglass_top),
              content: Text(l10n.agentBusy),
            ),
          if (state.streamReconnecting)
            _ChatInlineBanner(
              leading: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              content: Text(l10n.streamReconnecting),
            ),
          if (state.streamDisconnected)
            _ChatInlineBanner(
              leading: const Icon(Icons.wifi_off),
              content: Text(l10n.streamDisconnected),
              actions: [
                TextButton(
                  onPressed: controller.retryStream,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          if (state.errorMessage != null && !state.streamDisconnected)
            _ChatInlineBanner(
              leading: Icon(
                Icons.error_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              content: Text(
                state.errorCode == 'agent_not_found'
                    ? l10n.errorAgentNotFound
                    : state.errorMessage!,
              ),
              actions: [
                if (state.errorHelpUrl != null)
                  TextButton(
                    onPressed: () async {
                      final uri = Uri.tryParse(state.errorHelpUrl!);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    child: Text(l10n.learnMore),
                  ),
                if (state.errorRetryable)
                  TextButton(
                    onPressed: controller.retryPrompt,
                    child: Text(l10n.retry),
                  ),
              ],
            ),
          Expanded(
            child: ChatMessageList(
              turns: state.turns,
              userPrompt: state.userPrompt,
              assistantText: state.assistantText,
              toolCalls: state.toolCalls,
              thinkingText: state.thinkingText,
              thinkingCompleted: state.thinkingCompleted,
              thinkingDurationMs: state.thinkingDurationMs,
              activityExpanded: state.isBusy,
            ),
          ),
          ChatComposer(
            enabled: !state.isBusy,
            isBusy: state.isBusy,
            mode: ComposerInteractionMode.fromApi(state.mode),
            images: state.pendingImages,
            selectedSkills: state.selectedSkills,
            onModeSelected: controller.setInteractionMode,
            onPickImages: controller.pickImages,
            onRemoveImage: controller.removePendingImage,
            onSkillsChanged: controller.setSelectedSkills,
            onSend: controller.sendPayload,
            onStop: controller.stop,
          ),
        ],
      ),
    );
  }
}

class _ChatInlineBanner extends StatelessWidget {
  const _ChatInlineBanner({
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
