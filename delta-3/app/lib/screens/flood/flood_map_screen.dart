import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../models/flood_beacon.dart';
import '../../models/manhole.dart';
import '../../models/station.dart';
import '../../services/flood_grid.dart';
import '../manhole/manhole_screen.dart';
import '../settings/settings_screen.dart';
import '../station/station_detail_screen.dart';

/// Màu theo độ sâu ngập (cm): vàng nhạt → cam → đỏ.
Color floodColor(double depthCm) {
  if (depthCm >= FloodBeacon.dangerCm) return const Color(0xFFE5383B);
  if (depthCm >= 20) return const Color(0xFFF77F00);
  if (depthCm >= FloodBeacon.warnCm) return const Color(0xFFFCBF49);
  return const Color(0xFF8ECAE6);
}

Color beaconColor(FloodBeacon b) {
  if (!b.online) return AppColors.muted;
  return const <Color>[AppColors.success, AppColors.warning, AppColors.danger][b.level];
}

/// Lớp 3 – Bản đồ ngập trên đất liền dựng từ độ sâu nước các hộp cứu hộ đo được,
/// kèm trạng thái hố ga (lớp 2) và trạm quan trắc (lớp 1).
class FloodMapScreen extends StatefulWidget {
  const FloodMapScreen({super.key});

  @override
  State<FloodMapScreen> createState() => _FloodMapScreenState();
}

class _FloodMapScreenState extends State<FloodMapScreen> {
  final MapController _map = MapController();
  bool _showFlood = true, _showManholes = true, _showStations = true;
  String _gridKey = '';
  List<FloodCell> _cells = const <FloodCell>[];

  List<FloodCell> _grid(List<FloodBeacon> beacons) {
    final String key = beacons
        .map((FloodBeacon b) => '${b.id}${b.online}${b.depthCm.toStringAsFixed(0)}${b.latitude}${b.longitude}')
        .join('|');
    if (key != _gridKey) {
      _gridKey = key;
      _cells = buildFloodGrid(beacons);
    }
    return _cells;
  }

  LatLng _center(AppController c) {
    if (c.beacons.isEmpty) return LatLng(c.selectedStation.latitude, c.selectedStation.longitude);
    final double lat = c.beacons.map((FloodBeacon b) => b.latitude).reduce((a, b) => a + b) / c.beacons.length;
    final double lng = c.beacons.map((FloodBeacon b) => b.longitude).reduce((a, b) => a + b) / c.beacons.length;
    return LatLng(lat, lng);
  }

  Future<void> _goToMe() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw StateError('Dịch vụ vị trí đang tắt.');
      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
        throw StateError('Ứng dụng chưa được cấp quyền vị trí.');
      }
      final Position pos = await Geolocator.getCurrentPosition();
      _map.move(LatLng(pos.latitude, pos.longitude), 15);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))));
    }
  }

  void _showBeacon(FloodBeacon b) {
    _map.move(LatLng(b.latitude, b.longitude), 16);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _Sheet(
        icon: Icons.emergency_share_rounded,
        color: beaconColor(b),
        title: b.name,
        badge: b.levelLabel,
        lines: <String>[
          b.online ? 'Độ sâu nước mặt đường: ${b.depthCm.toStringAsFixed(0)} cm' : 'Chưa nhận dữ liệu từ hộp',
          'Đèn tháp: ${!b.online ? '--' : const <String>['XANH chớp', 'VÀNG nháy 1 Hz + còi thưa', 'ĐỎ nháy 2 Hz + còi'][b.level]}',
          if (b.sos) 'Người dân vừa bấm SOS tại hộp này',
          if (b.updatedAt != null) 'Cập nhật lúc ${_hm(b.updatedAt!)}',
          b.level == 2 ? 'Khuyến cáo: KHÔNG đi qua, xe máy dễ chết máy.' : b.level == 1 ? 'Khuyến cáo: đi chậm, tránh nếu có thể.' : 'Đường đi lại bình thường.',
        ],
      ),
    );
  }

  void _showManhole(Manhole m) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) => _Sheet(
        icon: Icons.filter_alt_rounded,
        color: _manholeColor(m),
        title: m.name,
        badge: m.statusLabel,
        lines: <String>[
          'Giỏ rác: ${m.online ? '${m.basketPct.toStringAsFixed(0)}%' : '--'}',
          'Ống đo triều: ${!m.online ? '--' : m.tide ? 'đã có nước – van mỏ vịt và cửa lật đang đóng' : 'khô – thoát nước bình thường'}',
          if (m.updatedAt != null) 'Cập nhật lúc ${_hm(m.updatedAt!)}',
        ],
        action: TextButton.icon(
          onPressed: () {
            Navigator.pop(ctx);
            Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ManholeScreen()));
          },
          icon: const Icon(Icons.list_alt_rounded),
          label: const Text('Xem tất cả hố ga'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = context.watch<AppController>();
    final List<FloodCell> cells = _showFlood ? _grid(c.beacons) : const <FloodCell>[];
    final List<FloodBeacon> sorted = c.beacons.where((FloodBeacon b) => b.online).toList()
      ..sort((FloodBeacon a, FloodBeacon b) => b.depthCm.compareTo(a.depthCm));
    final FloodBeacon? deepest = c.deepestBeacon;

    return Stack(
      children: <Widget>[
        FlutterMap(
          mapController: _map,
          options: MapOptions(initialCenter: _center(c), initialZoom: 15),
          children: <Widget>[
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'vn.delta3.app',
            ),
            if (_showFlood)
              PolygonLayer(
                polygons: cells
                    .map((FloodCell cell) => Polygon(
                          points: cell.corners,
                          color: floodColor(cell.depthCm).withValues(alpha: 0.42),
                          borderStrokeWidth: 0,
                        ))
                    .toList(),
              ),
            if (_showStations)
              MarkerLayer(
                markers: c.stations
                    .map((Station s) => Marker(
                          point: LatLng(s.latitude, s.longitude),
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute<void>(builder: (_) => StationDetailScreen(station: s))),
                            child: const _Pin(icon: Icons.water_drop_rounded, color: AppColors.blue),
                          ),
                        ))
                    .toList(),
              ),
            if (_showManholes)
              MarkerLayer(
                markers: c.manholes
                    .map((Manhole m) => Marker(
                          point: LatLng(m.latitude, m.longitude),
                          width: 38,
                          height: 38,
                          child: GestureDetector(
                            onTap: () => _showManhole(m),
                            child: _Pin(icon: Icons.filter_alt_rounded, color: _manholeColor(m), square: true),
                          ),
                        ))
                    .toList(),
              ),
            MarkerLayer(
              markers: c.beacons
                  .map((FloodBeacon b) => Marker(
                        point: LatLng(b.latitude, b.longitude),
                        width: 64,
                        height: 64,
                        child: GestureDetector(onTap: () => _showBeacon(b), child: _BeaconPin(beacon: b)),
                      ))
                  .toList(),
            ),
          ],
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 96),
            child: Column(
              children: <Widget>[
                _Panel(
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: (deepest == null ? AppColors.blue : beaconColor(deepest)).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.flood_rounded,
                            color: deepest == null ? AppColors.blue : beaconColor(deepest)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(children: <Widget>[
                              const Text('Bản đồ ngập',
                                  style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w900)),
                              if (c.demoMode) ...<Widget>[const SizedBox(width: 6), const _Tag('MÔ PHỎNG')],
                            ]),
                            Text(
                              deepest == null
                                  ? 'Chưa có dữ liệu hộp cứu hộ'
                                  : 'Sâu nhất ${deepest.depthCm.toStringAsFixed(0)} cm · ${c.beaconsInDanger} điểm nguy hiểm'
                                      '${c.beaconsSos > 0 ? ' · ${c.beaconsSos} SOS' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      IconButton(onPressed: _goToMe, icon: const Icon(Icons.my_location_rounded)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: <Widget>[
                    _Toggle(label: 'Vùng ngập', icon: Icons.layers_rounded, on: _showFlood, onTap: () => setState(() => _showFlood = !_showFlood)),
                    _Toggle(label: 'Hố ga', icon: Icons.filter_alt_rounded, on: _showManholes, onTap: () => setState(() => _showManholes = !_showManholes)),
                    _Toggle(label: 'Trạm quan trắc', icon: Icons.water_drop_rounded, on: _showStations, onTap: () => setState(() => _showStations = !_showStations)),
                  ]),
                ),
                if (deepest == null) ...<Widget>[
                  const SizedBox(height: 8),
                  _Panel(
                    child: Row(children: <Widget>[
                      const Icon(Icons.info_outline_rounded, color: AppColors.blue),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Hộp cứu hộ gửi độ sâu nước qua LoRa → gateway → MQTT. Chưa có thiết bị thì bật Chế độ mô phỏng để xem thử.',
                          style: TextStyle(color: AppColors.text, fontSize: 12, height: 1.35),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
                        child: const Text('Cài đặt'),
                      ),
                    ]),
                  ),
                ],
                const Spacer(),
                if (sorted.isNotEmpty)
                  SizedBox(
                    height: 66,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: sorted.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (BuildContext context, int i) => _BeaconChip(beacon: sorted[i], onTap: () => _showBeacon(sorted[i])),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(children: <Widget>[
                  const _Panel(dense: true, child: _Legend()),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(12)),
                    child: const Text('© OpenStreetMap', style: TextStyle(color: AppColors.muted, fontSize: 8.5, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Color _manholeColor(Manhole m) {
  if (!m.online) return AppColors.muted;
  if (m.tide) return const Color(0xFF3A86FF);
  if (m.needsCleaning) return AppColors.warning;
  return AppColors.teal;
}

String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.dense = false});
  final Widget child;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: dense ? const EdgeInsets.symmetric(horizontal: 12, vertical: 9) : const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[BoxShadow(color: AppColors.navy.withValues(alpha: 0.14), blurRadius: 22, offset: const Offset(0, 8))],
      ),
      child: child,
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFFFF1D6), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(color: Color(0xFFB26A00), fontSize: 9.5, fontWeight: FontWeight.w900)),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.icon, required this.on, required this.onTap});
  final String label;
  final IconData icon;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: on,
        onSelected: (_) => onTap(),
        avatar: Icon(icon, size: 16, color: on ? AppColors.navy : AppColors.muted),
        label: Text(label),
        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? AppColors.navy : AppColors.muted),
        showCheckmark: false,
        backgroundColor: Colors.white.withValues(alpha: 0.92),
        selectedColor: const Color(0xFFD8F8F2),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.icon, required this.color, this.square = false});
  final IconData icon;
  final Color color;
  final bool square;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(10) : null,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: <BoxShadow>[BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Icon(icon, color: Colors.white, size: 19),
    );
  }
}

class _BeaconPin extends StatelessWidget {
  const _BeaconPin({required this.beacon});
  final FloodBeacon beacon;

  @override
  Widget build(BuildContext context) {
    final Color color = beaconColor(beacon);
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        if (beacon.sos)
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.danger, width: 3)),
          ),
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: <BoxShadow>[BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 12, offset: const Offset(0, 5))],
          ),
          alignment: Alignment.center,
          child: Text(
            beacon.online ? beacon.depthCm.toStringAsFixed(0) : '--',
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, height: 1),
          ),
        ),
        if (beacon.sos)
          Positioned(
            top: 0,
            right: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(6)),
              child: const Text('SOS', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
            ),
          ),
      ],
    );
  }
}

class _BeaconChip extends StatelessWidget {
  const _BeaconChip({required this.beacon, required this.onTap});
  final FloodBeacon beacon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = beaconColor(beacon);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
        ),
        child: Row(children: <Widget>[
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(beacon.id, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w900, fontSize: 13)),
                Text('${beacon.depthCm.toStringAsFixed(0)} cm · ${beacon.levelLabel}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Container(width: 12, height: 12, decoration: BoxDecoration(color: c.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 4),
          Text(t, style: const TextStyle(color: AppColors.text, fontSize: 10, fontWeight: FontWeight.w700)),
        ]);
    return Wrap(spacing: 10, children: <Widget>[
      item(floodColor(5), '< 10 cm'),
      item(floodColor(15), '10–20'),
      item(floodColor(25), '20–30'),
      item(floodColor(35), '≥ 30 cm'),
    ]);
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.icon, required this.color, required this.title, required this.badge, required this.lines, this.action});
  final IconData icon;
  final Color color;
  final String title;
  final String badge;
  final List<String> lines;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 16),
            Row(children: <Widget>[
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: const TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w900))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                child: Text(badge, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ]),
            const SizedBox(height: 14),
            ...lines.map((String l) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• $l', style: const TextStyle(color: AppColors.text, fontSize: 13.5, height: 1.35)),
                )),
            if (action != null) Align(alignment: Alignment.centerRight, child: action!),
          ],
        ),
      ),
    );
  }
}
