import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/features/chat/domain/chat_run_content.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_message_list.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('chat stream renders accumulating assistant text', (
    tester,
  ) async {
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

  testWidgets('chat message list groups activity and response separately', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalization.localizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        home: const Scaffold(
          body: ChatMessageList(
            userPrompt: 'Fix the bug',
            assistantText: 'Done.',
            toolCalls: [
              ChatToolCall(
                id: '1',
                name: 'read_file',
                summary: 'lib/main.dart',
                status: 'completed',
              ),
            ],
            thinkingText: 'Checking the entrypoint',
            thinkingCompleted: true,
          ),
        ),
      ),
    );

    expect(find.text('Done.'), findsOneWidget);
    expect(find.textContaining('lib/main.dart'), findsOneWidget);
    expect(find.textContaining('Checking the entrypoint'), findsOneWidget);
  });

  testWidgets('hides empty thinking panel when agent is idle', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalization.localizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        home: const Scaffold(
          body: ChatMessageList(
            userPrompt: 'Fix the bug',
            assistantText: 'Done.',
            toolCalls: [],
            thinkingCompleted: false,
            isBusy: false,
          ),
        ),
      ),
    );

    expect(find.text('Done.'), findsOneWidget);
    expect(find.text('Thinking'), findsNothing);
  });
}

/// Minimal stand-in for stream event application in tests.
class _TestChatController {
  _TestChatController() : state = const ChatState();

  ChatState state;

  void applyTestEvent(RunEvent event) {
    final content = ChatRunContent(
      assistantText: state.assistantText,
      toolCalls: state.toolCalls,
      thinkingText: state.thinkingText,
      thinkingDurationMs: state.thinkingDurationMs,
      thinkingCompleted: state.thinkingCompleted,
    ).applyEvent(event);

    event.when(
      status: (state_, mode) {
        state = state.copyWith(status: state_, mode: mode);
      },
      message: (_, __) {},
      thinking: (_, __, ___) {},
      toolCall: (_, __, ___, ____) {},
      fileDiff: (path, patch) {
        state = state.copyWith(diffs: [...state.diffs, (path, patch)]);
      },
      plan: (markdown) => state = state.copyWith(planMarkdown: markdown),
      pullRequest: (number, url, branch) {
        state = state.copyWith(prNumber: number, prUrl: url, prBranch: branch);
      },
      usage: (tokensIn, tokensOut, _, __) {
        state = state.copyWith(tokensIn: tokensIn, tokensOut: tokensOut);
      },
      error: (code, message, _, __, ___) {
        state = state.copyWith(errorMessage: message, status: 'error');
      },
    );

    state = state.copyWith(
      assistantText: content.assistantText,
      toolCalls: content.toolCalls,
      thinkingText: content.thinkingText,
      thinkingDurationMs: content.thinkingDurationMs,
      thinkingCompleted: content.thinkingCompleted,
    );
  }
}
