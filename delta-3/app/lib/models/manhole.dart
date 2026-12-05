/// Hố ga thụ động v4.1 (lớp 2 – Chặn tận gốc). Phần thủy lực không dùng điện;
/// nút cảm biến chỉ báo: giỏ rác đầy bao nhiêu % và ống đo triều có nước hay chưa.
class Manhole {
  const Manhole({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.basketPct = 0,
    this.tide = false,
    this.online = false,
    this.updatedAt,
  });

  static const double basketFullPct = 75;

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double basketPct;
  /// true: triều đã dâng vào cống chính, 2 đường thoát đang đóng một chiều.
  final bool tide;
  final bool online;
  final DateTime? updatedAt;

  bool get needsCleaning => basketPct >= basketFullPct;

  String get statusLabel {
    if (!online) return 'Mất kết nối';
    if (tide) return 'Triều dâng – van đã đóng';
    if (needsCleaning) return 'Giỏ rác cần dọn';
    return 'Hoạt động bình thường';
  }

  Manhole copyWith({double? basketPct, bool? tide, bool? online, DateTime? updatedAt}) {
    return Manhole(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      basketPct: basketPct ?? this.basketPct,
      tide: tide ?? this.tide,
      online: online ?? this.online,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
