import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../core/utils/backoff.dart';
import '../../logic/contracts.dart';
import '../models/server_event.dart';
import 'close_codes.dart';

typedef SocketConnector = WebSocketChannel Function(Uri uri, Map<String, dynamic> headers);

WebSocketChannel _defaultConnector(Uri uri, Map<String, dynamic> headers) =>
    IOWebSocketChannel.connect(uri, headers: headers, pingInterval: const Duration(seconds: 15));

class GameSocket with WidgetsBindingObserver {
  GameSocket({
    required this.wsUri,
    required this.token,
    SocketConnector? connector,
    Stream<List<ConnectivityResult>>? connectivity,
    Backoff? backoff,
  }) : _connector = connector ?? _defaultConnector,
       _connectivity = connectivity ?? Connectivity().onConnectivityChanged,
       _backoff = backoff ?? Backoff();

  final Uri wsUri;
  final String token;
  final SocketConnector _connector;
  final Stream<List<ConnectivityResult>> _connectivity;
  final Backoff _backoff;

  final _events = StreamController<ServerEvent>.broadcast();
  final _status = StreamController<SocketPhase>.broadcast();
  final _permanentClose = StreamController<String>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _channelSub;
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  Timer? _retryTimer;
  Timer? _bgTimer;
  SocketPhase _phase = SocketPhase.idle;
  bool _disposed = false;
  bool _observingLifecycle = false;

  Stream<ServerEvent> get events => _events.stream;
  Stream<SocketPhase> get status => _status.stream;
  Stream<String> get permanentCloseMessages => _permanentClose.stream;

  void connect() {
    if (_disposed) return;
    if (!_observingLifecycle) {
      WidgetsBinding.instance.addObserver(this);
      _observingLifecycle = true;
    }
    _connSub ??= _connectivity.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online && _phase == SocketPhase.reconnecting) {
        reconnectNow();
      }
    });
    _open(isRetry: false);
  }

  void reconnectNow() {
    if (_disposed || _phase == SocketPhase.closed) return;
    _retryTimer?.cancel();
    _retryTimer = null;
    _backoff.reset();
    _open(isRetry: true);
  }

  void disconnect() {
    _retryTimer?.cancel();
    _bgTimer?.cancel();
    _closeChannel(WsCloseCodes.normal);
    _setPhase(SocketPhase.closed);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _retryTimer?.cancel();
    _bgTimer?.cancel();
    _connSub?.cancel();
    if (_observingLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
      _observingLifecycle = false;
    }
    _closeChannel(WsCloseCodes.normal);
    _events.close();
    _status.close();
    _permanentClose.close();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed || _phase == SocketPhase.closed) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _bgTimer?.cancel();
      _bgTimer = Timer(const Duration(seconds: 30), () {
        _closeChannel(WsCloseCodes.normal);
        _setPhase(SocketPhase.reconnecting);
      });
    } else if (state == AppLifecycleState.resumed) {
      _bgTimer?.cancel();
      if (_phase != SocketPhase.connected && _phase != SocketPhase.connecting) {
        reconnectNow();
      }
    }
  }

  void _open({required bool isRetry}) {
    if (_disposed) return;
    _closeChannel(null);
    _setPhase(isRetry ? SocketPhase.reconnecting : SocketPhase.connecting);

    late final WebSocketChannel ch;
    try {
      ch = _connector(wsUri, {'Authorization': 'Bearer $token'});
    } catch (_) {
      _scheduleReconnect();
      return;
    }

    _channel = ch;
    _channelSub = ch.stream.listen(
      (raw) {
        if (_disposed || _channel != ch) return;
        if (_phase != SocketPhase.connected) {
          _backoff.reset();
          _setPhase(SocketPhase.connected);
        }
        if (raw is String) {
          try {
            final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
            _events.add(ServerEvent.fromJson(map));
          } catch (_) {
            // Ignore malformed frames.
          }
        }
      },
      onError: (_) {
        if (_disposed || _channel != ch) return;
        _handleClosed(ch.closeCode);
      },
      onDone: () {
        if (_disposed || _channel != ch) return;
        _handleClosed(ch.closeCode);
      },
      cancelOnError: true,
    );
  }

  void _handleClosed(int? code) {
    _channel = null;
    _channelSub = null;
    switch (decideClose(code)) {
      case IgnoreClose():
        _setPhase(SocketPhase.closed);
      case StopSession(:final message):
        _setPhase(SocketPhase.closed);
        if (!_permanentClose.isClosed) _permanentClose.add(message);
      case ReconnectImmediately():
        _backoff.reset();
        _open(isRetry: true);
      case ReconnectBackoff():
        _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _setPhase(SocketPhase.reconnecting);
    _retryTimer?.cancel();
    _retryTimer = Timer(_backoff.next(), () {
      if (!_disposed && _phase == SocketPhase.reconnecting) {
        _open(isRetry: true);
      }
    });
  }

  void _closeChannel(int? code) {
    _channelSub?.cancel();
    _channelSub = null;
    final ch = _channel;
    _channel = null;
    if (ch != null) {
      unawaited(ch.sink.close(code).catchError((Object _) {}));
    }
  }

  void _setPhase(SocketPhase next) {
    if (_phase == next || _status.isClosed) return;
    _phase = next;
    _status.add(next);
  }
}
