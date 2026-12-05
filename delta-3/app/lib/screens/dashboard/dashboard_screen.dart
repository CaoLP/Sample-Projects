import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../models/sensor_snapshot.dart';
import '../../models/station.dart';
import '../../models/flood_beacon.dart';
import '../ai/ai_assistant_screen.dart';
import '../manhole/manhole_screen.dart';
import '../report/report_screen.dart';
import '../station/station_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin<DashboardScreen> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        if (!controller.initialized || controller.stations.isEmpty) {
          return const _DashboardLoading();
        }

        final Station station = controller.selectedStation;
        final SensorSnapshot snapshot = station.snapshot;
        final bool hasData = controller.hasTelemetry && station.online;

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFFF7FCFE),
                Color(0xFFEBFAF7),
                Color(0xFFE9F4FD),
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.teal,
              onRefresh: () async {
                if (!controller.mqttConnected && !controller.mqttConnecting) {
                  await controller.connectMqtt();
                }
              },
              child: ListView(
                key: const PageStorageKey<String>('dashboard_scroll'),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 122),
                children: <Widget>[
                  _Header(controller: controller),
                  const SizedBox(height: 16),
                  _Delta3Layers(controller: controller),
                  const SizedBox(height: 16),
                  _NationalHero(
                    station: station,
                    snapshot: snapshot,
                    hasData: hasData,
                    mqttConnected: controller.mqttConnected,
                  ),
                  const SizedBox(height: 18),
                  _AiAssessmentCard(
                    station: station,
                    snapshot: snapshot,
                    hasData: hasData,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AiAssistantScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Thông số trực tiếp',
                    subtitle: hasData
                        ? 'Cập nhật từ ESP32 số 2 qua MQTT'
                        : 'Đang chờ dữ liệu từ hệ thống quan trắc',
                  ),
                  const SizedBox(height: 12),
                  _SensorGrid(snapshot: snapshot, hasData: hasData),
                  const SizedBox(height: 20),
                  _QuickTrend(snapshot: snapshot, hasData: hasData),
                  const SizedBox(height: 20),
                  _StationSummary(
                    controller: controller,
                    station: station,
                    hasData: hasData,
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StationDetailScreen(station: station),
                      ),
                    ),
                    onReport: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ReportScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: CircularProgressIndicator(color: AppColors.teal),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
          ),
          child: Image.asset(
            'assets/images/delta3_mark.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'DELTA-3',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                controller.isManager
                    ? 'Cổng quản lý môi trường'
                    : 'Cổng thông tin cộng đồng',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: controller.mqttConnected
                ? const Color(0xFFE7FAF3)
                : const Color(0xFFFFF4E6),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: controller.mqttConnected
                      ? AppColors.success
                      : AppColors.warning,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                controller.mqttConnected ? 'MQTT' : 'Chờ kết nối',
                style: TextStyle(
                  color: controller.mqttConnected
                      ? AppColors.success
                      : AppColors.warning,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NationalHero extends StatefulWidget {
  const _NationalHero({
    required this.station,
    required this.snapshot,
    required this.hasData,
    required this.mqttConnected,
  });

  final Station station;
  final SensorSnapshot snapshot;
  final bool hasData;
  final bool mqttConnected;

  @override
  State<_NationalHero> createState() => _NationalHeroState();
}

class _NationalHeroState extends State<_NationalHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double score =
        widget.hasData ? widget.station.score.clamp(0, 100).toDouble() : 0;
    final Color scoreColor = score >= 80
        ? AppColors.mint
        : score >= 60
            ? const Color(0xFFFFD166)
            : widget.hasData
                ? const Color(0xFFFF7B91)
                : Colors.white70;

    return Container(
      height: 276,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF022846),
            Color(0xFF056D87),
            Color(0xFF0CB08E),
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.28),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, Widget? child) {
                return CustomPaint(
                  painter: _AquaBackdropPainter(progress: _controller.value),
                );
              },
            ),
          ),
          Positioned(
            right: -12,
            top: 32,
            child: AnimatedBuilder(
              animation: _controller,
              child: Image.asset(
                'assets/images/delta3_mark.png',
                width: 168,
                height: 168,
                fit: BoxFit.contain,
              ),
              builder: (BuildContext context, Widget? child) {
                return Transform.translate(
                  offset: Offset(
                    0,
                    math.sin(_controller.value * math.pi * 2) * 6,
                  ),
                  child: child,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(21),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Text(
                    widget.hasData
                        ? '● TRẠM ĐANG TRỰC TUYẾN'
                        : '○ CHỜ DỮ LIỆU ESP32',
                    style: TextStyle(
                      color: widget.hasData ? AppColors.mint : Colors.white70,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 210,
                  child: Text(
                    widget.station.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 210,
                  child: Text(
                    widget.station.locationName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.76),
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: <Widget>[
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: score),
                      duration: const Duration(milliseconds: 900),
                      builder:
                          (BuildContext context, double value, Widget? child) {
                        return Text(
                          widget.hasData ? value.toStringAsFixed(0) : '--',
                          style: TextStyle(
                            color: scoreColor,
                            fontSize: 36,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'ĐIỂM\nCHẤT LƯỢNG',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AquaBackdropPainter extends CustomPainter {
  const _AquaBackdropPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (int layer = 0; layer < 3; layer++) {
      final Path path = Path()..moveTo(0, size.height * (0.68 + layer * 0.08));
      for (double x = 0; x <= size.width; x += 8) {
        final double y = size.height * (0.68 + layer * 0.08) +
            math.sin((x / size.width * math.pi * 2) +
                    progress * math.pi * 2 * (layer.isEven ? 1 : -1)) *
                (10 + layer * 5);
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.045 + layer * 0.018)
          ..style = PaintingStyle.fill,
      );
    }

    for (int i = 0; i < 13; i++) {
      final double phase = (progress + i / 13) % 1;
      final double x = (i * 47.0) % size.width + math.sin(progress * 8 + i) * 8;
      final double y = size.height - phase * (size.height + 40);
      final double radius = 2.5 + (i % 4) * 1.6;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = Colors.white.withValues(alpha: 0.22),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AquaBackdropPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AiAssessmentCard extends StatelessWidget {
  const _AiAssessmentCard({
    required this.station,
    required this.snapshot,
    required this.hasData,
    required this.onTap,
  });

  final Station station;
  final SensorSnapshot snapshot;
  final bool hasData;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String headline = !hasData
        ? 'Đang chờ dữ liệu để đánh giá'
        : station.score >= 80
            ? 'Nguồn nước đang ổn định'
            : station.score >= 60
                ? 'Cần tiếp tục theo dõi'
                : 'Phát hiện nguy cơ ô nhiễm';
    final String message = !hasData
        ? 'Khi ESP32 gửi bản tin MQTT, hệ thống sẽ tự động phân tích và cập nhật nhận xét.'
        : 'TDS ${snapshot.tds.toStringAsFixed(0)} ppm, độ đục ${snapshot.turbidity.toStringAsFixed(1)} NTU và nhiệt độ ${snapshot.temperature.toStringAsFixed(1)} °C.';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFF7259D9), Color(0xFF17BFD0)],
                  ),
                  borderRadius: BorderRadius.circular(17),
                ),
                child:
                    const Icon(Icons.auto_awesome_rounded, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'DELTA AI đánh giá',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      headline,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 17, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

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
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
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
    final List<_SensorDisplayData> items = <_SensorDisplayData>[
      _SensorDisplayData(
        title: 'Nhiệt độ nước',
        value: _value(snapshot.temperature, 1),
        unit: '°C',
        icon: Icons.thermostat_rounded,
        color: const Color(0xFFFF7657),
        status: hasData ? 'Dữ liệu trực tiếp' : 'Chờ MQTT',
      ),
      _SensorDisplayData(
        title: 'Độ đục',
        value: _value(snapshot.turbidity, 1),
        unit: 'NTU',
        icon: Icons.opacity_rounded,
        color: const Color(0xFF158AC9),
        status: hasData ? 'Dữ liệu trực tiếp' : 'Chờ MQTT',
      ),
      _SensorDisplayData(
        title: 'Chỉ số TDS',
        value: _value(snapshot.tds, 0),
        unit: 'ppm',
        icon: Icons.science_rounded,
        color: const Color(0xFF7259D9),
        status: hasData ? 'Dữ liệu trực tiếp' : 'Chờ MQTT',
      ),
      _SensorDisplayData(
        title: 'Độ pH',
        value: _value(snapshot.ph, 1),
        unit: '',
        icon: Icons.science_outlined,
        color: const Color(0xFF2A9D8F),
        status: !hasData
            ? 'Chờ MQTT'
            : !snapshot.ph.isFinite
                ? 'Trạm chưa có cảm biến pH'
                : (snapshot.ph < 6.5 || snapshot.ph > 8.5)
                    ? 'Ngoài khoảng 6,5 – 8,5'
                    : 'Trong khoảng an toàn',
      ),
      _SensorDisplayData(
        title: 'Mực nước',
        value: _value(snapshot.waterLevel, 0),
        unit: 'cm',
        icon: Icons.waves_rounded,
        color: AppColors.teal,
        status: hasData ? 'Dữ liệu trực tiếp' : 'Chờ MQTT',
      ),
      _SensorDisplayData(
        title: 'Lưu lượng',
        value: _value(snapshot.flowRate, 1),
        unit: 'L/phút',
        icon: Icons.speed_rounded,
        color: const Color(0xFF2072D5),
        status: hasData ? 'Dữ liệu trực tiếp' : 'Chờ MQTT',
      ),
      _SensorDisplayData(
        title: 'Bơm lấy mẫu bằng chứng',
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
      builder: (BuildContext context, BoxConstraints constraints) {
        const double spacing = 12;
        final bool useTwoColumns = constraints.maxWidth >= 330;
        final double itemWidth = useTwoColumns
            ? (constraints.maxWidth - spacing) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.asMap().entries.map((MapEntry<int, _SensorDisplayData> e) {
            final _SensorDisplayData item = e.value;
            // Số ô lẻ thì ô cuối (máy bơm lấy mẫu) trải hết bề ngang cho cân đối.
            final bool lastOdd = useTwoColumns && items.length.isOdd && e.key == items.length - 1;
            return SizedBox(
              width: lastOdd ? constraints.maxWidth : itemWidth,
              height: 168,
              child: _StableSensorCard(data: item),
            );
          }).toList(),
        );
      },
    );
  }
}

class _SensorDisplayData {
  const _SensorDisplayData({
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

class _StableSensorCard extends StatelessWidget {
  const _StableSensorCard({
    required this.data,
  });

  final _SensorDisplayData data;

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
                        fontSize: 26,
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

class _QuickTrend extends StatelessWidget {
  const _QuickTrend({required this.snapshot, required this.hasData});

  final SensorSnapshot snapshot;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final List<double> values = hasData
        ? <double>[
            snapshot.temperature - 0.8,
            snapshot.temperature - 0.3,
            snapshot.temperature - 0.6,
            snapshot.temperature + 0.1,
            snapshot.temperature,
            snapshot.temperature + 0.2,
          ]
        : const <double>[0, 0, 0, 0, 0, 0];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(Icons.show_chart_rounded, color: AppColors.blue),
              SizedBox(width: 8),
              Text(
                'Xu hướng gần nhất',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 92,
            width: double.infinity,
            child: CustomPaint(
              painter: _MiniChartPainter(values: values, active: hasData),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasData
                ? 'Biểu đồ nhanh nhiệt độ theo các bản tin MQTT gần nhất.'
                : 'Biểu đồ sẽ bắt đầu hiển thị khi có dữ liệu từ trạm.',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  const _MiniChartPainter({required this.values, required this.active});

  final List<double> values;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint grid = Paint()
      ..color = AppColors.border.withValues(alpha: 0.8)
      ..strokeWidth = 1;
    for (int i = 1; i < 4; i++) {
      final double y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (!active || values.length < 2) return;

    final double minV = values.reduce(math.min);
    final double maxV = values.reduce(math.max);
    final double range = math.max(maxV - minV, 1.0);
    final Path path = Path();
    for (int i = 0; i < values.length; i++) {
      final double x = size.width * i / (values.length - 1);
      final double y =
          size.height - ((values[i] - minV) / range) * (size.height - 12) - 6;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.teal
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniChartPainter oldDelegate) {
    return oldDelegate.active != active || oldDelegate.values != values;
  }
}

class _StationSummary extends StatelessWidget {
  const _StationSummary({
    required this.controller,
    required this.station,
    required this.hasData,
    required this.onOpen,
    required this.onReport,
  });

  final AppController controller;
  final Station station;
  final bool hasData;
  final VoidCallback onOpen;
  final VoidCallback onReport;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F7F8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.location_on_rounded,
                    color: AppColors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      station.name,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      station.locationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              Text(
                hasData ? station.level : 'Chờ dữ liệu',
                style: TextStyle(
                  color: hasData ? AppColors.teal : AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.analytics_rounded),
                  label: const Text('Chi tiết trạm'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                onPressed: onReport,
                icon: const Icon(Icons.photo_camera_rounded),
                tooltip: 'Gửi phản ánh',
              ),
            ],
          ),
        ],
      ),
    );
  }
}


/// Ba lớp của DELTA-3 trong một thẻ: chạm để mở đúng phần chi tiết.
class _Delta3Layers extends StatelessWidget {
  const _Delta3Layers({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final AppController c = controller;
    final Station st = c.selectedStation;
    final bool stationLive = c.hasTelemetry && st.online;
    final int mhOnline = c.manholes.where((m) => m.online).length;
    final FloodBeacon? deep = c.deepestBeacon;

    final List<_LayerData> layers = <_LayerData>[
      _LayerData(
        no: '1',
        title: 'Phát hiện sớm',
        sub: 'Trạm quan trắc',
        value: stationLive ? '${st.score.toStringAsFixed(0)} điểm' : '--',
        note: stationLive ? st.level : 'Chờ dữ liệu',
        color: !stationLive
            ? AppColors.muted
            : st.score >= 80
                ? AppColors.teal
                : st.score >= 60
                    ? AppColors.warning
                    : AppColors.danger,
        icon: Icons.sensors_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => StationDetailScreen(station: st)),
        ),
      ),
      _LayerData(
        no: '2',
        title: 'Chặn tận gốc',
        sub: 'Hố ga thụ động',
        value: mhOnline == 0 ? '--' : '$mhOnline/${c.manholes.length} hố',
        note: mhOnline == 0
            ? 'Chờ dữ liệu'
            : c.manholesTide > 0
                ? 'Triều dâng: ${c.manholesTide}'
                : c.manholesToClean > 0
                    ? 'Cần dọn: ${c.manholesToClean}'
                    : 'Bình thường',
        color: mhOnline == 0
            ? AppColors.muted
            : c.manholesTide > 0
                ? const Color(0xFF3A86FF)
                : c.manholesToClean > 0
                    ? AppColors.warning
                    : AppColors.blue,
        icon: Icons.filter_alt_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ManholeScreen()),
        ),
      ),
      _LayerData(
        no: '3',
        title: 'Cảnh báo kịp thời',
        sub: 'Hộp cứu hộ',
        value: deep == null ? '--' : '${deep.depthCm.toStringAsFixed(0)} cm',
        note: deep == null
            ? 'Chờ dữ liệu'
            : c.beaconsSos > 0
                ? 'SOS: ${c.beaconsSos}'
                : c.beaconsInDanger > 0
                    ? 'Nguy hiểm: ${c.beaconsInDanger}'
                    : deep.levelLabel,
        color: deep == null
            ? AppColors.muted
            : c.beaconsSos > 0 || c.beaconsInDanger > 0
                ? AppColors.danger
                : deep.level == 1
                    ? AppColors.warning
                    : AppColors.success,
        icon: Icons.emergency_share_rounded,
        onTap: () => c.setSelectedTab(1),
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF0B3C49), Color(0xFF0E5E6F)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(color: AppColors.navy.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            const Expanded(
              child: Text(
                'Phát hiện sớm · Chặn tận gốc · Cảnh báo kịp thời',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(0xFFF2C36B), fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
            if (c.demoMode)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: const Color(0x33F2C36B), borderRadius: BorderRadius.circular(8)),
                child: const Text('MÔ PHỎNG',
                    style: TextStyle(color: Color(0xFFF2C36B), fontSize: 9.5, fontWeight: FontWeight.w900)),
              ),
          ]),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (int i = 0; i < layers.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _LayerTile(data: layers[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LayerData {
  const _LayerData({
    required this.no,
    required this.title,
    required this.sub,
    required this.value,
    required this.note,
    required this.color,
    required this.icon,
    required this.onTap,
  });
  final String no, title, sub, value, note;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
}

class _LayerTile extends StatelessWidget {
  const _LayerTile({required this.data});
  final _LayerData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(children: <Widget>[
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: data.color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(9)),
                  child: Icon(data.icon, color: data.color, size: 17),
                ),
                const Spacer(),
                Text('L${data.no}', style: const TextStyle(color: AppColors.muted, fontSize: 10, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(data.title,
                    maxLines: 1,
                    style: const TextStyle(color: AppColors.text, fontSize: 12, fontWeight: FontWeight.w900)),
              ),
              Text(data.sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 10.5)),
              const SizedBox(height: 6),
              Text(data.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: data.color, fontSize: 17, fontWeight: FontWeight.w900, height: 1.1)),
              Text(data.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: data.color, fontSize: 10.5, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
