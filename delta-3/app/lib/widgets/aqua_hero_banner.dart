import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class AquaHeroBanner extends StatefulWidget {
  const AquaHeroBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.height = 190,
    this.showLogo = true,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final double height;
  final bool showLogo;

  @override
  State<AquaHeroBanner> createState() => _AquaHeroBannerState();
}

class _AquaHeroBannerState extends State<AquaHeroBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF042C5C),
            Color(0xFF087E9F),
            Color(0xFF08B68C),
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
        children: <Widget>[
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => CustomPaint(
                painter: _AquaBannerPainter(progress: _controller.value),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 12,
            child: Container(
              width: widget.showLogo ? 88 : 58,
              height: widget.showLogo ? 88 : 58,
              padding: EdgeInsets.all(widget.showLogo ? 8 : 0),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.20),
                ),
              ),
              child: widget.showLogo
                  ? Image.asset(
                      'assets/images/delta3_mark.png',
                      fit: BoxFit.contain,
                    )
                  : Icon(widget.icon, color: Colors.white, size: 32),
            ),
          ),
          Positioned(
            left: 20,
            right: widget.showLogo ? 112 : 82,
            top: 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        widget.subtitle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 11.5,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            bottom: 17,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.sensors_rounded, color: AppColors.mint, size: 15),
                  SizedBox(width: 7),
                  Text(
                    'HỆ SINH THÁI QUAN TRẮC THÔNG MINH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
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

class _AquaBannerPainter extends CustomPainter {
  const _AquaBannerPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    _drawLight(canvas, size);
    _drawWaves(canvas, size);
    _drawPlants(canvas, size);
    _drawSensor(canvas, size);
    _drawFish(canvas, size);
    _drawBubbles(canvas, size);
  }

  void _drawLight(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Colors.white.withValues(alpha: 0.12),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    final double shift = math.sin(progress * math.pi * 2) * 16;
    final Path ray = Path()
      ..moveTo(size.width * 0.18 + shift, 0)
      ..lineTo(size.width * 0.45 + shift, size.height)
      ..lineTo(size.width * 0.62 + shift, size.height)
      ..lineTo(size.width * 0.34 + shift, 0)
      ..close();
    canvas.drawPath(ray, paint);
  }

  void _drawWaves(Canvas canvas, Size size) {
    for (int layer = 0; layer < 3; layer++) {
      final double base = size.height * (0.66 + layer * 0.10);
      final Path path = Path()..moveTo(0, base);
      for (double x = 0; x <= size.width; x += 7) {
        final double y = base +
            math.sin(
                  x / size.width * math.pi * 2 +
                      progress * math.pi * 2 * (1 + layer * 0.35),
                ) *
                (8 + layer * 4);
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
            const Color(0xFF2BD7D0).withValues(alpha: 0.18),
            const Color(0xFF57F1C6).withValues(alpha: 0.11),
            const Color(0xFF073E69).withValues(alpha: 0.30),
          ][layer],
      );
    }
  }

  void _drawPlants(Canvas canvas, Size size) {
    final Paint plantPaint = Paint()
      ..color = const Color(0xFF66F1A5).withValues(alpha: 0.70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 5; i++) {
      final double x = size.width - 22 - i * 14;
      final double sway = math.sin(progress * math.pi * 2 + i) * 5;
      final Path plant = Path()
        ..moveTo(x, size.height)
        ..quadraticBezierTo(
          x + sway,
          size.height * 0.82,
          x + sway * 0.6,
          size.height * (0.70 - (i % 2) * 0.05),
        );
      canvas.drawPath(plant, plantPaint);
    }
  }

  void _drawSensor(Canvas canvas, Size size) {
    final double x = size.width * 0.68;
    final double y = size.height * 0.66 + math.sin(progress * math.pi * 2) * 2;
    final RRect body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, y), width: 28, height: 48),
      const Radius.circular(8),
    );
    canvas.drawRRect(
        body, Paint()..color = Colors.white.withValues(alpha: 0.82));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y - 7), width: 16, height: 18),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF063B5B),
    );
    canvas.drawCircle(
      Offset(x, y - 7),
      3.5,
      Paint()..color = AppColors.mint,
    );
    for (int i = 1; i <= 2; i++) {
      canvas.drawCircle(
        Offset(x, y - 7),
        11.0 * i + progress * 7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.mint.withValues(alpha: 0.12 / i),
      );
    }
  }

  void _drawFish(Canvas canvas, Size size) {
    final List<Color> colors = <Color>[
      const Color(0xFFFFCA55),
      const Color(0xFFFF8268),
      const Color(0xFF7BE8FF),
    ];
    for (int i = 0; i < 3; i++) {
      final double raw = (progress * (0.30 + i * 0.08) + i * 0.31) % 1;
      final double x = -25 + raw * (size.width + 50);
      final double y = size.height * (0.50 + i * 0.10) +
          math.sin(progress * math.pi * 2 + i) * 5;
      _fish(canvas, Offset(x, y), 6.5 + i, colors[i]);
    }
  }

  void _fish(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: radius * 2.8,
        height: radius * 1.4,
      ),
      Paint()..color = color.withValues(alpha: 0.85),
    );
    final Path tail = Path()
      ..moveTo(center.dx - radius * 1.2, center.dy)
      ..lineTo(center.dx - radius * 2.0, center.dy - radius * 0.8)
      ..lineTo(center.dx - radius * 2.0, center.dy + radius * 0.8)
      ..close();
    canvas.drawPath(tail, Paint()..color = color.withValues(alpha: 0.78));
  }

  void _drawBubbles(Canvas canvas, Size size) {
    final math.Random random = math.Random(31);
    for (int i = 0; i < 16; i++) {
      final double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height -
          progress * size.height * (0.25 + random.nextDouble() * 0.55);
      while (y < 0) {
        y += size.height;
      }
      final double radius = 1.5 + random.nextDouble() * 4;
      canvas.drawCircle(
        Offset(x + math.sin(progress * math.pi * 2 + i) * 3, y),
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.28),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AquaBannerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
