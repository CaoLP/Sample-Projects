import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../models/sensor_snapshot.dart';
import '../../models/station.dart';
import '../ai/ai_assistant_screen.dart';
import '../pump/pump_screen.dart';
import '../report/report_screen.dart';

class StationDetailScreen extends StatefulWidget {
  const StationDetailScreen({required this.station, super.key});

  final Station station;

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  Future<void> _call() async {
    final Uri uri = Uri(scheme: 'tel', path: AppConstants.hotline);
    final bool opened = await launchUrl(uri);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể mở ứng dụng gọi điện.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        final Station current = controller.stations.isEmpty
            ? widget.station
            : controller.stations.firstWhere(
                (Station item) => item.id == widget.station.id,
                orElse: () => widget.station,
              );
        final SensorSnapshot snapshot = current.snapshot;
        final bool hasData = current.online && controller.hasTelemetry;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              current.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            actions: <Widget>[
              IconButton(
                onPressed: _call,
                icon: const Icon(Icons.call_rounded),
                tooltip: 'Gọi khẩn cấp',
              ),
              IconButton(
                onPressed: () => launchUrl(
                  Uri.parse(
                    'https://www.openstreetmap.org/?mlat=${current.latitude}&mlon=${current.longitude}#map=15/${current.latitude}/${current.longitude}',
                  ),
                ),
                icon: const Icon(Icons.public_rounded),
                tooltip: 'Mở bản đồ',
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              children: <Widget>[
                _StationHero(station: current, hasData: hasData),
                const SizedBox(height: 18),
                _QualityOverview(station: current, hasData: hasData),
                const SizedBox(height: 22),
                const _TitleBlock(
                  title: 'Dữ liệu quan trắc',
                  subtitle: 'Các giá trị nhận từ ESP32 qua MQTT',
                ),
                const SizedBox(height: 12),
                _SensorGrid(snapshot: snapshot, hasData: hasData),
                const SizedBox(height: 22),
                _LiveConnectionCard(
                  controller: controller,
                  station: current,
                  hasData: hasData,
                ),
                const SizedBox(height: 22),
                const _TitleBlock(
                  title: 'Tác vụ tại trạm',
                  subtitle: 'Phân tích, phản ánh và nghiệp vụ quản lý',
                ),
                const SizedBox(height: 12),
                _ActionGrid(
                  canControlPump: controller.canControlPump,
                  onAi: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AiAssistantScreen(),
                    ),
                  ),
                  onReport: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ReportScreen(),
                    ),
                  ),
                  onPump: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PumpScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StationHero extends StatelessWidget {
  const _StationHero({
    required this.station,
    required this.hasData,
  });

  final Station station;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final double rawScore = station.score.toDouble();
    final double score =
        hasData && rawScore.isFinite ? rawScore.clamp(0.0, 100.0) : 0.0;

    final Color stateColor = !hasData
        ? Colors.white70
        : score >= 80
            ? AppColors.mint
            : score >= 60
                ? const Color(0xFFFFD166)
                : const Color(0xFFFF8AA0);

    return SizedBox(
      height: 230,
      child: Container(
        padding: const EdgeInsets.all(20),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF032D52),
              Color(0xFF087EA0),
              Color(0xFF09AA88),
            ],
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.blue.withValues(alpha: 0.24),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned(
              right: -12,
              bottom: -12,
              child: Opacity(
                opacity: 0.30,
                child: Image.asset(
                  'assets/images/delta3_mark.png',
                  width: 180,
                  height: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (
                    BuildContext context,
                    Object error,
                    StackTrace? stackTrace,
                  ) {
                    return const Icon(
                      Icons.water_drop_rounded,
                      color: Colors.white24,
                      size: 130,
                    );
                  },
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 58,
                      height: 58,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Image.asset(
                        'assets/images/delta3_mark.png',
                        fit: BoxFit.contain,
                        errorBuilder: (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return const Icon(
                            Icons.water_drop_rounded,
                            color: Colors.white,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            station.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            station.locationName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.76),
                              fontSize: 11.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: <Widget>[
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: stateColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasData
                            ? 'Đang nhận dữ liệu trực tiếp'
                            : 'Đang chờ bản tin MQTT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      hasData ? '${score.toStringAsFixed(0)} điểm' : '-- điểm',
                      style: TextStyle(
                        color: stateColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QualityOverview extends StatelessWidget {
  const _QualityOverview({required this.station, required this.hasData});

  final Station station;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final double score = hasData ? station.score.clamp(0, 100).toDouble() : 0;
    final String title = !hasData
        ? 'Chưa có dữ liệu'
        : score >= 80
            ? 'Chất lượng nước tốt'
            : score >= 60
                ? 'Cần chú ý'
                : 'Nguy cơ ô nhiễm';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CircularProgressIndicator(
                  value: hasData ? score / 100 : 0,
                  strokeWidth: 9,
                  backgroundColor: AppColors.border,
                  color: AppColors.teal,
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  hasData ? score.toStringAsFixed(0) : '--',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Đánh giá tổng hợp',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasData
                      ? 'Điểm được tính từ các thông số môi trường đang nhận.'
                      : 'Trang vẫn sẵn sàng và sẽ cập nhật ngay khi ESP32 gửi dữ liệu.',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
        ),
      ],
    );
  }
}

class _SensorGrid extends StatelessWidget {
  const _SensorGrid({
    required this.snapshot,
    required this.hasData,
  });

  final SensorSnapshot snapshot;
  final bool hasData;

  String _value(double number, int decimals) {
    if (!hasData || !number.isFinite) {
      return '--';
    }

    return number.toStringAsFixed(decimals);
  }

  @override
  Widget build(BuildContext context) {
    final List<_StationMetricData> items = <_StationMetricData>[
      _StationMetricData(
        title: 'Nhiệt độ',
        value: _value(snapshot.temperature, 1),
        unit: '°C',
        icon: Icons.thermostat_rounded,
        color: const Color(0xFFFF7657),
        status: hasData ? 'Dữ liệu ESP32' : 'Chờ MQTT',
      ),
      _StationMetricData(
        title: 'Độ đục',
        value: _value(snapshot.turbidity, 1),
        unit: 'NTU',
        icon: Icons.opacity_rounded,
        color: const Color(0xFF158AC9),
        status: hasData ? 'Dữ liệu ESP32' : 'Chờ MQTT',
      ),
      _StationMetricData(
        title: 'TDS',
        value: _value(snapshot.tds, 0),
        unit: 'ppm',
        icon: Icons.science_rounded,
        color: const Color(0xFF7259D9),
        status: hasData ? 'Dữ liệu ESP32' : 'Chờ MQTT',
      ),
      _StationMetricData(
        title: 'Mực nước',
        value: _value(snapshot.waterLevel, 0),
        unit: 'cm',
        icon: Icons.waves_rounded,
        color: AppColors.teal,
        status: hasData ? 'Dữ liệu ESP32' : 'Chờ MQTT',
      ),
      _StationMetricData(
        title: 'Lưu lượng',
        value: _value(snapshot.flowRate, 1),
        unit: 'L/phút',
        icon: Icons.speed_rounded,
        color: const Color(0xFF2072D5),
        status: hasData ? 'Dữ liệu ESP32' : 'Chờ MQTT',
      ),
      _StationMetricData(
        title: 'Độ pH',
        value: _value(snapshot.ph, 1),
        unit: '',
        icon: Icons.science_outlined,
        color: const Color(0xFF2A9D8F),
        status: !hasData
            ? 'Chờ MQTT'
            : snapshot.ph.isFinite
                ? 'Dữ liệu ESP32'
                : 'Chưa lắp cảm biến pH',
      ),
      _StationMetricData(
        title: 'Bơm nước',
        value: hasData ? (snapshot.pumpRunning ? 'ON' : 'OFF') : '--',
        unit: '',
        icon: Icons.settings_input_component_rounded,
        color: hasData && snapshot.pumpRunning
            ? AppColors.success
            : AppColors.muted,
        status: hasData ? 'Trạng thái ESP32' : 'Chờ MQTT',
      ),
    ];

    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        const double spacing = 12;
        final bool useTwoColumns = constraints.maxWidth >= 330;
        final double itemWidth = useTwoColumns
            ? (constraints.maxWidth - spacing) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.asMap().entries.map(
            (MapEntry<int, _StationMetricData> e) {
              final _StationMetricData item = e.value;
              final bool lastOdd = useTwoColumns && items.length.isOdd && e.key == items.length - 1;
              return SizedBox(
                width: lastOdd ? constraints.maxWidth : itemWidth,
                height: 166,
                child: _StationMetricCard(data: item),
              );
            },
          ).toList(),
        );
      },
    );
  }
}

class _StationMetricData {
  const _StationMetricData({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    required this.status,
  });

  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;
  final String status;
}

class _StationMetricCard extends StatelessWidget {
  const _StationMetricCard({required this.data});

  final _StationMetricData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.055),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  data.icon,
                  color: data.color,
                  size: 23,
                ),
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: data.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      data.value,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 25,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.7,
                      ),
                    ),
                    if (data.unit.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 5),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          data.unit,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Text(
            data.status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: data.color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveConnectionCard extends StatelessWidget {
  const _LiveConnectionCard({
    required this.controller,
    required this.station,
    required this.hasData,
  });

  final AppController controller;
  final Station station;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          _InfoRow(
            icon: Icons.cloud_done_rounded,
            label: 'Kết nối MQTT',
            value: controller.mqttConnected ? 'Đã kết nối' : 'Chưa kết nối',
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.sensors_rounded,
            label: 'Trạng thái trạm',
            value: hasData ? 'Đang truyền dữ liệu' : 'Đang chờ dữ liệu',
          ),
          const Divider(height: 24),
          _InfoRow(
            icon: Icons.schedule_rounded,
            label: 'Cập nhật cuối',
            value: hasData
                ? '${station.snapshot.timestamp.hour.toString().padLeft(2, '0')}:${station.snapshot.timestamp.minute.toString().padLeft(2, '0')}:${station.snapshot.timestamp.second.toString().padLeft(2, '0')}'
                : '--:--:--',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, color: AppColors.blue, size: 22),
        const SizedBox(width: 11),
        Expanded(
          flex: 5,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          flex: 4,
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({
    required this.canControlPump,
    required this.onAi,
    required this.onReport,
    required this.onPump,
  });

  final bool canControlPump;
  final VoidCallback onAi;
  final VoidCallback onReport;
  final VoidCallback onPump;

  @override
  Widget build(BuildContext context) {
    final List<_ActionSpec> actions = <_ActionSpec>[
      _ActionSpec(
        icon: Icons.smart_toy_rounded,
        label: 'DELTA AI',
        color: const Color(0xFF7259D9),
        onTap: onAi,
      ),
      _ActionSpec(
        icon: Icons.photo_camera_rounded,
        label: 'Gửi phản ánh',
        color: const Color(0xFFFF7657),
        onTap: onReport,
      ),
      if (canControlPump)
        _ActionSpec(
          icon: Icons.plumbing_rounded,
          label: 'Máy bơm',
          color: AppColors.teal,
          onTap: onPump,
        ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = actions.length == 3
            ? (constraints.maxWidth - 20) / 3
            : (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: actions
              .map(
                (_ActionSpec action) => SizedBox(
                  width: width,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: action.onTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: 104,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: action.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(action.icon, color: action.color),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              action.label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _ActionSpec {
  const _ActionSpec({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}
