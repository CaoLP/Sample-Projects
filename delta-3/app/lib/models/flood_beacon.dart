/// Hộp cứu hộ (lớp 3 – Cảnh báo kịp thời): đo độ sâu nước mặt đường bằng siêu âm.
class FloodBeacon {
  const FloodBeacon({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.depthCm = 0,
    this.sos = false,
    this.online = false,
    this.updatedAt,
  });

  /// Ngưỡng giống firmware flood_beacon.ino: vàng >= 10 cm, đỏ >= 30 cm.
  static const double warnCm = 10;
  static const double dangerCm = 30;

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double depthCm;
  final bool sos;
  final bool online;
  final DateTime? updatedAt;

  /// 0 an toàn, 1 chú ý, 2 nguy hiểm.
  int get level => depthCm >= dangerCm ? 2 : depthCm >= warnCm ? 1 : 0;

  String get levelLabel => !online
      ? 'Mất kết nối'
      : const <String>['An toàn', 'Chú ý', 'Nguy hiểm'][level];

  FloodBeacon copyWith({double? depthCm, bool? sos, bool? online, DateTime? updatedAt}) {
    return FloodBeacon(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      depthCm: depthCm ?? this.depthCm,
      sos: sos ?? this.sos,
      online: online ?? this.online,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
