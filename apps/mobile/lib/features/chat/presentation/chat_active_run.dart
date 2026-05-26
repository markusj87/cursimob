import 'package:cursimob/features/chat/domain/run_event.dart';

const activeRunStatuses = {'queued', 'running', 'cancelling'};

/// Returns the newest in-flight run for an agent, if any.
AgentRunSummary? findActiveAgentRun(List<AgentRunSummary> runs) {
  for (final run in runs) {
    if (activeRunStatuses.contains(run.status)) {
      return run;
    }
  }
  return null;
}

/// Maps a persisted run status to the chat UI status label.
String chatStatusForRun(String runStatus) {
  return switch (runStatus) {
    'queued' => 'queued',
    'cancelling' => 'running',
    _ => 'running',
  };
}
