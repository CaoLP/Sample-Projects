import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

MqttClient createPlatformMqttClient({
  required String host,
  required int port,
  required String clientId,
  required bool useTls,
}) {
  final MqttServerClient client =
  MqttServerClient.withPort(
    host,
    clientId,
    port,
  );

  // Android và iOS dùng MQTT TCP thông thường.
  // Với cấu hình hiện tại:
  // host = broker.hivemq.com
  // port = 1883
  // useTls = false
  client.secure = useTls;

  return client;
}