# 🐠 Alimentador de Peces MQTT

Aplicación Flutter para enviar, mediante un Topic MQTT y Broker, una instrucción para alimentar peces de forma remota.

## Características

- **Conexión MQTT** — Conecta a cualquier broker MQTT (TCP o WebSocket)
- **Autenticación** — Soporte para usuario y contraseña opcionales
- **Botón de alimentación** — Envía una instrucción de alimentación con un solo toque
- **Registro de actividad** — Historial con timestamps de todas las acciones
- **Configuración persistente** — Los ajustes del broker se guardan entre sesiones
- **Indicador de estado** — Muestra visualmente el estado de la conexión (conectado / conectando / error / desconectado)

## Pantallas

| Pantalla Principal | Configuración |
|---|---|
| Botón "¡ALIMENTAR AHORA!", estado de conexión, registro | Broker, puerto, Client ID, topic, payload, credenciales |

## Configuración por defecto

| Campo | Valor |
|---|---|
| Broker | `broker.hivemq.com` |
| Puerto | `1883` |
| Topic | `peces/alimentar` |
| Payload | `FEED` |

## Requisitos

- Flutter ≥ 3.16
- Dart ≥ 3.0

## Instalación

```bash
flutter pub get
flutter run
```

## Dependencias principales

- [`mqtt_client`](https://pub.dev/packages/mqtt_client) — Cliente MQTT para Dart/Flutter
- [`provider`](https://pub.dev/packages/provider) — Gestión de estado
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) — Persistencia de configuración
