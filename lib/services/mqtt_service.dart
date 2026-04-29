import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart' as mqtt;
import 'package:mqtt_client/mqtt_server_client.dart';
import '../models/mqtt_config.dart';

enum AppConnectionState { disconnected, connecting, connected, error }

/// Default WebSocket port used when running on the web platform and no
/// explicit port has been configured for WebSocket transport.
/// The standard MQTT WebSocket port is 8080 (or 8883 for TLS).
const int _defaultWebSocketPort = 8080;

class MqttService extends ChangeNotifier {
  MqttServerClient? _mqttClient;
  AppConnectionState _connectionState = AppConnectionState.disconnected;
  final List<String> _log = [];
  String? _lastError;

  AppConnectionState get connectionState => _connectionState;
  List<String> get log => List.unmodifiable(_log);
  String? get lastError => _lastError;
  bool get isConnected => _connectionState == AppConnectionState.connected;

  Future<void> connect(MqttConfig config) async {
    if (_connectionState == AppConnectionState.connecting ||
        _connectionState == AppConnectionState.connected) {
      return;
    }

    _setConnectionState(AppConnectionState.connecting);
    _lastError = null;
    _addLog('Conectando a ${config.host}:${config.port}...');

    try {
      if (kIsWeb || config.useWebSocket) {
        // WebSocket connection: mqtt_client ServerClient supports ws:// scheme
        final wsPort = config.useWebSocket ? config.port : _defaultWebSocketPort;
        final wsHost = 'ws://${config.host}:$wsPort/mqtt';
        _mqttClient = MqttServerClient(wsHost, config.clientId)
          ..port = wsPort
          ..useWebSocket = true;
      } else {
        _mqttClient = MqttServerClient(config.host, config.clientId)
          ..port = config.port;
      }

      _mqttClient!
        ..logging(on: false)
        ..keepAlivePeriod = 20
        ..onConnected = _onConnected
        ..onDisconnected = _onDisconnected
        ..onUnsubscribed = (topic) => _addLog('Desuscrito de $topic')
        ..onSubscribed = (topic) => _addLog('Suscrito a $topic')
        ..pongCallback = () => _addLog('Pong recibido');

      final connMessage = mqtt.MqttConnectMessage()
          .withClientIdentifier(config.clientId)
          .startClean()
          .withWillQos(mqtt.MqttQos.atLeastOnce);

      if (config.username.isNotEmpty) {
        connMessage.authenticateAs(config.username, config.password);
      }

      _mqttClient!.connectionMessage = connMessage;

      await _mqttClient!.connect(
        config.username.isNotEmpty ? config.username : null,
        config.password.isNotEmpty ? config.password : null,
      );

      if (_mqttClient!.connectionStatus?.state ==
          mqtt.MqttConnectionState.connected) {
        _setConnectionState(AppConnectionState.connected);
      } else {
        throw Exception(
            'Conexión fallida: ${_mqttClient!.connectionStatus?.state}');
      }
    } on SocketException catch (e) {
      _handleError('Error de red: ${e.message}');
    } on mqtt.NoConnectionException catch (e) {
      _handleError('Sin conexión: $e');
    } catch (e) {
      _handleError('Error: $e');
    }
  }

  Future<void> disconnect() async {
    _mqttClient?.disconnect();
    _setConnectionState(AppConnectionState.disconnected);
    _addLog('Desconectado');
  }

  /// Publishes the configured payload to the feed topic.
  /// Returns true if the message was published successfully.
  bool publishFeed(MqttConfig config) {
    if (!isConnected) {
      _addLog('Error: No conectado al broker.');
      return false;
    }

    final builder = mqtt.MqttClientPayloadBuilder()
      ..addString(config.feedPayload);

    final msgId = _mqttClient!.publishMessage(
      config.feedTopic,
      mqtt.MqttQos.atLeastOnce,
      builder.payload!,
    );

    if (msgId > 0) {
      _addLog('✓ Alimentando: "${config.feedPayload}" → ${config.feedTopic}');
      return true;
    } else {
      _addLog('✗ Error al publicar mensaje.');
      return false;
    }
  }

  void _onConnected() {
    _addLog('Conectado al broker.');
    _setConnectionState(AppConnectionState.connected);
  }

  void _onDisconnected() {
    _addLog('Desconectado del broker.');
    _setConnectionState(AppConnectionState.disconnected);
  }

  void _handleError(String message) {
    _lastError = message;
    _addLog('✗ $message');
    _setConnectionState(AppConnectionState.error);
    _mqttClient?.disconnect();
  }

  void _setConnectionState(AppConnectionState state) {
    _connectionState = state;
    notifyListeners();
  }

  void _addLog(String message) {
    final timestamp = _formatTime(DateTime.now());
    _log.insert(0, '[$timestamp] $message');
    if (_log.length > 100) _log.removeLast();
    notifyListeners();
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}:'
      '${dt.second.toString().padLeft(2, '0')}';

  void clearLog() {
    _log.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _mqttClient?.disconnect();
    super.dispose();
  }
}