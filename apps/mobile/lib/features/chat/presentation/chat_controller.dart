import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/composer_skills.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_active_run.dart';
import 'package:cursimob/features/chat/presentation/chat_composer.dart';
import 'package:cursimob/features/chat/presentation/chat_controller_streaming.dart';
import 'package:cursimob/features/chat/presentation/chat_history_hydrator.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

/// Orchestrates chat runs, history hydration, and live WebSocket streaming.
class ChatController extends StateNotifier<ChatState> with ChatControllerStreaming {
  ChatController({
    required this.agentId,
    required ChatRepository chatRepo,
    required AgentsRepository agentsRepo,
    required AuthRepository authRepo,
    required TokenStorage tokenStorage,
    WsClient? wsClient,
    bool autoInit = true,
  }) : _chatRepo = chatRepo,
       _agentsRepo = agentsRepo,
       _authRepo = authRepo,
       _tokenStorage = tokenStorage,
       _wsClient = wsClient ?? WsClient(),
       super(const ChatState()) {
    if (autoInit) {
      _init();
    }
  }

  final String agentId;
  final ChatRepository _chatRepo;
  final AgentsRepository _agentsRepo;
  final AuthRepository _authRepo;
  final TokenStorage _tokenStorage;
  final WsClient _wsClient;
  int _streamGeneration = 0;

  @override
  ChatRepository get chatRepo => _chatRepo;

  @override
  AuthRepository get authRepo => _authRepo;

  @override
  TokenStorage get tokenStorage => _tokenStorage;

  @override
  WsClient get wsClient => _wsClient;

  @override
  int get streamGeneration => _streamGeneration;

  @override
  set streamGeneration(int value) => _streamGeneration = value;

  Future<void> _init() async {
    state = state.copyWith(isInitializing: true);
    try {
      await Future.wait([_loadModels(), _loadAgentDefaults(), _hydrateHistory()]);
      await _resumeActiveRunIfAny();
    } finally {
      state = state.copyWith(isInitializing: false);
    }
  }

  Future<void> _loadModels() async {
    final result = await _chatRepo.listModels();
    if (result.isErr) {
      state = state.copyWith(errorMessage: result.errorOrNull?.message);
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
      mode: _cloudComposerMode(agent.defaultMode),
      repoUrl: agent.repoUrl,
      baseBranch: agent.baseBranch,
    );
  }

  /// Cloud agents only support Agent and Plan modes via @cursor/sdk.
  String _cloudComposerMode(String? mode) {
    final parsed = ComposerInteractionMode.fromApi(mode);
    if (parsed == ComposerInteractionMode.plan) {
      return ComposerInteractionMode.plan.apiValue;
    }
    return ComposerInteractionMode.agent.apiValue;
  }

  void setInteractionMode(ComposerInteractionMode mode) {
    if (mode == ComposerInteractionMode.ask ||
        mode == ComposerInteractionMode.debug) {
      return;
    }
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
    commitCurrentTurnIfNeeded();

    final needsRepair = repairIfMissing || state.errorCode == 'agent_not_found';

    final interactionMode = mode ?? ComposerInteractionMode.fromApi(state.mode);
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

    final idempotencyKey = const Uuid().v4();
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
    await connectStream(runId);
  }

  Future<void> _hydrateHistory() async {
    final turns = await loadChatHistoryTurns(_chatRepo, agentId);
    if (turns.isNotEmpty) {
      state = state.copyWith(turns: turns);
    }
  }

  Future<void> _resumeActiveRunIfAny() async {
    final runsResult = await _chatRepo.listAgentRuns(agentId);
    if (runsResult.isErr) return;

    final active = findActiveAgentRun(runsResult.valueOrNull ?? const []);
    if (active == null) return;

    final detail = await _chatRepo.getRun(active.id);
    if (detail.isErr) return;
    final run = detail.valueOrNull;
    if (run == null) return;

    state = state.copyWith(
      runId: run.id,
      userPrompt: run.prompt,
      isBusy: true,
      status: chatStatusForRun(run.status),
      assistantText: '',
      toolCalls: const [],
      thinkingText: '',
      thinkingDurationMs: null,
      thinkingCompleted: false,
      lastSeq: 0,
      streamDisconnected: false,
      streamReconnecting: false,
      errorMessage: null,
      errorCode: null,
      errorRetryable: false,
      errorHelpUrl: null,
    );

    await connectStream(run.id);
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

  Future<void> retryStream() => retryStreamConnection();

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
    finalizeCompletedTurn();
  }

  void selectModel(String? modelId) {
    state = state.copyWith(selectedModelId: modelId, selectedParams: const []);
  }

  Future<void> selectModelWithParams(
    String? modelId,
    List<ModelParameterValue> params,
  ) async {
    state = state.copyWith(
      selectedModelId: modelId,
      selectedParams: List.unmodifiable(params),
    );

    final result = await _agentsRepo.updateAgent(
      agentId,
      defaultModel: modelId ?? '',
      defaultParams: params,
    );
    if (result.isErr) {
      state = state.copyWith(errorMessage: result.errorOrNull?.message);
    }
  }

  void applyTestEvent(RunEvent event) => applyRunEventToState(event);

  @override
  void dispose() {
    _streamGeneration += 1;
    _wsClient.dispose();
    super.dispose();
  }
}
