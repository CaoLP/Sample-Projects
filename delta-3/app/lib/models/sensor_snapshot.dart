class SensorSnapshot {
  const SensorSnapshot({
    required this.temperature,
    required this.tds,
    required this.turbidity,
    required this.waterLevel,
    required this.flowRate,
    this.ph = double.nan,
    required this.pumpCurrent,
    required this.pumpRunning,
    required this.rssi,
    required this.timestamp,
  });

  final double temperature;
  final double tds;
  final double turbidity;
  final double waterLevel;
  final double flowRate;
  /// pH nước; NaN khi trạm chưa gửi (trạm cũ chưa có cảm biến pH).
  final double ph;
  final double pumpCurrent;
  final bool pumpRunning;
  final int rssi;
  final DateTime timestamp;

  factory SensorSnapshot.empty() => SensorSnapshot(
        temperature: 0,
        tds: 0,
        turbidity: 0,
        waterLevel: 0,
        flowRate: 0,
        pumpCurrent: 0,
        pumpRunning: false,
        rssi: -100,
        timestamp: DateTime.fromMillisecondsSinceEpoch(0),
      );

  factory SensorSnapshot.fromJson(Map<String, dynamic> json) {
    double number(String key, double fallback) {
      final Object? value = json[key];
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? fallback;
    }

    bool boolean(String key) {
      final Object? value = json[key];
      if (value is bool) return value;
      if (value is num) return value >= 0.5;
      final String text = value?.toString().trim().toLowerCase() ?? '';
      return text == 'true' || text == '1' || text == 'on';
    }

    return SensorSnapshot(
      temperature: number('temperature', 0),
      tds: number('tds', 0),
      turbidity: number('turbidity', 0),
      waterLevel: number('waterLevel', number('depth', 0)),
      flowRate: number('flowRate', number('flow', 0)),
      ph: number('ph', double.nan),
      pumpCurrent: number('pumpCurrent', number('current', 0)),
      pumpRunning: boolean('pumpRunning') || boolean('pump'),
      rssi: number('rssi', -100).round(),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  SensorSnapshot copyWith({
    double? temperature,
    double? tds,
    double? turbidity,
    double? waterLevel,
    double? flowRate,
    double? ph,
    double? pumpCurrent,
    bool? pumpRunning,
    int? rssi,
    DateTime? timestamp,
  }) {
    return SensorSnapshot(
      temperature: temperature ?? this.temperature,
      tds: tds ?? this.tds,
      turbidity: turbidity ?? this.turbidity,
      waterLevel: waterLevel ?? this.waterLevel,
      flowRate: flowRate ?? this.flowRate,
      ph: ph ?? this.ph,
      pumpCurrent: pumpCurrent ?? this.pumpCurrent,
      pumpRunning: pumpRunning ?? this.pumpRunning,
      rssi: rssi ?? this.rssi,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
