import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_composer.dart';
import 'package:cursimob/features/chat/presentation/chat_message_list.dart';
import 'package:cursimob/features/chat/presentation/model_picker_sheet.dart';
import 'package:cursimob/features/chat/presentation/status_badges.dart';
import 'package:cursimob/features/plan_diff/presentation/plan_diff_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatController extends StateNotifier<ChatState> {
  ChatController({
    required this.agentId,
    required ChatRepository chatRepo,
    required TokenStorage tokenStorage,
    WsClient? wsClient,
  })  : _chatRepo = chatRepo,
        _tokenStorage = tokenStorage,
        _wsClient = wsClient ?? WsClient(),
        super(const ChatState()) {
    _loadModels();
  }

  final String agentId;
  final ChatRepository _chatRepo;
  final TokenStorage _tokenStorage;
  final WsClient _wsClient;

  Future<void> _loadModels() async {
    final result = await _chatRepo.listModels();
    state = state.copyWith(models: result.valueOrNull ?? []);
  }

  Future<void> send(String prompt) async {
    if (state.isBusy) return;
    state = state.copyWith(
      isBusy: true,
      status: 'queued',
      assistantText: '',
      errorMessage: null,
    );
    final idempotencyKey = DateTime.now().millisecondsSinceEpoch.toString();
    final result = await _chatRepo.startRun(
      agentId: agentId,
      prompt: prompt,
      model: state.selectedModelId,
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
    state = state.copyWith(runId: runId, status: 'running');
    await _connectStream(runId);
  }

  Future<void> _connectStream(String runId) async {
    final replay = await _chatRepo.fetchEvents(
      runId: runId,
      afterSeq: state.lastSeq,
    );
    if (replay.isOk) {
      for (final envelope in replay.valueOrNull!) {
        state = state.copyWith(lastSeq: envelope.seq);
        _applyEvent(envelope.event);
      }
    }

    final token = await _tokenStorage.readAccessToken();
    if (token == null) return;
    _wsClient.connect(
      runId: runId,
      accessToken: token,
      afterSeq: state.lastSeq,
    );
    await for (final frame in _wsClient.messages) {
      if (frame['type'] == '_closed') break;
      _handleFrame(frame);
    }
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
        var next = state.copyWith(status: state_, mode: mode);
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
      error: (code, message, _, __, ___) {
        state = state.copyWith(
          isBusy: false,
          status: 'error',
          errorMessage: message,
        );
      },
    );
  }

  Future<void> stop() async {
    final runId = state.runId;
    if (runId == null) return;
    await _chatRepo.cancelRun(runId);
    _wsClient.disconnect();
    state = state.copyWith(isBusy: false, status: 'done');
  }

  void selectModel(String? modelId) {
    state = state.copyWith(selectedModelId: modelId);
  }

  /// Test helper to apply events without network.
  void applyTestEvent(RunEvent event) => _applyEvent(event);

  @override
  void dispose() {
    _wsClient.dispose();
    super.dispose();
  }
}

class ChatState {
  const ChatState({
    this.runId,
    this.status = 'idle',
    this.mode,
    this.isBusy = false,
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
    this.models = const [],
    this.selectedModelId,
    this.lastSeq = 0,
  });

  final String? runId;
  final String status;
  final String? mode;
  final bool isBusy;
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
  final List<ModelItem> models;
  final String? selectedModelId;
  final int lastSeq;

  ChatState copyWith({
    String? runId,
    String? status,
    String? mode,
    bool? isBusy,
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
    List<ModelItem>? models,
    String? selectedModelId,
    int? lastSeq,
  }) {
    return ChatState(
      runId: runId ?? this.runId,
      status: status ?? this.status,
      mode: mode ?? this.mode,
      isBusy: isBusy ?? this.isBusy,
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
      models: models ?? this.models,
      selectedModelId: selectedModelId ?? this.selectedModelId,
      lastSeq: lastSeq ?? this.lastSeq,
    );
  }
}

final chatControllerProvider = StateNotifierProvider.family<ChatController, ChatState, String>(
  (ref, agentId) {
    return ChatController(
      agentId: agentId,
      chatRepo: ref.watch(chatRepositoryProvider),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chat),
        actions: [
          if (state.planMarkdown != null || state.diffs.isNotEmpty || state.prUrl != null)
            IconButton(
              icon: const Icon(Icons.article_outlined),
              onPressed: () => showPlanDiffSheet(context, state),
            ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: l10n.modelPicker,
            onPressed: () => showModelPickerSheet(
              context,
              models: state.models,
              selectedId: state.selectedModelId,
              onSelected: controller.selectModel,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTokens.spacingSm),
            child: ChatStatusBadges(
              status: state.status,
              mode: state.mode,
              tokensIn: state.tokensIn,
              tokensOut: state.tokensOut,
            ),
          ),
          if (state.status == 'busy')
            MaterialBanner(
              content: Text(l10n.agentBusy),
              leading: const Icon(Icons.hourglass_top),
              actions: const [SizedBox.shrink()],
            ),
          if (state.errorMessage != null)
            MaterialBanner(
              content: Text(state.errorMessage!),
              leading: Icon(
                Icons.error,
                color: Theme.of(context).colorScheme.error,
              ),
              actions: const [SizedBox.shrink()],
            ),
          Expanded(
            child: ChatMessageList(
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
