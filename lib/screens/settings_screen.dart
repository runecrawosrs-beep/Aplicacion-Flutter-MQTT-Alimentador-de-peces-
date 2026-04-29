import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/mqtt_config.dart';

class SettingsScreen extends StatefulWidget {
  final MqttConfig config;

  const SettingsScreen({super.key, required this.config});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _hostCtrl;
  late final TextEditingController _portCtrl;
  late final TextEditingController _clientIdCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _topicCtrl;
  late final TextEditingController _payloadCtrl;
  late bool _useWebSocket;
  bool _showPassword = false;

  @override
  void initState() {
    super.initState();
    final c = widget.config;
    _hostCtrl = TextEditingController(text: c.host);
    _portCtrl = TextEditingController(text: c.port.toString());
    _clientIdCtrl = TextEditingController(text: c.clientId);
    _usernameCtrl = TextEditingController(text: c.username);
    _passwordCtrl = TextEditingController(text: c.password);
    _topicCtrl = TextEditingController(text: c.feedTopic);
    _payloadCtrl = TextEditingController(text: c.feedPayload);
    _useWebSocket = c.useWebSocket;
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _clientIdCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _topicCtrl.dispose();
    _payloadCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.config.copyWith(
      host: _hostCtrl.text.trim(),
      port: int.parse(_portCtrl.text.trim()),
      clientId: _clientIdCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
      password: _passwordCtrl.text,
      feedTopic: _topicCtrl.text.trim(),
      feedPayload: _payloadCtrl.text.trim(),
      useWebSocket: _useWebSocket,
    );
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B2A3B),
        title: const Text(
          'Configuración MQTT',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Guardar',
              style: TextStyle(
                color: Colors.cyan,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionTitle('Broker MQTT'),
            _field(
              controller: _hostCtrl,
              label: 'Host / Dirección IP',
              hint: 'broker.hivemq.com',
              icon: Icons.dns,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ingrese el host' : null,
            ),
            const SizedBox(height: 12),
            _field(
              controller: _portCtrl,
              label: 'Puerto',
              hint: '1883',
              icon: Icons.settings_ethernet,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Ingrese el puerto';
                final port = int.tryParse(v.trim());
                if (port == null || port < 1 || port > 65535) {
                  return 'Puerto inválido (1-65535)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _field(
              controller: _clientIdCtrl,
              label: 'Client ID',
              hint: 'fish_feeder_flutter',
              icon: Icons.perm_identity,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ingrese el Client ID' : null,
            ),
            const SizedBox(height: 16),
            _switchField(
              label: 'Usar WebSocket (ws://)',
              subtitle: 'Habilitar para conexiones WebSocket MQTT',
              value: _useWebSocket,
              onChanged: (v) => setState(() => _useWebSocket = v),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Autenticación (opcional)'),
            _field(
              controller: _usernameCtrl,
              label: 'Usuario',
              hint: 'Dejar vacío si no requiere',
              icon: Icons.person,
            ),
            const SizedBox(height: 12),
            _passwordField(),
            const SizedBox(height: 16),
            _sectionTitle('Alimentación'),
            _field(
              controller: _topicCtrl,
              label: 'Topic MQTT',
              hint: 'peces/alimentar',
              icon: Icons.topic,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ingrese el topic' : null,
            ),
            const SizedBox(height: 12),
            _field(
              controller: _payloadCtrl,
              label: 'Mensaje / Payload',
              hint: 'FEED',
              icon: Icons.message,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ingrese el payload' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text(
                'Guardar Configuración',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Colors.cyan,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.cyan, size: 20),
        labelStyle: const TextStyle(color: Colors.white54),
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: const Color(0xFF1B2A3B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.cyan),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
      validator: validator,
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _passwordCtrl,
      obscureText: !_showPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Contraseña',
        hintText: 'Dejar vacío si no requiere',
        prefixIcon: const Icon(Icons.lock, color: Colors.cyan, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            _showPassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.white38,
            size: 20,
          ),
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
        labelStyle: const TextStyle(color: Colors.white54),
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: const Color(0xFF1B2A3B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.cyan),
        ),
      ),
    );
  }

  Widget _switchField({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B2A3B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SwitchListTile(
        title: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.cyan,
      ),
    );
  }
}
