import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class AnimatedUnderwaterScene extends StatefulWidget {
  const AnimatedUnderwaterScene({
    required this.score,
    required this.stationName,
    required this.online,
    super.key,
  });

  final double score;
  final String stationName;
  final bool online;

  @override
  State<AnimatedUnderwaterScene> createState() =>
      _AnimatedUnderwaterSceneState();
}

class _AnimatedUnderwaterSceneState extends State<AnimatedUnderwaterScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _statusColor {
    if (!widget.online) return AppColors.muted;
    if (widget.score >= 80) return AppColors.mint;
    if (widget.score >= 60) return const Color(0xFFFFD54F);
    return const Color(0xFFFF7A65);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF032D5C),
            Color(0xFF056C91),
            Color(0xFF04A7A0),
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.28),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => CustomPaint(
                painter: _UnderwaterPainter(
                  progress: _controller.value,
                  statusColor: _statusColor,
                ),
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            top: 16,
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _statusColor,
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: _statusColor.withValues(alpha: 0.75),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        widget.online ? 'TRẠM TRỰC TUYẾN' : 'MẤT KẾT NỐI',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.sensors_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.stationName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 18,
            bottom: 17,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'HỆ SINH THÁI ĐANG ĐƯỢC GIÁM SÁT',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Aqua Live Ecosystem',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 17,
            bottom: 14,
            child: Container(
              width: 70,
              height: 70,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                  width: 1.4,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    widget.score.toStringAsFixed(0),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'ĐIỂM',
                    style: TextStyle(
                      color: _statusColor,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnderwaterPainter extends CustomPainter {
  const _UnderwaterPainter({
    required this.progress,
    required this.statusColor,
  });

  final double progress;
  final Color statusColor;

  @override
  void paint(Canvas canvas, Size size) {
    _drawLightRays(canvas, size);
    _drawWaves(canvas, size);
    _drawPlants(canvas, size);
    _drawCoral(canvas, size);
    _drawMonitoringStation(canvas, size);
    _drawFish(canvas, size);
    _drawBubbles(canvas, size);
  }

  void _drawLightRays(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Colors.white.withValues(alpha: 0.13),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    final double shift = math.sin(progress * math.pi * 2) * 18;
    final Path p1 = Path()
      ..moveTo(size.width * 0.15 + shift, 0)
      ..lineTo(size.width * 0.42 + shift, size.height)
      ..lineTo(size.width * 0.57 + shift, size.height)
      ..lineTo(size.width * 0.28 + shift, 0)
      ..close();
    final Path p2 = Path()
      ..moveTo(size.width * 0.68 - shift, 0)
      ..lineTo(size.width * 0.52 - shift, size.height)
      ..lineTo(size.width * 0.65 - shift, size.height)
      ..lineTo(size.width * 0.80 - shift, 0)
      ..close();
    canvas.drawPath(p1, paint);
    canvas.drawPath(p2, paint);
  }

  void _drawWaves(Canvas canvas, Size size) {
    for (int layer = 0; layer < 3; layer++) {
      final double base = size.height * (0.56 + layer * 0.08);
      final double amplitude = 8 + layer * 5;
      final Path path = Path()..moveTo(0, base);
      for (double x = 0; x <= size.width; x += 6) {
        final double y = base +
            math.sin(
                  x / size.width * math.pi * 2 +
                      progress * math.pi * 2 * (1 + layer * 0.3),
                ) *
                amplitude;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = <Color>[
            const Color(0xFF028DA5).withValues(alpha: 0.22),
            const Color(0xFF00B7A8).withValues(alpha: 0.18),
            const Color(0xFF064D77).withValues(alpha: 0.32),
          ][layer],
      );
    }
  }

  void _drawPlants(Canvas canvas, Size size) {
    final Paint green = Paint()
      ..color = const Color(0xFF50E28B).withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 7; i++) {
      final double x = 18 + i * 22;
      final double sway = math.sin(progress * math.pi * 2 + i) * 7;
      final Path plant = Path()
        ..moveTo(x, size.height)
        ..quadraticBezierTo(
          x + sway,
          size.height * 0.80,
          x + sway * 0.5,
          size.height * (0.66 - i % 3 * 0.03),
        );
      canvas.drawPath(plant, green);
    }
  }

  void _drawCoral(Canvas canvas, Size size) {
    final Paint coral = Paint()
      ..color = const Color(0xFFFF7E73).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final double x = size.width - 44;
    final double y = size.height - 12;
    canvas.drawLine(Offset(x, y), Offset(x, y - 50), coral);
    canvas.drawLine(Offset(x, y - 34), Offset(x - 20, y - 54), coral);
    canvas.drawLine(Offset(x, y - 27), Offset(x + 17, y - 48), coral);
    canvas.drawLine(Offset(x - 20, y - 54), Offset(x - 23, y - 68), coral);
  }

  void _drawMonitoringStation(Canvas canvas, Size size) {
    final double cx = size.width * 0.56;
    final double cy = size.height * 0.49 + math.sin(progress * math.pi * 2) * 3;

    for (int i = 3; i >= 1; i--) {
      canvas.drawCircle(
        Offset(cx, cy - 25),
        14.0 * i + progress * 8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = statusColor.withValues(alpha: 0.10 / i),
      );
    }

    final RRect body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: 50, height: 78),
      const Radius.circular(13),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFF8FDFF),
            Color(0xFFB6DDE9),
            Color(0xFF6EA7B9),
          ],
        ).createShader(body.outerRect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy - 12),
          width: 28,
          height: 34,
        ),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF05334F),
    );
    canvas.drawCircle(
      Offset(cx, cy - 12),
      8,
      Paint()..color = statusColor,
    );
    canvas.drawCircle(
      Offset(cx, cy - 12),
      3,
      Paint()..color = Colors.white,
    );
    canvas.drawLine(
      Offset(cx, cy - 40),
      Offset(cx, cy - 62),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      Offset(cx, cy - 66),
      5,
      Paint()..color = statusColor,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + 44),
        width: 78,
        height: 13,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
  }

  void _drawFish(Canvas canvas, Size size) {
    final List<Color> colors = <Color>[
      const Color(0xFFFFCA55),
      const Color(0xFFFF865C),
      const Color(0xFF78E5FF),
      const Color(0xFFD594FF),
    ];
    for (int i = 0; i < 5; i++) {
      final double direction = i.isEven ? 1 : -1;
      final double raw = (progress * (0.42 + i * 0.05) + i * 0.19) % 1;
      final double x = direction > 0
          ? -35 + raw * (size.width + 70)
          : size.width + 35 - raw * (size.width + 70);
      final double y = size.height * (0.35 + i * 0.085) +
          math.sin(progress * math.pi * 2 + i) * 7;
      _fish(canvas, Offset(x, y), 9 + i % 3 * 2, colors[i % colors.length],
          direction);
    }
  }

  void _fish(Canvas canvas, Offset center, double r, Color color, double dir) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(dir, 1);
    final Rect body = Rect.fromCenter(
      center: Offset.zero,
      width: r * 2.8,
      height: r * 1.5,
    );
    canvas.drawOval(body, Paint()..color = color);
    final Path tail = Path()
      ..moveTo(-r * 1.2, 0)
      ..lineTo(-r * 2.0, -r * 0.9)
      ..lineTo(-r * 2.0, r * 0.9)
      ..close();
    canvas.drawPath(tail, Paint()..color = color.withValues(alpha: 0.88));
    canvas.drawCircle(
      Offset(r * 0.75, -r * 0.18),
      r * 0.13,
      Paint()..color = const Color(0xFF042C4B),
    );
    canvas.restore();
  }

  void _drawBubbles(Canvas canvas, Size size) {
    final math.Random random = math.Random(81);
    for (int i = 0; i < 18; i++) {
      final double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height -
          progress * size.height * (0.25 + random.nextDouble() * 0.5);
      while (y < 0) {
        y += size.height;
      }
      final double r = 1.5 + random.nextDouble() * 4;
      canvas.drawCircle(
        Offset(x + math.sin(progress * math.pi * 2 + i) * 4, y),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.32),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _UnderwaterPainter oldDelegate) => true;
}
