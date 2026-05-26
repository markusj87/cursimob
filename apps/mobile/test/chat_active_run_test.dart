import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_active_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('findActiveAgentRun returns newest in-flight run', () {
    expect(
      findActiveAgentRun([
        AgentRunSummary(
          id: 'done-1',
          status: 'done',
          createdAt: DateTime(2024, 1, 1),
        ),
        AgentRunSummary(
          id: 'run-1',
          status: 'running',
          createdAt: DateTime(2024, 1, 2),
        ),
      ])?.id,
      'run-1',
    );
  });

  test('findActiveAgentRun prefers newest when multiple active', () {
    expect(
      findActiveAgentRun([
        AgentRunSummary(
          id: 'run-old',
          status: 'running',
          createdAt: DateTime(2024, 1, 1),
        ),
        AgentRunSummary(
          id: 'run-new',
          status: 'queued',
          createdAt: DateTime(2024, 1, 3),
        ),
      ])?.id,
      'run-new',
    );
  });

  test('findActiveAgentRun ignores completed runs', () {
    expect(
      findActiveAgentRun([
        AgentRunSummary(
          id: 'done-1',
          status: 'done',
          createdAt: DateTime(2024, 1, 1),
        ),
        AgentRunSummary(
          id: 'done-2',
          status: 'error',
          createdAt: DateTime(2024, 1, 2),
        ),
      ]),
      isNull,
    );
  });

  test('chatStatusForRun maps queued and cancelling', () {
    expect(chatStatusForRun('queued'), 'queued');
    expect(chatStatusForRun('cancelling'), 'running');
    expect(chatStatusForRun('running'), 'running');
  });
}
