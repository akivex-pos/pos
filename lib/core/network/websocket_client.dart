import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Cliente WebSocket profesional para actualizaciones en tiempo real
class WebSocketClient {
  final String url;
  WebSocketChannel? _channel;
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  bool _isConnected = false;
  int _reconnectAttempts = 0;
  static const int maxReconnectAttempts = 5;

  WebSocketClient({required this.url});

  bool get isConnected => _isConnected;
  
  /// Stream de mensajes
  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  /// Conecta al WebSocket
  Future<void> connect() async {
    try {
      debugPrint('[WebSocket] Conectando a $url');
      
      _channel = WebSocketChannel.connect(Uri.parse(url));

      _isConnected = true;
      _reconnectAttempts = 0;

      // Escuchar mensajes
      _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDisconnect,
      );

      // Ping cada 30 segundos para mantener conexión
      _startPing();

      debugPrint('[WebSocket] Conectado exitosamente');
    } catch (e) {
      debugPrint('[WebSocket] Error conectando: $e');
      _scheduleReconnect();
    }
  }

  /// Maneja mensajes entrantes
  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String) as Map<String, dynamic>;
      _messageController.add(data);
      debugPrint('[WebSocket] Mensaje recibido: ${data['type']}');
    } catch (e) {
      debugPrint('[WebSocket] Error procesando mensaje: $e');
    }
  }

  /// Maneja errores
  void _handleError(dynamic error) {
    debugPrint('[WebSocket] Error: $error');
    _isConnected = false;
    _scheduleReconnect();
  }

  /// Maneja desconexión
  void _handleDisconnect() {
    debugPrint('[WebSocket] Desconectado');
    _isConnected = false;
    _pingTimer?.cancel();
    _scheduleReconnect();
  }

  /// Programa reconexión automática
  void _scheduleReconnect() {
    if (_reconnectAttempts >= maxReconnectAttempts) {
      debugPrint('[WebSocket] Máximo de intentos alcanzado');
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectAttempts++;

    final delay = Duration(seconds: _reconnectAttempts * 2);
    debugPrint('[WebSocket] Reconectando en ${delay.inSeconds}s...');

    _reconnectTimer = Timer(delay, () {
      connect();
    });
  }

  /// Inicia ping periódico
  void _startPing() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isConnected) {
        send('ping', {});
      }
    });
  }

  /// Envía mensaje al servidor
  void send(String type, Map<String, dynamic> payload) {
    if (!_isConnected || _channel == null) {
      debugPrint('[WebSocket] No conectado, no se puede enviar');
      return;
    }

    try {
      final message = jsonEncode({
        'type': type,
        'payload': payload,
      });

      _channel!.sink.add(message);
      debugPrint('[WebSocket] Mensaje enviado: $type');
    } catch (e) {
      debugPrint('[WebSocket] Error enviando mensaje: $e');
    }
  }

  /// Desconecta
  void disconnect() {
    debugPrint('[WebSocket] Desconectando...');
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _channel?.sink.close();
    _isConnected = false;
    _messageController.close();
  }
}
