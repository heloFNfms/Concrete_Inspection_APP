import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  bool _isConnected = false;
  bool _shouldReconnect = true;
  int _reconnectAttempts = 0;
  static const int maxReconnectAttempts = 5;
  static const Duration reconnectDelay = Duration(seconds: 5);
  static const Duration heartbeatInterval = Duration(seconds: 30);

  String? _wsUrl;
  String? _token;

  // 数据流
  Stream<Map<String, dynamic>>? get dataStream => _controller?.stream;
  bool get isConnected => _isConnected;

  // 连接WebSocket
  Future<void> connect(String baseUrl, String token) async {
    try {
      // 正确构建WebSocket URL
      String wsProtocol = baseUrl.startsWith('https') ? 'wss' : 'ws';
      String host = baseUrl.replaceFirst(RegExp(r'^https?://'), '');
      _wsUrl = '$wsProtocol://$host/websocket';
      _token = token;

      if (kDebugMode) {
        print('WebSocket连接: $_wsUrl');
      }

      _controller ??= StreamController<Map<String, dynamic>>.broadcast();

      // 创建WebSocket连接
      _channel = IOWebSocketChannel.connect(
        Uri.parse('$_wsUrl?token=$token'),
        headers: {'Authorization': 'Bearer $token'},
      );

      _isConnected = true;
      _reconnectAttempts = 0;

      // 监听消息
      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDisconnected,
      );

      // 启动心跳
      _startHeartbeat();

      if (kDebugMode) {
        print('WebSocket连接成功');
      }
    } catch (e) {
      if (kDebugMode) {
        print('WebSocket连接失败: $e');
      }
      _isConnected = false;
      _scheduleReconnect();
    }
  }

  // 处理接收到的消息
  void _onMessage(dynamic message) {
    try {
      if (kDebugMode) {
        print('WebSocket收到消息: $message');
      }

      final data = jsonDecode(message.toString());
      _controller?.add(data);
    } catch (e) {
      if (kDebugMode) {
        print('WebSocket消息解析错误: $e');
      }
    }
  }

  // 处理错误
  void _onError(error) {
    if (kDebugMode) {
      print('WebSocket错误: $error');
    }
    _isConnected = false;
    _scheduleReconnect();
  }

  // 处理断开连接
  void _onDisconnected() {
    if (kDebugMode) {
      print('WebSocket连接断开');
    }
    _isConnected = false;
    _stopHeartbeat();

    if (_shouldReconnect) {
      _scheduleReconnect();
    }
  }

  // 发送消息
  void sendMessage(Map<String, dynamic> message) {
    if (_isConnected && _channel != null) {
      try {
        _channel!.sink.add(jsonEncode(message));
        if (kDebugMode) {
          print('WebSocket发送消息: $message');
        }
      } catch (e) {
        if (kDebugMode) {
          print('WebSocket发送消息失败: $e');
        }
      }
    } else {
      if (kDebugMode) {
        print('WebSocket未连接，无法发送消息');
      }
    }
  }

  // 订阅设备数据
  void subscribeDeviceData(String deviceId) {
    sendMessage({
      'type': 'subscribe',
      'topic': 'device_data',
      'deviceId': deviceId,
    });
  }

  // 取消订阅设备数据
  void unsubscribeDeviceData(String deviceId) {
    sendMessage({
      'type': 'unsubscribe',
      'topic': 'device_data',
      'deviceId': deviceId,
    });
  }

  // 启动心跳
  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(heartbeatInterval, (timer) {
      if (_isConnected) {
        sendMessage({'type': 'ping'});
      }
    });
  }

  // 停止心跳
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  // 安排重连
  void _scheduleReconnect() {
    if (!_shouldReconnect || _reconnectAttempts >= maxReconnectAttempts) {
      if (kDebugMode) {
        print('WebSocket重连已达到最大次数或已禁用');
      }
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectAttempts++;

    if (kDebugMode) {
      print(
        'WebSocket将在${reconnectDelay.inSeconds}秒后重连 (第$_reconnectAttempts次)',
      );
    }

    _reconnectTimer = Timer(reconnectDelay, () {
      if (_wsUrl != null && _token != null) {
        // 从WebSocket URL提取基础URL进行重连
        String baseUrl = _wsUrl!
            .replaceFirst('/websocket', '')
            .replaceFirst('wss://', 'https://')
            .replaceFirst('ws://', 'http://');
        connect(baseUrl, _token!);
      }
    });
  }

  // 断开连接
  void disconnect() {
    _shouldReconnect = false;
    _stopHeartbeat();
    _reconnectTimer?.cancel();

    try {
      _channel?.sink.close();
    } catch (e) {
      if (kDebugMode) {
        print('WebSocket关闭错误: $e');
      }
    }

    _channel = null;
    _isConnected = false;

    if (kDebugMode) {
      print('WebSocket已断开连接');
    }
  }

  // 释放资源
  void dispose() {
    disconnect();
    _controller?.close();
    _controller = null;
  }
}
