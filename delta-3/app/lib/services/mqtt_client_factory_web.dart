import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';

MqttClient createPlatformMqttClient({
  required String host,
  required int port,
  required String clientId,
  required bool useTls,
}) {
  // Loại bỏ scheme hoặc đường dẫn nếu host đã chứa chúng.
  String cleanHost = host.trim();

  cleanHost = cleanHost.replaceFirst(
    RegExp(r'^(http|https|ws|wss)://'),
    '',
  );

  if (cleanHost.contains('/')) {
    cleanHost = cleanHost.split('/').first;
  }

  if (cleanHost.contains(':')) {
    cleanHost = cleanHost.split(':').first;
  }

  // Bản Flutter Web phải sử dụng Secure WebSocket.
  // URL thực tế:
  // wss://broker.hivemq.com:8884/mqtt
  final MqttBrowserClient client = MqttBrowserClient(
    'wss://$cleanHost/mqtt',
    clientId,
  );

  client
    ..port = 8884
    ..websocketProtocols =
        MqttClientConstants.protocolsSingleDefault;

  return client;
}