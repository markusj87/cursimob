import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/chat_run_content.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/composer_skills.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_composer.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:cursimob/features/chat/presentation/chat_stream_connector.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Orchestrates chat runs, history hydration, and live WebSocket streaming.
class ChatController extends StateNotifier<ChatState> {
  ChatController({
    required this.agentId,
    required ChatRepository chatRepo,
    required AgentsRepository agentsRepo,
    required AuthRepository authRepo,
    required TokenStorage tokenStorage,
    WsClient? wsClient,
  }) : _chatRepo = chatRepo,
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
    await Future.wait([_loadModels(), _loadAgentDefaults(), _hydrateHistory()]);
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
      await for (final rawFrame in _wsClient.messages) {
        if (generation != _streamGeneration) break;

        final ParsedStreamFrame frame;
        try {
          frame = ChatStreamConnector.parseFrame(rawFrame);
        } on FormatException {
          continue;
        }

        switch (frame) {
          case StreamControlFrame(type: '_reconnecting'):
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
          case StreamClosedFrame():
            state = state.copyWith(
              isBusy: false,
              streamDisconnected: true,
              streamReconnecting: false,
              errorMessage: null,
              errorCode: null,
            );
            return;
          case StreamErrorFrame(:final message):
            state = state.copyWith(
              isBusy: false,
              status: 'error',
              errorMessage: message,
              streamReconnecting: false,
              streamDisconnected: false,
            );
            return;
          case StreamEventFrame():
            state = state.copyWith(
              streamReconnecting: false,
              streamDisconnected: false,
            );
            _applyParsedFrame(frame);
        }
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

  void _applyParsedFrame(ParsedStreamFrame frame) {
    if (frame case StreamEventFrame(:final event, :final seq)) {
      if (seq != null) {
        state = state.copyWith(lastSeq: seq);
      }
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
        state = state.copyWith(diffs: [...state.diffs, (path, patch)]);
      },
      plan: (markdown) {
        state = state.copyWith(planMarkdown: markdown);
      },
      pullRequest: (number, url, branch) {
        state = state.copyWith(prNumber: number, prUrl: url, prBranch: branch);
      },
      usage: (tokensIn, tokensOut, _, __) {
        state = state.copyWith(tokensIn: tokensIn, tokensOut: tokensOut);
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
