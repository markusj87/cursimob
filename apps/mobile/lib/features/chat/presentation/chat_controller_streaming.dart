import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_event_applier.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:cursimob/features/chat/presentation/chat_stream_connector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// WebSocket replay, live streaming, and turn finalization for [ChatController].
mixin ChatControllerStreaming on StateNotifier<ChatState> {
  ChatRepository get chatRepo;
  AuthRepository get authRepo;
  TokenStorage get tokenStorage;
  WsClient get wsClient;
  int get streamGeneration;
  set streamGeneration(int value);

  void commitCurrentTurnIfNeeded() {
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

  void finalizeCompletedTurn() {
    if (state.userPrompt == null || state.userPrompt!.isEmpty) return;
    commitCurrentTurnIfNeeded();
    state = state.copyWith(
      isBusy: false,
      thinkingCompleted: true,
      userPrompt: null,
      assistantText: '',
      toolCalls: const [],
      thinkingText: '',
      thinkingDurationMs: null,
    );
  }

  void applyRunEventToState(RunEvent event) {
    state = applyRunEvent(state, event);
    if (state.status == 'done' || state.status == 'error') {
      finalizeCompletedTurn();
    }
  }

  Future<String?> ensureAccessToken() async {
    var token = await tokenStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      return token;
    }
    final refreshed = await authRepo.refreshSession();
    if (refreshed.isErr) {
      return null;
    }
    token = await tokenStorage.readAccessToken();
    return token;
  }

  Future<void> connectStream(String runId) async {
    final generation = ++streamGeneration;
    wsClient.disconnect();

    // Quick HTTP catch-up for events already persisted (WS handles live + replay).
    final replay = await chatRepo.fetchEvents(
      runId: runId,
      afterSeq: state.lastSeq,
    );
    if (generation != streamGeneration) return;
    if (replay.isErr) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: replay.errorOrNull?.message,
        status: 'error',
      );
      return;
    }
    for (final envelope in replay.valueOrNull ?? const <RunEventEnvelope>[]) {
      state = state.copyWith(lastSeq: envelope.seq);
      applyRunEventToState(envelope.event);
    }

    if (generation != streamGeneration) return;

    if (state.status == 'done' || state.status == 'error') {
      finalizeCompletedTurn();
      state = state.copyWith(isBusy: false, streamDisconnected: false);
      return;
    }

    state = state.copyWith(isBusy: true);

    final token = await ensureAccessToken();
    if (generation != streamGeneration) return;
    if (token == null) {
      state = state.copyWith(
        isBusy: false,
        errorCode: 'session_expired',
        errorMessage: null,
        status: 'error',
        errorRetryable: false,
      );
      return;
    }

    wsClient.connect(
      runId: runId,
      accessToken: token,
      afterSeq: state.lastSeq,
    );

    try {
      await for (final rawFrame in wsClient.messages) {
        if (generation != streamGeneration) break;

        final ParsedStreamFrame frame;
        try {
          frame = ChatStreamConnector.parseFrame(rawFrame);
        } on FormatException {
          continue;
        }

        switch (frame) {
          case StreamControlFrame(type: '_reconnecting'):
            final freshToken = await ensureAccessToken();
            if (freshToken != null) {
              wsClient.updateAccessToken(freshToken);
            }
            state = state.copyWith(
              streamReconnecting: true,
              streamDisconnected: false,
              errorMessage: null,
              errorCode: null,
            );
          case StreamControlFrame():
            break;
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
            applyParsedFrame(frame);
        }
      }
    } on Object {
      if (generation != streamGeneration) return;
      state = state.copyWith(
        isBusy: false,
        streamDisconnected: true,
        streamReconnecting: false,
        errorMessage: null,
        errorCode: null,
      );
    }
  }

  Future<void> retryStreamConnection() async {
    final runId = state.runId;
    if (runId == null) return;

    wsClient.disconnect();
    state = state.copyWith(
      streamDisconnected: false,
      streamReconnecting: false,
      errorMessage: null,
      errorCode: null,
    );

    final run = await chatRepo.getRun(runId);
    if (run.isOk) {
      final status = run.valueOrNull?.status;
      if (status == 'done' || status == 'error') {
        state = state.copyWith(isBusy: false, status: status);
        return;
      }
    }

    state = state.copyWith(isBusy: true, status: 'running');
    await connectStream(runId);
  }

  void applyParsedFrame(ParsedStreamFrame frame) {
    if (frame case StreamEventFrame(:final event, :final seq)) {
      if (seq != null) {
        state = state.copyWith(lastSeq: seq);
      }
      applyRunEventToState(event);
    }
  }
}
