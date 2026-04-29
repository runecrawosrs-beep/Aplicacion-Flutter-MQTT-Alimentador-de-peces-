class MqttConfig {
  final String host;
  final int port;
  final String clientId;
  final String username;
  final String password;
  final String feedTopic;
  final String feedPayload;
  final bool useWebSocket;

  const MqttConfig({
    this.host = 'broker.hivemq.com',
    this.port = 1883,
    this.clientId = 'fish_feeder_flutter',
    this.username = '',
    this.password = '',
    this.feedTopic = 'peces/alimentar',
    this.feedPayload = 'FEED',
    this.useWebSocket = false,
  });

  MqttConfig copyWith({
    String? host,
    int? port,
    String? clientId,
    String? username,
    String? password,
    String? feedTopic,
    String? feedPayload,
    bool? useWebSocket,
  }) {
    return MqttConfig(
      host: host ?? this.host,
      port: port ?? this.port,
      clientId: clientId ?? this.clientId,
      username: username ?? this.username,
      password: password ?? this.password,
      feedTopic: feedTopic ?? this.feedTopic,
      feedPayload: feedPayload ?? this.feedPayload,
      useWebSocket: useWebSocket ?? this.useWebSocket,
    );
  }

  Map<String, dynamic> toMap() => {
        'host': host,
        'port': port,
        'clientId': clientId,
        'username': username,
        'password': password,
        'feedTopic': feedTopic,
        'feedPayload': feedPayload,
        'useWebSocket': useWebSocket,
      };

  factory MqttConfig.fromMap(Map<String, dynamic> map) => MqttConfig(
        host: map['host'] as String? ?? 'broker.hivemq.com',
        port: map['port'] as int? ?? 1883,
        clientId: map['clientId'] as String? ?? 'fish_feeder_flutter',
        username: map['username'] as String? ?? '',
        password: map['password'] as String? ?? '',
        feedTopic: map['feedTopic'] as String? ?? 'peces/alimentar',
        feedPayload: map['feedPayload'] as String? ?? 'FEED',
        useWebSocket: map['useWebSocket'] as bool? ?? false,
      );
}
