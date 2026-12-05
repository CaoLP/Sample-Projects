import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../../models/pump_state.dart';
import '../../widgets/glass_card.dart';

class PumpScreen extends StatefulWidget {
  const PumpScreen({super.key});

  @override
  State<PumpScreen> createState() => _PumpScreenState();
}

class _PumpScreenState extends State<PumpScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _togglePump(AppController controller, bool value) async {
    if (value) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Xác nhận bật bơm'),
          content: Text(
            'Mực nước hiện tại ${controller.selectedStation.snapshot.waterLevel.toStringAsFixed(0)} cm. '
            'Bạn có chắc muốn bật bơm thủ công?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Bật bơm'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    try {
      await controller.setPumpRunning(value);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _setMode(AppController controller, PumpMode mode) async {
    try {
      await controller.setPumpMode(mode);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();
    if (!controller.canControlPump) {
      return Scaffold(
        appBar: AppBar(title: const Text('Điều khiển bơm nước')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.lock_rounded,
                  size: 64,
                  color: AppColors.muted,
                ),
                SizedBox(height: 16),
                Text(
                  'Chức năng này chỉ dành cho Cục quản lý môi trường.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final PumpState pump = controller.pump;
    final snapshot = controller.selectedStation.snapshot;
    final bool safeToRun = snapshot.waterLevel >= 15;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Điều khiển bơm nước'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: <Widget>[
          Container(
            height: 245,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: pump.running
                    ? const <Color>[
                        Color(0xFF063A66),
                        Color(0xFF087F91),
                        Color(0xFF09A685),
                      ]
                    : const <Color>[
                        Color(0xFF455A64),
                        Color(0xFF607D8B),
                        Color(0xFF78909C),
                      ],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.25),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) => CustomPaint(
                      painter: _PumpWaterPainter(
                        progress: _controller.value,
                        running: pump.running,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, Widget? child) => Transform.rotate(
                      angle: pump.running ? _controller.value * math.pi * 2 : 0,
                      child: child,
                    ),
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.38),
                          width: 2,
                        ),
                        boxShadow: <BoxShadow>[
                          if (pump.running)
                            BoxShadow(
                              color: AppColors.mint.withValues(alpha: 0.42),
                              blurRadius: 35,
                              spreadRadius: 8,
                            ),
                        ],
                      ),
                      child: const Icon(
                        Icons.settings_rounded,
                        color: Colors.white,
                        size: 65,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 18,
                  left: 18,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      pump.running ? '● ĐANG VẬN HÀNH' : '● ĐANG DỪNG',
                      style: TextStyle(
                        color: pump.running ? AppColors.mint : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 16,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          pump.lastReason,
                          maxLines: 2,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 11.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${pump.current.toStringAsFixed(2)} A',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Chế độ vận hành',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 11),
          SegmentedButton<PumpMode>(
            segments: const <ButtonSegment<PumpMode>>[
              ButtonSegment(
                value: PumpMode.automatic,
                icon: Icon(Icons.auto_mode_rounded),
                label: Text('Tự động'),
              ),
              ButtonSegment(
                value: PumpMode.manual,
                icon: Icon(Icons.touch_app_rounded),
                label: Text('Thủ công'),
              ),
              ButtonSegment(
                value: PumpMode.off,
                icon: Icon(Icons.power_settings_new_rounded),
                label: Text('Tắt'),
              ),
            ],
            selected: <PumpMode>{pump.mode},
            showSelectedIcon: false,
            onSelectionChanged: (Set<PumpMode> values) {
              _setMode(controller, values.first);
            },
          ),
          const SizedBox(height: 18),
          GlassCard(
            child: Row(
              children: <Widget>[
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: (safeToRun ? AppColors.success : AppColors.danger)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    safeToRun ? Icons.shield_rounded : Icons.gpp_bad_rounded,
                    color: safeToRun ? AppColors.success : AppColors.danger,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        safeToRun
                            ? 'Điều kiện an toàn đạt'
                            : 'Khóa bảo vệ đang bật',
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        safeToRun
                            ? 'Mực nước đủ để vận hành bơm.'
                            : 'Mực nước thấp hơn 15 cm, không cho phép bật bơm.',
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
          ),
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              children: <Widget>[
                _PumpInfoRow(
                  icon: Icons.waves_rounded,
                  label: 'Mực nước',
                  value: '${snapshot.waterLevel.toStringAsFixed(0)} cm',
                ),
                const Divider(height: 25),
                _PumpInfoRow(
                  icon: Icons.speed_rounded,
                  label: 'Lưu lượng',
                  value: '${snapshot.flowRate.toStringAsFixed(1)} L/phút',
                ),
                const Divider(height: 25),
                _PumpInfoRow(
                  icon: Icons.timer_outlined,
                  label: 'Thời gian chạy',
                  value: _duration(pump.runtime),
                ),
                const Divider(height: 25),
                _PumpInfoRow(
                  icon: Icons.electric_bolt_rounded,
                  label: 'Dòng điện WCS1800',
                  value: '${pump.current.toStringAsFixed(2)} A',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 58,
            child: FilledButton.icon(
              onPressed: pump.mode == PumpMode.manual
                  ? () => _togglePump(controller, !pump.running)
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor:
                    pump.running ? AppColors.danger : AppColors.teal,
              ),
              icon: Icon(
                pump.running
                    ? Icons.stop_circle_rounded
                    : Icons.play_circle_fill_rounded,
              ),
              label: Text(
                pump.mode == PumpMode.manual
                    ? pump.running
                        ? 'Dừng bơm ngay'
                        : 'Bật bơm thủ công'
                    : 'Chuyển sang chế độ thủ công để điều khiển',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _duration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class _PumpInfoRow extends StatelessWidget {
  const _PumpInfoRow({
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
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _PumpWaterPainter extends CustomPainter {
  const _PumpWaterPainter({required this.progress, required this.running});

  final double progress;
  final bool running;

  @override
  void paint(Canvas canvas, Size size) {
    final double speed = running ? progress : 0.25;
    for (int layer = 0; layer < 3; layer++) {
      final double base = size.height * (0.65 + layer * 0.08);
      final Path path = Path()..moveTo(0, base);
      for (double x = 0; x <= size.width; x += 6) {
        final double y = base +
            math.sin(
                  x / size.width * math.pi * 2 +
                      speed * math.pi * 2 * (1 + layer * 0.35),
                ) *
                (8 + layer * 5);
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = Colors.white.withValues(alpha: 0.05 + layer * 0.035),
      );
    }
    if (!running) return;
    final math.Random random = math.Random(19);
    for (int i = 0; i < 13; i++) {
      final double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height -
          progress * size.height * (0.35 + random.nextDouble());
      while (y < 0) {
        y += size.height;
      }
      canvas.drawCircle(
        Offset(x, y),
        2 + random.nextDouble() * 4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.28),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PumpWaterPainter oldDelegate) => true;
}
