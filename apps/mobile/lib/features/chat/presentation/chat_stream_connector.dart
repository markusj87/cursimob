import 'package:cursimob/features/chat/domain/run_event.dart';

/// Result of parsing a WebSocket frame from the run stream.
sealed class ParsedStreamFrame {
  const ParsedStreamFrame();
}

/// Control frames emitted by [WsClient] rather than the API.
final class StreamControlFrame extends ParsedStreamFrame {
  const StreamControlFrame(this.type);

  final String type;
}

/// Stream closed by the client or server.
final class StreamClosedFrame extends ParsedStreamFrame {
  const StreamClosedFrame();
}

/// Unauthorized or other stream-level error.
final class StreamErrorFrame extends ParsedStreamFrame {
  const StreamErrorFrame(this.message);

  final String message;
}

/// Run event with optional monotonic sequence number.
final class StreamEventFrame extends ParsedStreamFrame {
  const StreamEventFrame({required this.event, this.seq});

  final RunEvent event;
  final int? seq;
}

/// Parses run WebSocket frames into typed results for the chat controller.
abstract final class ChatStreamConnector {
  const ChatStreamConnector._();

  static ParsedStreamFrame parseFrame(Map<String, dynamic> frame) {
    final type = frame['type'];
    if (type == '_reconnecting') {
      return const StreamControlFrame('_reconnecting');
    }
    if (type == '_closed') {
      return const StreamClosedFrame();
    }
    if (frame.containsKey('error')) {
      return StreamErrorFrame(
        frame['error'] as String? ?? 'Stream unauthorized',
      );
    }
    if (frame.containsKey('seq')) {
      final seq = frame['seq'] as int;
      final eventJson = frame['event'] as Map<String, dynamic>;
      return StreamEventFrame(seq: seq, event: RunEvent.fromJson(eventJson));
    }
    if (frame.containsKey('event')) {
      return StreamEventFrame(
        event: RunEvent.fromJson(frame['event'] as Map<String, dynamic>),
      );
    }
    throw FormatException('Unrecognized stream frame: $frame');
  }
}
