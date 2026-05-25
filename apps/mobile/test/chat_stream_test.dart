import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_message_list.dart';
import 'package:cursimob/features/chat/presentation/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('chat stream renders accumulating assistant text', (tester) async {
    final controller = _TestChatController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatStreamBubble(text: controller.state.assistantText),
        ),
      ),
    );

    expect(find.byKey(const Key('chat-stream-text')), findsOneWidget);
    expect(find.text(''), findsOneWidget);

    controller.applyTestEvent(
      const RunEvent.message(role: 'assistant', deltaText: 'Hello'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatStreamBubble(text: controller.state.assistantText),
        ),
      ),
    );
    expect(find.text('Hello'), findsOneWidget);

    controller.applyTestEvent(
      const RunEvent.message(role: 'assistant', deltaText: ' world'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatStreamBubble(text: controller.state.assistantText),
        ),
      ),
    );
    expect(find.text('Hello world'), findsOneWidget);
  });

  testWidgets('chat message list shows streamed content and tool calls', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatMessageList(
            turns: const [],
            userPrompt: 'Fix the bug',
            assistantText: 'Done.',
            toolCalls: ['read_file: lib/main.dart'],
          ),
        ),
      ),
    );

    expect(find.text('Done.'), findsOneWidget);
    expect(find.text('read_file: lib/main.dart'), findsOneWidget);
  });
}

/// Minimal stand-in for stream event application in tests.
class _TestChatController {
  _TestChatController() : state = const ChatState();

  ChatState state;

  void applyTestEvent(RunEvent event) {
    event.when(
      status: (state_, mode) {
        state = state.copyWith(status: state_, mode: mode);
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
        state = state.copyWith(diffs: [...state.diffs, (path, patch)]);
      },
      plan: (markdown) => state = state.copyWith(planMarkdown: markdown),
      pullRequest: (number, url, branch) {
        state = state.copyWith(
          prNumber: number,
          prUrl: url,
          prBranch: branch,
        );
      },
      usage: (tokensIn, tokensOut, _, __) {
        state = state.copyWith(tokensIn: tokensIn, tokensOut: tokensOut);
      },
      error: (code, message, _, __, ___) {
        state = state.copyWith(errorMessage: message, status: 'error');
      },
    );
  }
}
