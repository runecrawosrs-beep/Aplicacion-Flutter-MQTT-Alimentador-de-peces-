import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/mqtt_service.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => MqttService(),
      child: const FishFeederApp(),
    ),
  );
}

class FishFeederApp extends StatelessWidget {
  const FishFeederApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alimentador de Peces MQTT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
