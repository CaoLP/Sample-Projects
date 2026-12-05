enum AlertSeverity { info, warning, critical }

class AlertItem {
  const AlertItem({
    required this.id,
    required this.stationId,
    required this.title,
    required this.message,
    required this.severity,
    required this.createdAt,
    this.resolved = false,
  });

  final String id;
  final String stationId;
  final String title;
  final String message;
  final AlertSeverity severity;
  final DateTime createdAt;
  final bool resolved;

  AlertItem copyWith({bool? resolved}) {
    return AlertItem(
      id: id,
      stationId: stationId,
      title: title,
      message: message,
      severity: severity,
      createdAt: createdAt,
      resolved: resolved ?? this.resolved,
    );
  }
}
