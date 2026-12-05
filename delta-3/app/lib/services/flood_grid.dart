import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/flood_beacon.dart';

/// Một ô của bản đồ ngập: tâm, nửa cạnh (độ) và độ sâu ước tính (cm).
class FloodCell {
  const FloodCell(this.center, this.halfLat, this.halfLng, this.depthCm);
  final LatLng center;
  final double halfLat;
  final double halfLng;
  final double depthCm;

  List<LatLng> get corners => <LatLng>[
        LatLng(center.latitude - halfLat, center.longitude - halfLng),
        LatLng(center.latitude - halfLat, center.longitude + halfLng),
        LatLng(center.latitude + halfLat, center.longitude + halfLng),
        LatLng(center.latitude + halfLat, center.longitude - halfLng),
      ];
}

/// Nội suy độ sâu ngập giữa các hộp cứu hộ bằng nghịch đảo khoảng cách (IDW, mũ 2).
/// Chỉ tô các ô nằm trong [reachM] mét quanh ít nhất một hộp, vì xa hơn thì không có số đo.
/// shortcut: IDW không biết cao độ địa hình; khi có bản đồ cao độ (DEM) nên hiệu chỉnh theo độ trũng.
List<FloodCell> buildFloodGrid(
  List<FloodBeacon> beacons, {
  double cellM = 40,
  double reachM = 350,
  double minDepthCm = 3,
}) {
  final List<FloodBeacon> live = beacons.where((FloodBeacon b) => b.online).toList();
  if (live.isEmpty) return const <FloodCell>[];
  const Distance dist = Distance();

  double minLat = live.first.latitude, maxLat = minLat;
  double minLng = live.first.longitude, maxLng = minLng;
  for (final FloodBeacon b in live) {
    minLat = math.min(minLat, b.latitude);
    maxLat = math.max(maxLat, b.latitude);
    minLng = math.min(minLng, b.longitude);
    maxLng = math.max(maxLng, b.longitude);
  }
  const double mPerDegLat = 111320;
  final double mPerDegLng = mPerDegLat * math.cos((minLat + maxLat) / 2 * math.pi / 180);
  final double padLat = reachM / mPerDegLat, padLng = reachM / mPerDegLng;
  final double stepLat = cellM / mPerDegLat, stepLng = cellM / mPerDegLng;

  final List<FloodCell> cells = <FloodCell>[];
  for (double lat = minLat - padLat; lat <= maxLat + padLat; lat += stepLat) {
    for (double lng = minLng - padLng; lng <= maxLng + padLng; lng += stepLng) {
      final LatLng p = LatLng(lat, lng);
      double wSum = 0, vSum = 0, nearest = double.infinity;
      for (final FloodBeacon b in live) {
        final double d = math.max(dist(p, LatLng(b.latitude, b.longitude)), 1.0);
        nearest = math.min(nearest, d);
        final double w = 1 / (d * d);
        wSum += w;
        vSum += w * b.depthCm;
      }
      if (nearest > reachM) continue;
      // Mờ dần ở rìa vùng có số đo để không vẽ ngập "tưởng tượng" ở xa.
      final double fade = 1 - math.pow(nearest / reachM, 2).toDouble();
      final double depth = vSum / wSum * fade;
      if (depth >= minDepthCm) {
        cells.add(FloodCell(p, stepLat / 2, stepLng / 2, depth));
      }
    }
  }
  return cells;
}
