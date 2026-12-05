import 'package:aqua_sentinel_ai/models/flood_beacon.dart';
import 'package:aqua_sentinel_ai/services/flood_grid.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const FloodBeacon deep = FloodBeacon(
      id: 'B01', name: 'B01', latitude: 16.06, longitude: 108.21, depthCm: 40, online: true);
  const FloodBeacon dry = FloodBeacon(
      id: 'B02', name: 'B02', latitude: 16.06, longitude: 108.215, depthCm: 0, online: true);

  test('ô gần hộp ngập sâu hơn ô gần hộp khô, không vượt độ sâu lớn nhất', () {
    final cells = buildFloodGrid(<FloodBeacon>[deep, dry]);
    expect(cells, isNotEmpty);
    double d2(FloodCell c) =>
        (c.center.latitude - 16.06) * (c.center.latitude - 16.06) +
        (c.center.longitude - 108.21) * (c.center.longitude - 108.21);
    final FloodCell nearDeep = cells.reduce((a, b) => d2(a) < d2(b) ? a : b);
    expect(nearDeep.depthCm, greaterThan(20));
    expect(cells.every((c) => c.depthCm <= 40.0001), isTrue);
  });

  test('hộp mất kết nối không được dùng để vẽ', () {
    expect(buildFloodGrid(<FloodBeacon>[deep.copyWith(online: false)]), isEmpty);
  });

  test('mức cảnh báo theo ngưỡng 10 cm và 30 cm', () {
    expect(deep.copyWith(depthCm: 5).level, 0);
    expect(deep.copyWith(depthCm: 10).level, 1);
    expect(deep.copyWith(depthCm: 30).level, 2);
  });
}
