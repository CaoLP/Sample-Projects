import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_constants.dart';
import '../access/access_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _ambientController;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _loadingOpacity;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.55, end: 1).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0, 0.62, curve: Curves.elasticOut),
      ),
    );
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0, 0.56, curve: Curves.easeOutCubic),
      ),
    );
    _titleOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.30, 0.70, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.38),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.30, 0.76, curve: Curves.easeOutCubic),
      ),
    );
    _taglineOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.48, 0.86, curve: Curves.easeOut),
    );
    _loadingOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.66, 1, curve: Curves.easeOut),
    );

    _introController.forward();
    _ambientController.repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openApp());
  }

  Future<void> _openApp() async {
    await Future<void>.delayed(const Duration(seconds: 5));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 950),
        pageBuilder: (_, Animation<double> animation, __) =>
            const AccessSelectionScreen(),
        transitionsBuilder: (_, Animation<double> animation, __, Widget child) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _introController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF031B3B),
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: _GradientBackground()),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ambientController,
              builder: (_, __) => CustomPaint(
                painter: _WaterPainter(progress: _ambientController.value),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double logoSize = math.min(
                  constraints.maxWidth * 0.68,
                  305,
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  child: Column(
                    children: <Widget>[
                      const Spacer(flex: 2),
                      FadeTransition(
                        opacity: _logoOpacity,
                        child: SlideTransition(
                          position: _logoSlide,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: AnimatedBuilder(
                              animation: _ambientController,
                              builder: (_, Widget? child) {
                                final double value = _ambientController.value;
                                return Transform.translate(
                                  offset: Offset(
                                    0,
                                    math.sin(value * math.pi * 2) * 10,
                                  ),
                                  child: Transform.scale(
                                    scale: 1 +
                                        math.sin(value * math.pi * 4) * 0.035,
                                    child: child,
                                  ),
                                );
                              },
                              child: SizedBox(
                                width: logoSize,
                                height: logoSize,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: <Widget>[
                                    Container(
                                      width: logoSize * 0.9,
                                      height: logoSize * 0.9,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: <Color>[
                                            const Color(0xFF56EDFF)
                                                .withValues(alpha: 0.32),
                                            const Color(0xFF48FFC1)
                                                .withValues(alpha: 0.14),
                                            Colors.transparent,
                                          ],
                                        ),
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(
                                            color: const Color(0xFF22DAFF)
                                                .withValues(alpha: 0.30),
                                            blurRadius: 65,
                                            spreadRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Image.asset(
                                      'assets/images/delta3_mark.png',
                                      width: logoSize,
                                      height: logoSize,
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.high,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FadeTransition(
                        opacity: _titleOpacity,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (Rect bounds) =>
                                const LinearGradient(
                              colors: <Color>[
                                Color(0xFF75EFFF),
                                Colors.white,
                                Color(0xFF62FFD1),
                              ],
                            ).createShader(bounds),
                            child: const SizedBox(
                              width: double.infinity,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  AppConstants.appName,
                                  maxLines: 1,
                                  softWrap: false,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.2,
                                    shadows: <Shadow>[
                                      Shadow(
                                        color: Color(0xAA00BDEB),
                                        blurRadius: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FadeTransition(
                        opacity: _taglineOpacity,
                        child: Column(
                          children: <Widget>[
                            Text(
                              AppConstants.appTagline.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: 110,
                              height: 2,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    Colors.transparent,
                                    Color(0xFF5AEAFF),
                                    Color(0xFF62FFD1),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      FadeTransition(
                        opacity: _loadingOpacity,
                        child: Column(
                          children: <Widget>[
                            AnimatedBuilder(
                              animation: _ambientController,
                              builder: (_, __) => _LoadingBar(
                                progress: _ambientController.value,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              'Đang khởi tạo hệ thống quan trắc...',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.76),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 34),
                      Text(
                        'BẢO VỆ NGUỒN NƯỚC • BẢO VỆ TƯƠNG LAI',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.42),
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientBackground extends StatelessWidget {
  const _GradientBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF02091F),
            Color(0xFF042D59),
            Color(0xFF056D83),
            Color(0xFF079687),
          ],
          stops: <double>[0, 0.38, 0.74, 1],
        ),
      ),
    );
  }
}

class _WaterPainter extends CustomPainter {
  const _WaterPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    _wave(canvas, size, size.height * 0.76, 24, 1,
        const Color(0xFF77EAFF).withValues(alpha: 0.10));
    _wave(canvas, size, size.height * 0.84, 34, -1.4,
        const Color(0xFF5CFFD0).withValues(alpha: 0.10));
    _wave(canvas, size, size.height * 0.91, 42, 1.8,
        Colors.white.withValues(alpha: 0.06));

    final math.Random random = math.Random(7);
    for (int i = 0; i < 18; i++) {
      final double x = random.nextDouble() * size.width;
      final double startY = random.nextDouble() * size.height;
      final double speed = 0.30 + random.nextDouble() * 0.70;
      double y = startY - progress * size.height * speed;
      while (y < -30) {
        y += size.height + 60;
      }
      final double radius = 2 + random.nextDouble() * 7;
      canvas.drawCircle(
        Offset(x + math.sin(progress * math.pi * 2 + i) * 8, y),
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white.withValues(alpha: 0.20),
      );
    }
  }

  void _wave(
    Canvas canvas,
    Size size,
    double base,
    double amplitude,
    double speed,
    Color color,
  ) {
    final Path path = Path()..moveTo(0, base);
    for (double x = 0; x <= size.width; x += 6) {
      final double angle =
          x / size.width * math.pi * 2 + progress * math.pi * 2 * speed;
      final double y = base +
          math.sin(angle) * amplitude +
          math.sin(angle * 0.55) * amplitude * 0.30;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WaterPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _LoadingBar extends StatelessWidget {
  const _LoadingBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: ColoredBox(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            Align(
              alignment: Alignment(-1 + progress * 2, 0),
              child: FractionallySizedBox(
                widthFactor: 0.35,
                heightFactor: 1,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        Color(0xFF39DFFF),
                        Color(0xFF62FFD1),
                        Colors.white,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
