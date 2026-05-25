import 'dart:async';
import 'dart:convert';

import 'package:cursimob/core/config/app_config.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket client stub for run event streaming.
class WsClient {
  WsClient({WebSocketChannel Function(Uri uri)? channelFactory})
      : _channelFactory = channelFactory ?? WebSocketChannel.connect;

  final WebSocketChannel Function(Uri uri) _channelFactory;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get messages => _controller.stream;

  bool get isConnected => _channel != null;

  void connect({
    required String runId,
    required String accessToken,
    int afterSeq = 0,
  }) {
    disconnect();
    final uri = Uri.parse(
      '${AppConfig.wsBaseUrl}/runs/$runId/stream'
      '?afterSeq=$afterSeq&token=${Uri.encodeComponent(accessToken)}',
    );
    _channel = _channelFactory(uri);
    _subscription = _channel!.stream.listen(
      (event) {
        if (event is String) {
          try {
            final decoded = jsonDecode(event) as Map<String, dynamic>;
            _controller.add(decoded);
          } on FormatException {
            // Ignore malformed frames in stub.
          }
        }
      },
      onError: _controller.addError,
      onDone: () => _controller.add({'type': '_closed'}),
    );
  }

  void disconnect() {
    _subscription?.cancel();
    _subscription = null;
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
