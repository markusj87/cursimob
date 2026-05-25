import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cursimob/core/config/app_config.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket client for run event streaming with reconnect backoff.
class WsClient {
  WsClient({WebSocketChannel Function(Uri uri, String token)? channelFactory})
      : _channelFactory = channelFactory ?? _defaultChannelFactory;

  final WebSocketChannel Function(Uri uri, String token) _channelFactory;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  String? _runId;
  String? _accessToken;
  int _afterSeq = 0;
  int _attempt = 0;
  bool _disposed = false;
  static const _maxAttempts = 8;

  Stream<Map<String, dynamic>> get messages => _controller.stream;

  bool get isConnected => _channel != null;

  void connect({
    required String runId,
    required String accessToken,
    int afterSeq = 0,
  }) {
    _runId = runId;
    _accessToken = accessToken;
    _afterSeq = afterSeq;
    _attempt = 0;
    _disposed = false;
    _connect();
  }

  void updateAfterSeq(int seq) {
    if (seq > _afterSeq) {
      _afterSeq = seq;
    }
  }

  void updateAccessToken(String accessToken) {
    _accessToken = accessToken;
  }

  static WebSocketChannel _defaultChannelFactory(Uri uri, String token) {
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
      return IOWebSocketChannel.connect(
        uri,
        protocols: ['bearer.$token'],
      );
    }
    return WebSocketChannel.connect(uri);
  }

  void _connect() {
    final runId = _runId;
    final token = _accessToken;
    if (_disposed || runId == null || token == null) {
      return;
    }
    _tearDownChannel();
    final uri = Uri.parse(
      '${AppConfig.wsBaseUrl}/runs/$runId/stream?afterSeq=$_afterSeq',
    );
    _channel = _channelFactory(uri, token);
    _subscription = _channel!.stream.listen(
      (event) {
        if (event is String) {
          try {
            final decoded = jsonDecode(event) as Map<String, dynamic>;
            final seq = decoded['seq'];
            if (seq is int) {
              updateAfterSeq(seq);
            }
            _controller.add(decoded);
          } on FormatException {
            // Ignore malformed frames.
          }
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (_disposed) return;
        _controller.addError(error, stackTrace);
        _scheduleReconnect();
      },
      onDone: () {
        if (!_disposed) {
          _scheduleReconnect();
        }
      },
    );
  }

  void _scheduleReconnect() {
    if (_disposed) {
      return;
    }
    if (_attempt >= _maxAttempts) {
      _controller.add({'type': '_closed'});
      return;
    }
    _attempt += 1;
    _controller.add({'type': '_reconnecting', 'attempt': _attempt});
    final delayMs = min(30_000, 500 * (1 << (_attempt - 1)));
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), _connect);
  }

  void _tearDownChannel() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _subscription?.cancel();
    _subscription = null;
    _channel?.sink.close();
    _channel = null;
  }

  void disconnect() {
    _disposed = true;
    _tearDownChannel();
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
