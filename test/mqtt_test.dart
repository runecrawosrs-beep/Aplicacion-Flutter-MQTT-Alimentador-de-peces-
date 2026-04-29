import 'package:flutter_test/flutter_test.dart';
import 'package:fish_feeder_mqtt/models/mqtt_config.dart';
import 'package:fish_feeder_mqtt/services/mqtt_service.dart';

void main() {
  group('MqttConfig', () {
    test('default values are correct', () {
      const config = MqttConfig();
      expect(config.host, 'broker.hivemq.com');
      expect(config.port, 1883);
      expect(config.clientId, 'fish_feeder_flutter');
      expect(config.feedTopic, 'peces/alimentar');
      expect(config.feedPayload, 'FEED');
      expect(config.useWebSocket, false);
      expect(config.username, '');
      expect(config.password, '');
    });

    test('copyWith updates specified fields only', () {
      const config = MqttConfig();
      final updated = config.copyWith(host: 'test.broker.com', port: 8883);
      expect(updated.host, 'test.broker.com');
      expect(updated.port, 8883);
      expect(updated.feedTopic, config.feedTopic);
      expect(updated.feedPayload, config.feedPayload);
    });

    test('toMap and fromMap round-trip', () {
      const config = MqttConfig(
        host: 'my.broker.org',
        port: 8883,
        clientId: 'test_client',
        username: 'user1',
        password: 'secret',
        feedTopic: 'fish/feed',
        feedPayload: 'START',
        useWebSocket: true,
      );
      final map = config.toMap();
      final restored = MqttConfig.fromMap(map);

      expect(restored.host, config.host);
      expect(restored.port, config.port);
      expect(restored.clientId, config.clientId);
      expect(restored.username, config.username);
      expect(restored.password, config.password);
      expect(restored.feedTopic, config.feedTopic);
      expect(restored.feedPayload, config.feedPayload);
      expect(restored.useWebSocket, config.useWebSocket);
    });

    test('fromMap uses defaults for missing keys', () {
      final config = MqttConfig.fromMap({});
      expect(config.host, 'broker.hivemq.com');
      expect(config.port, 1883);
      expect(config.feedPayload, 'FEED');
    });
  });

  group('MqttService', () {
    test('initial state is disconnected', () {
      final service = MqttService();
      expect(service.connectionState, AppConnectionState.disconnected);
      expect(service.isConnected, false);
      expect(service.log, isEmpty);
      expect(service.lastError, isNull);
      service.dispose();
    });

    test('publishFeed returns false when not connected', () {
      final service = MqttService();
      const config = MqttConfig();
      final result = service.publishFeed(config);
      expect(result, false);
      expect(service.log.first, contains('No conectado'));
      service.dispose();
    });

    test('clearLog empties the log', () {
      final service = MqttService();
      service.publishFeed(const MqttConfig());
      expect(service.log, isNotEmpty);
      service.clearLog();
      expect(service.log, isEmpty);
      service.dispose();
    });
  });
}
