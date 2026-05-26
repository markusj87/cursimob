import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/result.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_controller.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingChatRepository extends ChatRepository {
  _RecordingChatRepository(this.behaviour, DioClient client) : super(client: client);

  final _FakeChatBehaviour behaviour;

  @override
  Future<Result<List<AgentRunSummary>>> listAgentRuns(String agentId) async {
    return ok(behaviour.runs);
  }

  @override
  Future<Result<List<ModelItem>>> listModels() async {
    return ok(const []);
  }

  @override
  Future<Result<String>> startRun({
    required String agentId,
    required String prompt,
    required String idempotencyKey,
    String? model,
    List<ModelParameterValue> params = const [],
    String? mode,
    Map<String, dynamic>? runInput,
  }) async {
    behaviour.startRunCalls += 1;
    return ok(behaviour.nextRunId);
  }

  @override
  Future<Result<void>> cancelRun(String runId) async {
    behaviour.cancelledRunIds.add(runId);
    return ok(null);
  }

  @override
  Future<Result<List<RunEventEnvelope>>> fetchEvents({
    required String runId,
    int afterSeq = 0,
  }) async {
    return ok(const []);
  }
}

class _FakeAgentsRepository extends AgentsRepository {
  _FakeAgentsRepository(DioClient client) : super(client: client);

  @override
  Future<Result<Agent>> getAgent(String id) async {
    return ok(
      Agent(
        id: id,
        title: 'Test',
        repoUrl: 'https://github.com/org/repo',
        baseBranch: 'main',
        defaultModel: 'composer-2.5',
        defaultMode: 'agent',
        createdAt: DateTime.utc(2024, 1, 1),
      ),
    );
  }
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({
    required DioClient client,
    required TokenStorage tokenStorage,
  }) : super(client: client, tokenStorage: tokenStorage);
}

class _FakeChatBehaviour {
  _FakeChatBehaviour({
    this.runs = const [],
    this.nextRunId = 'run-test-1',
  });

  final List<AgentRunSummary> runs;
  final String nextRunId;
  int startRunCalls = 0;
  final cancelledRunIds = <String>[];
}

class _NoopWsClient extends WsClient {
  @override
  Stream<Map<String, dynamic>> get messages => const Stream.empty();

  @override
  void connect({
    required String runId,
    required String accessToken,
    int afterSeq = 0,
  }) {}

  @override
  void disconnect() {}

  @override
  void dispose() {
    disconnect();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  late DioClient client;
  late TokenStorage tokenStorage;

  setUp(() async {
    tokenStorage = TokenStorage();
    client = DioClient(tokenStorage: tokenStorage);
    await tokenStorage.saveTokens(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
    );
  });

  test('send starts a run and ignores duplicate sends while busy', () async {
    final behaviour = _FakeChatBehaviour();
    final controller = ChatController(
      agentId: 'agent-1',
      chatRepo: _RecordingChatRepository(behaviour, client),
      agentsRepo: _FakeAgentsRepository(client),
      authRepo: _FakeAuthRepository(client: client, tokenStorage: tokenStorage),
      tokenStorage: tokenStorage,
      wsClient: _NoopWsClient(),
      autoInit: false,
    );

    await controller.send('first prompt');
    expect(behaviour.startRunCalls, 1);
    expect(controller.state.isBusy, isTrue);
    expect(controller.state.userPrompt, 'first prompt');

    await controller.send('second prompt');
    expect(behaviour.startRunCalls, 1);
    expect(controller.state.userPrompt, 'first prompt');

    controller.dispose();
  });

  test('stop cancels the active run', () async {
    final behaviour = _FakeChatBehaviour();
    final controller = ChatController(
      agentId: 'agent-1',
      chatRepo: _RecordingChatRepository(behaviour, client),
      agentsRepo: _FakeAgentsRepository(client),
      authRepo: _FakeAuthRepository(client: client, tokenStorage: tokenStorage),
      tokenStorage: tokenStorage,
      wsClient: _NoopWsClient(),
      autoInit: false,
    );
    controller.state = controller.state.copyWith(
      runId: 'run-test-1',
      isBusy: true,
      status: 'running',
      userPrompt: 'cancel me',
    );

    await controller.stop();

    expect(behaviour.cancelledRunIds, ['run-test-1']);
    expect(controller.state.isBusy, isFalse);
    expect(controller.state.status, 'done');
    controller.dispose();
  });

  test('finalizeCompletedTurn moves assistant output into history', () async {
    final behaviour = _FakeChatBehaviour();
    final controller = ChatController(
      agentId: 'agent-1',
      chatRepo: _RecordingChatRepository(behaviour, client),
      agentsRepo: _FakeAgentsRepository(client),
      authRepo: _FakeAuthRepository(client: client, tokenStorage: tokenStorage),
      tokenStorage: tokenStorage,
      wsClient: _NoopWsClient(),
      autoInit: false,
    );
    controller.state = controller.state.copyWith(
      userPrompt: 'Hello',
      assistantText: 'Hi there',
      status: 'running',
      isBusy: true,
    );

    controller.applyTestEvent(
      const RunEvent.status(state: 'done', mode: 'agent'),
    );

    expect(controller.state.turns, hasLength(1));
    expect(controller.state.turns.first.userPrompt, 'Hello');
    expect(controller.state.turns.first.assistantText, 'Hi there');
    expect(controller.state.userPrompt, isNull);
    expect(controller.state.isBusy, isFalse);
    controller.dispose();
  });
}
