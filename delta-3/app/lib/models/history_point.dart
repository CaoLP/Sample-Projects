class HistoryPoint {
  const HistoryPoint({
    required this.time,
    required this.temperature,
    required this.tds,
    required this.turbidity,
    required this.waterLevel,
    required this.flowRate,
    this.ph = double.nan,
  });

  final DateTime time;
  final double temperature;
  final double tds;
  final double turbidity;
  final double waterLevel;
  final double flowRate;
  final double ph;

  double valueOf(String metric) {
    switch (metric) {
      case 'tds':
        return tds;
      case 'turbidity':
        return turbidity;
      case 'waterLevel':
        return waterLevel;
      case 'flowRate':
        return flowRate;
      case 'ph':
        return ph;
      case 'temperature':
      default:
        return temperature;
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'time': time.toIso8601String(),
        'temperature': temperature,
        'tds': tds,
        'turbidity': turbidity,
        'waterLevel': waterLevel,
        'flowRate': flowRate,
        if (ph.isFinite) 'ph': ph,
      };

  factory HistoryPoint.fromJson(Map<String, dynamic> json) {
    double number(String key) {
      final Object? value = json[key];
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return HistoryPoint(
      time: DateTime.tryParse(json['time']?.toString() ?? '') ?? DateTime.now(),
      temperature: number('temperature'),
      tds: number('tds'),
      turbidity: number('turbidity'),
      waterLevel: number('waterLevel'),
      flowRate: number('flowRate'),
      ph: json['ph'] == null ? double.nan : number('ph'),
    );
  }
}
