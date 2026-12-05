class AppConstants {
  AppConstants._();

  static const String appName = 'DELTA-3';
  static const String appTagline = 'Phát hiện sớm · Chặn tận gốc · Cảnh báo kịp thời';
  // Số điện thoại và mật khẩu không ghi trong mã nguồn; truyền lúc build:
  // flutter build apk --dart-define=HOTLINE=... --dart-define=MANAGER_PASSWORD=...
  static const String hotline =
      String.fromEnvironment('HOTLINE', defaultValue: '112'); // 112: cứu nạn, cứu hộ

  static const String managerName = 'Nguyễn Tấn Tường';
  static const String managerPassword =
      String.fromEnvironment('MANAGER_PASSWORD');

  static const String defaultBroker = 'broker.hivemq.com';
  static const int defaultBrokerPort = 1883;
  static const String defaultStationId = 'station_03';

  // Topic đúng với ESP32 số 2 do người dùng cung cấp.
  static const String telemetryTopic = 'enviguard/sensor';
  static const String alertTopic = 'enviguard/alert';
  static const String pumpAckTopic = 'enviguard/pump/ack';
  static const String pumpCommandTopic = 'enviguard/pump/set';
}
