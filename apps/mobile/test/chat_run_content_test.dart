import 'package:cursimob/features/chat/domain/chat_run_content.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('upserts tool calls by call id', () {
    var content = ChatRunContent.empty;

    content = content.applyEvent(
      const RunEvent.toolCall(
        callId: 'call-1',
        name: 'read_file',
        summary: 'lib/main.dart',
        status: 'running',
      ),
    );
    expect(content.toolCalls, hasLength(1));
    expect(content.toolCalls.first.status, 'running');

    content = content.applyEvent(
      const RunEvent.toolCall(
        callId: 'call-1',
        name: 'read_file',
        summary: 'lib/main.dart',
        status: 'completed',
      ),
    );
    expect(content.toolCalls, hasLength(1));
    expect(content.toolCalls.first.status, 'completed');
  });

  test('accumulates thinking and assistant text separately', () {
    var content = ChatRunContent.empty;

    content = content.applyEvent(
      const RunEvent.thinking(deltaText: 'Planning'),
    );
    content = content.applyEvent(
      const RunEvent.message(role: 'assistant', deltaText: 'Hello'),
    );

    expect(content.thinkingText, 'Planning');
    expect(content.assistantText, 'Hello');
  });
}
