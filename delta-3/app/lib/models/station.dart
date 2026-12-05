import 'sensor_snapshot.dart';

class Station {
  const Station({
    required this.id,
    required this.name,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.snapshot,
    required this.score,
    required this.online,
  });

  final String id;
  final String name;
  final String locationName;
  final double latitude;
  final double longitude;
  final SensorSnapshot snapshot;
  final double score;
  final bool online;

  String get level {
    if (!online) return 'Mất kết nối';
    if (score >= 80) return 'Tốt';
    if (score >= 60) return 'Cảnh báo';
    return 'Nguy cơ';
  }

  Station copyWith({
    SensorSnapshot? snapshot,
    double? score,
    bool? online,
  }) {
    return Station(
      id: id,
      name: name,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      snapshot: snapshot ?? this.snapshot,
      score: score ?? this.score,
      online: online ?? this.online,
    );
  }
}
