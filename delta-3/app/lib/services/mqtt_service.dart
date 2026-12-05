import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';

import 'mqtt_client_factory_io.dart'
if (dart.library.html) 'mqtt_client_factory_web.dart';

class MqttService {
  MqttClient? _client;

  StreamSubscription<List<MqttReceivedMessage<MqttMessage?>>>? _updates;

  final StreamController<Map<String, dynamic>> _telemetryController =
  StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<Map<String, dynamic>> _alertController =
  StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<Map<String, dynamic>> _pumpAckController =
  StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get telemetryStream {
    return _telemetryController.stream;
  }

  Stream<Map<String, dynamic>> get alertStream {
    return _alertController.stream;
  }

  Stream<Map<String, dynamic>> get pumpAckStream {
    return _pumpAckController.stream;
  }

  bool get isConnected {
    return _client?.connectionStatus?.state ==
        MqttConnectionState.connected;
  }

  Future<void> connect({
    required String host,
    required int port,
    required String clientId,
    required bool useTls,
    String? username,
    String? password,
    required String telemetryTopic,
    required String alertTopic,
    required String pumpAckTopic,
  }) async {
    await disconnect();

    // Tạo Client ID riêng để tránh trùng với ESP32
    // hoặc với điện thoại/trình duyệt khác.
    final String originalId =
    clientId.trim().isEmpty ? 'AquaSentinel' : clientId.trim();

    final String shortId = originalId.length > 8
        ? originalId.substring(0, 8)
        : originalId;

    final String uniqueClientId =
        '${shortId}_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';

    final MqttClient client = createPlatformMqttClient(
      host: host,
      port: port,
      clientId: uniqueClientId,
      useTls: useTls,
    );

    client
      ..logging(on: false)
      ..setProtocolV311()
      ..keepAlivePeriod = 20
      ..connectTimeoutPeriod = 10000
      ..autoReconnect = true
      ..resubscribeOnAutoReconnect = true;

    client.onConnected = () {
      debugPrint('MQTT APP: Đã kết nối broker');
    };

    client.onDisconnected = () {
      debugPrint(
        'MQTT APP: Đã ngắt kết nối - '
            '${client.connectionStatus}',
      );
    };

    client.onAutoReconnect = () {
      debugPrint('MQTT APP: Đang tự kết nối lại');
    };

    client.onAutoReconnected = () {
      debugPrint('MQTT APP: Đã tự kết nối lại thành công');
    };

    client.onSubscribed = (String topic) {
      debugPrint('MQTT APP: Đã subscribe topic: $topic');
    };

    client.onSubscribeFail = (String topic) {
      debugPrint('MQTT APP: Subscribe thất bại: $topic');
    };

    client.pongCallback = () {
      debugPrint('MQTT APP: Nhận PONG từ broker');
    };

    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(uniqueClientId)
        .startClean();

    _client = client;

    debugPrint('================ MQTT ================');
    debugPrint('Broker: $host');
    debugPrint('Client ID: $uniqueClientId');
    debugPrint('Telemetry topic: $telemetryTopic');

    if (kIsWeb) {
      debugPrint('Nền tảng: Flutter Web');
      debugPrint('Kết nối: wss://$host:8884/mqtt');
    } else {
      debugPrint('Nền tảng: Android/iOS');
      debugPrint('Kết nối: $host:$port');
      debugPrint('TLS: $useTls');
    }

    debugPrint('======================================');

    try {
      debugPrint('MQTT APP: Đang kết nối broker...');

      if ((username ?? '').trim().isNotEmpty) {
        await client.connect(
          username!.trim(),
          password ?? '',
        );
      } else {
        await client.connect();
      }
    } catch (error, stackTrace) {
      debugPrint('MQTT APP: Lỗi kết nối: $error');
      debugPrint('$stackTrace');

      client.disconnect();
      _client = null;

      rethrow;
    }

    if (client.connectionStatus?.state !=
        MqttConnectionState.connected) {
      final String status =
          client.connectionStatus?.toString() ?? 'Không xác định';

      debugPrint('MQTT APP: Kết nối thất bại: $status');

      client.disconnect();
      _client = null;

      throw StateError(
        'Không thể kết nối MQTT broker: $status',
      );
    }

    debugPrint('MQTT APP: Kết nối thành công');

    // Lắng nghe dữ liệu trước khi subscribe.
    _updates = client.updates?.listen(
          (List<MqttReceivedMessage<MqttMessage?>> events) {
        for (final MqttReceivedMessage<MqttMessage?> event in events) {
          final MqttMessage? rawMessage = event.payload;

          if (rawMessage is! MqttPublishMessage) {
            debugPrint(
              'MQTT APP: Bỏ qua gói không phải PublishMessage',
            );
            continue;
          }

          try {
            final String payload =
            MqttPublishPayload.bytesToStringAsString(
              rawMessage.payload.message,
            );

            debugPrint('MQTT APP RX TOPIC: ${event.topic}');
            debugPrint('MQTT APP RX DATA: $payload');

            final Object? decoded = jsonDecode(payload);

            if (decoded is! Map) {
              debugPrint(
                'MQTT APP: Dữ liệu JSON không phải dạng Map',
              );
              continue;
            }

            final Map<String, dynamic> json =
            decoded.map<String, dynamic>(
                  (Object? key, Object? value) {
                return MapEntry<String, dynamic>(
                  key.toString(),
                  value,
                );
              },
            );

            if (event.topic == telemetryTopic) {
              debugPrint(
                'MQTT APP: Đưa dữ liệu vào telemetryStream',
              );

              _telemetryController.add(json);
            } else if (event.topic == alertTopic) {
              _alertController.add(json);
            } else if (event.topic == pumpAckTopic) {
              _pumpAckController.add(json);
            } else {
              debugPrint(
                'MQTT APP: Nhận topic không xác định: '
                    '${event.topic}',
              );
            }
          } catch (error, stackTrace) {
            debugPrint(
              'MQTT APP: Lỗi xử lý dữ liệu: $error',
            );

            debugPrint('$stackTrace');
          }
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('MQTT APP: Lỗi stream: $error');
        debugPrint('$stackTrace');
      },
      onDone: () {
        debugPrint('MQTT APP: Stream MQTT đã đóng');
      },
      cancelOnError: false,
    );

    final Subscription? telemetrySubscription =
    client.subscribe(
      telemetryTopic,
      MqttQos.atMostOnce,
    );

    final Subscription? alertSubscription =
    client.subscribe(
      alertTopic,
      MqttQos.atMostOnce,
    );

    final Subscription? pumpAckSubscription =
    client.subscribe(
      pumpAckTopic,
      MqttQos.atMostOnce,
    );

    if (telemetrySubscription == null) {
      debugPrint(
        'MQTT APP: Không thể subscribe $telemetryTopic',
      );
    }

    if (alertSubscription == null) {
      debugPrint(
        'MQTT APP: Không thể subscribe $alertTopic',
      );
    }

    if (pumpAckSubscription == null) {
      debugPrint(
        'MQTT APP: Không thể subscribe $pumpAckTopic',
      );
    }
  }

  void publishJson(
      String topic,
      Map<String, dynamic> payload,
      ) {
    final MqttClient? client = _client;

    if (client == null || !isConnected) {
      throw StateError('MQTT chưa kết nối.');
    }

    final MqttClientPayloadBuilder builder =
    MqttClientPayloadBuilder()
      ..addString(jsonEncode(payload));

    final payloadBytes = builder.payload;

    if (payloadBytes == null) {
      throw StateError('Không thể tạo gói MQTT.');
    }

    client.publishMessage(
      topic,
      MqttQos.atLeastOnce,
      payloadBytes,
      retain: false,
    );
  }

  Future<void> disconnect() async {
    await _updates?.cancel();
    _updates = null;

    final MqttClient? client = _client;
    _client = null;

    if (client != null) {
      client.autoReconnect = false;
      client.disconnect();
    }
  }

  Future<void> dispose() async {
    await disconnect();

    await _telemetryController.close();
    await _alertController.close();
    await _pumpAckController.close();
  }
}