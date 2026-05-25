import 'package:cursimob/app/connectivity_provider.dart';
import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_composer.dart';
import 'package:cursimob/features/chat/presentation/chat_message_list.dart';
import 'package:cursimob/features/chat/presentation/model_picker_sheet.dart';
import 'package:cursimob/features/chat/presentation/status_badges.dart';
import 'package:cursimob/features/plan_diff/presentation/plan_diff_sheet.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatTurn {
  const ChatTurn({
    required this.userPrompt,
    this.assistantText = '',
    this.toolCalls = const [],
  });

  final String userPrompt;
  final String assistantText;
  final List<String> toolCalls;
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
      mode: agent.defaultMode,
    );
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

      var assistant = '';
      final tools = <String>[];
      for (final envelope in events.valueOrNull ?? []) {
        envelope.event.when(
          status: (_, __) {},
          message: (_, deltaText) => assistant += deltaText as String,
          toolCall: (name, summary, __) => tools.add('$name: $summary'),
          fileDiff: (_, __) {},
          plan: (_) {},
          pullRequest: (_, __, ___) {},
          usage: (_, __, ___, ____) {},
          error: (_, __, ___, ____, _____) {},
        );
      }

      final prompt = detail.valueOrNull?.prompt ?? '';
      if (prompt.isNotEmpty) {
        turns.add(
          ChatTurn(
            userPrompt: prompt,
            assistantText: assistant,
            toolCalls: List.unmodifiable(tools),
          ),
        );
      }
    }

    if (turns.isNotEmpty) {
      state = state.copyWith(turns: turns);
    }
  }

  Future<void> send(String prompt) async {
    if (state.isBusy) return;
    _commitCurrentTurnIfNeeded();

    state = state.copyWith(
      isBusy: true,
      status: 'queued',
      userPrompt: prompt,
      assistantText: '',
      toolCalls: const [],
      diffs: const [],
      planMarkdown: null,
      prNumber: null,
      prUrl: null,
      prBranch: null,
      errorMessage: null,
      errorRetryable: false,
      errorHelpUrl: null,
      streamDisconnected: false,
    );
    final idempotencyKey = DateTime.now().millisecondsSinceEpoch.toString();
    final result = await _chatRepo.startRun(
      agentId: agentId,
      prompt: prompt,
      model: state.selectedModelId,
      params: state.selectedParams,
      mode: state.mode,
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

  void _commitCurrentTurnIfNeeded() {
    final prompt = state.userPrompt;
    if (prompt == null || prompt.isEmpty) return;
    if (state.assistantText.isEmpty &&
        state.toolCalls.isEmpty &&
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
        ),
      ],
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
    final replay = await _chatRepo.fetchEvents(
      runId: runId,
      afterSeq: state.lastSeq,
    );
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

    final token = await _ensureAccessToken();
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
        if (frame['type'] == '_reconnecting') {
          await _ensureAccessToken();
          state = state.copyWith(streamReconnecting: true);
          continue;
        }
        if (frame['type'] == '_closed') {
          state = state.copyWith(
            isBusy: false,
            streamDisconnected: true,
            streamReconnecting: false,
          );
          break;
        }
        if (frame.containsKey('error')) {
          state = state.copyWith(
            isBusy: false,
            status: 'error',
            errorMessage: frame['error'] as String? ?? 'Stream unauthorized',
            streamReconnecting: false,
          );
          break;
        }
        state = state.copyWith(streamReconnecting: false);
        _handleFrame(frame);
      }
    } on Object catch (error) {
      state = state.copyWith(
        isBusy: false,
        streamDisconnected: true,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> retryStream() async {
    final runId = state.runId;
    if (runId == null) return;
    state = state.copyWith(
      streamDisconnected: false,
      streamReconnecting: false,
      isBusy: true,
      status: 'running',
      errorMessage: null,
    );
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
          next = next.copyWith(isBusy: false);
        }
        state = next;
      },
      message: (_, deltaText) {
        state = state.copyWith(
          assistantText: state.assistantText + deltaText,
        );
      },
      toolCall: (name, summary, status) {
        state = state.copyWith(
          toolCalls: [...state.toolCalls, '$name: $summary'],
        );
      },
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
          errorMessage: message,
          errorRetryable: retryable,
          errorHelpUrl: helpUrl,
        );
      },
    );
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
    this.diffs = const [],
    this.planMarkdown,
    this.prNumber,
    this.prUrl,
    this.prBranch,
    this.tokensIn,
    this.tokensOut,
    this.errorMessage,
    this.errorRetryable = false,
    this.errorHelpUrl,
    this.models = const [],
    this.selectedModelId,
    this.selectedParams = const [],
    this.lastSeq = 0,
    this.streamDisconnected = false,
    this.streamReconnecting = false,
  });

  final String? runId;
  final String status;
  final String? mode;
  final bool isBusy;
  final List<ChatTurn> turns;
  final String? userPrompt;
  final String assistantText;
  final List<String> toolCalls;
  final List<(String path, String patch)> diffs;
  final String? planMarkdown;
  final int? prNumber;
  final String? prUrl;
  final String? prBranch;
  final int? tokensIn;
  final int? tokensOut;
  final String? errorMessage;
  final bool errorRetryable;
  final String? errorHelpUrl;
  final List<ModelItem> models;
  final String? selectedModelId;
  final List<ModelParameterValue> selectedParams;
  final int lastSeq;
  final bool streamDisconnected;
  final bool streamReconnecting;

  ChatState copyWith({
    String? runId,
    String? status,
    String? mode,
    bool? isBusy,
    List<ChatTurn>? turns,
    String? userPrompt,
    String? assistantText,
    List<String>? toolCalls,
    List<(String, String)>? diffs,
    String? planMarkdown,
    int? prNumber,
    String? prUrl,
    String? prBranch,
    int? tokensIn,
    int? tokensOut,
    String? errorMessage,
    bool? errorRetryable,
    String? errorHelpUrl,
    List<ModelItem>? models,
    Object? selectedModelId = _unset,
    List<ModelParameterValue>? selectedParams,
    int? lastSeq,
    bool? streamDisconnected,
    bool? streamReconnecting,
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
      diffs: diffs ?? this.diffs,
      planMarkdown: planMarkdown ?? this.planMarkdown,
      prNumber: prNumber ?? this.prNumber,
      prUrl: prUrl ?? this.prUrl,
      prBranch: prBranch ?? this.prBranch,
      tokensIn: tokensIn ?? this.tokensIn,
      tokensOut: tokensOut ?? this.tokensOut,
      errorMessage: errorMessage ?? this.errorMessage,
      errorRetryable: errorRetryable ?? this.errorRetryable,
      errorHelpUrl: errorHelpUrl ?? this.errorHelpUrl,
      models: models ?? this.models,
      selectedModelId: identical(selectedModelId, _unset)
          ? this.selectedModelId
          : selectedModelId as String?,
      selectedParams: selectedParams ?? this.selectedParams,
      lastSeq: lastSeq ?? this.lastSeq,
      streamDisconnected: streamDisconnected ?? this.streamDisconnected,
      streamReconnecting: streamReconnecting ?? this.streamReconnecting,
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
            Text(
              selectedModel?.displayName ?? l10n.modelAuto,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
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
            MaterialBanner(
              content: Text(l10n.errorNetwork),
              leading: const Icon(Icons.cloud_off),
              actions: const [SizedBox.shrink()],
            ),
          if (state.status == 'busy')
            MaterialBanner(
              content: Text(l10n.agentBusy),
              leading: const Icon(Icons.hourglass_top),
              actions: const [SizedBox.shrink()],
            ),
          if (state.streamReconnecting)
            MaterialBanner(
              content: Text(l10n.streamReconnecting),
              leading: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              actions: const [SizedBox.shrink()],
            ),
          if (state.streamDisconnected)
            MaterialBanner(
              content: Text(l10n.streamDisconnected),
              leading: const Icon(Icons.wifi_off),
              actions: [
                TextButton(
                  onPressed: controller.retryStream,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          if (state.errorMessage != null)
            MaterialBanner(
              content: Text(state.errorMessage!),
              leading: Icon(
                Icons.error,
                color: Theme.of(context).colorScheme.error,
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
                    onPressed: () {
                      final prompt = state.userPrompt;
                      if (prompt != null && prompt.isNotEmpty) {
                        controller.send(prompt);
                      }
                    },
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
            ),
          ),
          ChatComposer(
            enabled: !state.isBusy,
            isBusy: state.isBusy,
            onSend: controller.send,
            onStop: controller.stop,
          ),
        ],
      ),
    );
  }
}
