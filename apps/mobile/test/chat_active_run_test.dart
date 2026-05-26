import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_active_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('findActiveAgentRun returns newest in-flight run', () {
    expect(
      findActiveAgentRun(const [
        AgentRunSummary(id: 'done-1', status: 'done'),
        AgentRunSummary(id: 'run-1', status: 'running'),
      ])?.id,
      'run-1',
    );
  });

  test('findActiveAgentRun ignores completed runs', () {
    expect(
      findActiveAgentRun(const [
        AgentRunSummary(id: 'done-1', status: 'done'),
        AgentRunSummary(id: 'done-2', status: 'error'),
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
