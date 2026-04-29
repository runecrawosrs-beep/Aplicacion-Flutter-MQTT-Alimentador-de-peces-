import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mqtt_config.dart';
import '../services/mqtt_service.dart';
import '../widgets/status_indicator.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MqttConfig _config = const MqttConfig();
  bool _isFeeding = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final configJson = prefs.getString('mqtt_config');
    if (configJson != null) {
      try {
        final map = jsonDecode(configJson) as Map<String, dynamic>;
        setState(() => _config = MqttConfig.fromMap(map));
      } catch (e) {
        debugPrint('Failed to load saved MQTT config: $e');
      }
    }
  }

  Future<void> _saveConfig(MqttConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mqtt_config', jsonEncode(config.toMap()));
    setState(() => _config = config);
  }

  void _openSettings() async {
    final updatedConfig = await Navigator.push<MqttConfig>(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(config: _config),
      ),
    );
    if (updatedConfig != null) {
      await _saveConfig(updatedConfig);
    }
  }

  Future<void> _toggleConnection() async {
    final service = context.read<MqttService>();
    if (service.isConnected) {
      await service.disconnect();
    } else {
      await service.connect(_config);
    }
  }

  Future<void> _feedNow() async {
    final service = context.read<MqttService>();
    if (!service.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conéctate al broker antes de alimentar.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isFeeding = true);
    final success = service.publishFeed(_config);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _isFeeding = false);

    if (mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al enviar la instrucción de alimentación.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B2A3B),
        title: const Row(
          children: [
            Text('🐠', style: TextStyle(fontSize: 22)),
            SizedBox(width: 8),
            Text(
              'Alimentador de Peces',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            tooltip: 'Configuración',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Consumer<MqttService>(
        builder: (context, service, _) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatusCard(service),
                const SizedBox(height: 16),
                _buildBrokerInfo(),
                const SizedBox(height: 24),
                _buildFeedButton(service),
                const SizedBox(height: 16),
                _buildConnectButton(service),
                const SizedBox(height: 16),
                Expanded(child: _buildActivityLog(service)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(MqttService service) {
    return Card(
      color: const Color(0xFF1B2A3B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            StatusIndicator(state: service.connectionState),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _connectionLabel(service.connectionState),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (service.lastError != null)
                    Text(
                      service.lastError!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrokerInfo() {
    return Card(
      color: const Color(0xFF1B2A3B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configuración del Broker',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            _infoRow(Icons.dns, '${_config.host}:${_config.port}'),
            const SizedBox(height: 4),
            _infoRow(Icons.topic, _config.feedTopic),
            const SizedBox(height: 4),
            _infoRow(Icons.send, _config.feedPayload),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) => Row(
        children: [
          Icon(icon, size: 14, color: Colors.cyan),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );

  Widget _buildFeedButton(MqttService service) {
    return GestureDetector(
      onTap: service.isConnected && !_isFeeding ? _feedNow : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: service.isConnected
              ? LinearGradient(
                  colors: _isFeeding
                      ? [Colors.cyan.shade700, Colors.teal.shade700]
                      : [Colors.cyan, Colors.teal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: service.isConnected ? null : Colors.grey.shade800,
          boxShadow: service.isConnected && !_isFeeding
              ? [
                  BoxShadow(
                    color: Colors.cyan.withAlpha(100),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Center(
          child: _isFeeding
              ? const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '🐟',
                      style: TextStyle(
                        fontSize: service.isConnected ? 30 : 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '¡ALIMENTAR AHORA!',
                      style: TextStyle(
                        color: service.isConnected
                            ? Colors.white
                            : Colors.grey.shade500,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildConnectButton(MqttService service) {
    final isConnecting =
        service.connectionState == AppConnectionState.connecting;
    return ElevatedButton.icon(
      onPressed: isConnecting ? null : _toggleConnection,
      icon: isConnecting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              service.isConnected ? Icons.link_off : Icons.link,
              size: 18,
            ),
      label: Text(
        isConnecting
            ? 'Conectando...'
            : service.isConnected
                ? 'Desconectar'
                : 'Conectar al Broker',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: service.isConnected
            ? Colors.red.shade700
            : const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildActivityLog(MqttService service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text(
              'Registro de actividad',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const Spacer(),
            if (service.log.isNotEmpty)
              GestureDetector(
                onTap: service.clearLog,
                child: const Text(
                  'Limpiar',
                  style: TextStyle(color: Colors.cyan, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Card(
            color: const Color(0xFF0A1520),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF1B2A3B)),
            ),
            child: service.log.isEmpty
                ? const Center(
                    child: Text(
                      'Sin actividad',
                      style: TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: service.log.length,
                    itemBuilder: (_, index) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        service.log[index],
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  String _connectionLabel(AppConnectionState state) {
    switch (state) {
      case AppConnectionState.connected:
        return 'Conectado';
      case AppConnectionState.connecting:
        return 'Conectando...';
      case AppConnectionState.error:
        return 'Error de conexión';
      case AppConnectionState.disconnected:
        return 'Desconectado';
    }
  }
}
