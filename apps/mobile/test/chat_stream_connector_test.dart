import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_stream_connector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseFrame returns seq event when frame has seq', () {
    final parsed = ChatStreamConnector.parseFrame({
      'seq': 3,
      'event': {'type': 'status', 'state': 'running', 'mode': 'agent'},
    });

    expect(parsed, isA<StreamEventFrame>());
    final eventFrame = parsed as StreamEventFrame;
    expect(eventFrame.seq, 3);
    expect(eventFrame.event, isA<RunEvent>());
  });

  test('parseFrame returns reconnecting control frame', () {
    final parsed = ChatStreamConnector.parseFrame({'type': '_reconnecting'});
    expect(parsed, isA<StreamControlFrame>());
    expect((parsed as StreamControlFrame).type, '_reconnecting');
  });

  test('parseFrame returns error frame', () {
    final parsed = ChatStreamConnector.parseFrame({'error': 'denied'});
    expect(parsed, isA<StreamErrorFrame>());
    expect((parsed as StreamErrorFrame).message, 'denied');
  });
}
