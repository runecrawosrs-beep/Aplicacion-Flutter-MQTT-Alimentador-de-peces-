import 'package:flutter/material.dart';
import '../services/mqtt_service.dart';

class StatusIndicator extends StatelessWidget {
  final AppConnectionState state;

  const StatusIndicator({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _color,
        boxShadow: [
          BoxShadow(
            color: _color.withAlpha(160),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }

  Color get _color {
    switch (state) {
      case AppConnectionState.connected:
        return Colors.greenAccent;
      case AppConnectionState.connecting:
        return Colors.amber;
      case AppConnectionState.error:
        return Colors.redAccent;
      case AppConnectionState.disconnected:
        return Colors.grey;
    }
  }
}
