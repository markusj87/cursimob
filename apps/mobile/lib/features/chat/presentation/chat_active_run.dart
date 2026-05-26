import 'package:cursimob/features/chat/domain/run_event.dart';

const activeRunStatuses = {'queued', 'running', 'cancelling'};

/// Returns the newest in-flight run for an agent, if any.
AgentRunSummary? findActiveAgentRun(List<AgentRunSummary> runs) {
  final active = runs
      .where((run) => activeRunStatuses.contains(run.status))
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (active.isEmpty) {
    return null;
  }
  return active.first;
}

/// Maps a persisted run status to the chat UI status label.
String chatStatusForRun(String runStatus) {
  return switch (runStatus) {
    'queued' => 'queued',
    'cancelling' => 'running',
    _ => 'running',
  };
}
