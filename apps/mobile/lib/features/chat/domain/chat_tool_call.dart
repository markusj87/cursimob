class ChatToolCall {
  const ChatToolCall({
    required this.id,
    required this.name,
    required this.summary,
    required this.status,
  });

  final String id;
  final String name;
  final String summary;
  final String status;

  bool get isRunning => status == 'running';
  bool get isCompleted => status == 'completed';
  bool get isError => status == 'error';

  String get label {
    final action = _humanizeToolName(name);
    if (summary.isEmpty || summary == action) {
      return action;
    }
    return '$action  $summary';
  }

  static String _humanizeToolName(String name) {
    return switch (name) {
      'read_file' || 'Read' => 'Read',
      'grep_search' || 'Grep' => 'Grep',
      'codebase_search' || 'CodebaseSearch' => 'Search',
      'list_dir' || 'ListDir' => 'List',
      'run_terminal_cmd' || 'Shell' => 'Terminal',
      'web_search' || 'WebSearch' => 'Web',
      _ => name.replaceAll('_', ' '),
    };
  }
}
