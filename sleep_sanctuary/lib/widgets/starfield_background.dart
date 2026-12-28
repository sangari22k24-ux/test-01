import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class StarfieldBackground extends StatefulWidget {
  final Widget child;
  final bool showTopGlow;

  const StarfieldBackground({
    super.key,
    required this.child,
    this.showTopGlow = true,
  });

  @override
  State<StarfieldBackground> createState() => _StarfieldBackgroundState();
}

class _StarfieldBackgroundState extends State<StarfieldBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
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
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.showTopGlow)
            Positioned(
              top: -90,
              right: -70,
              child: IgnorePointer(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.softViolet.withValues(alpha: 0.22),
                        AppColors.royalPurple.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: -100,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF3E4C9A).withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _StarfieldPainter(progress: _controller.value),
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _StarSpec {
  final double x; // 0..1
  final double y; // 0..1
  final double radius;
  final double phase;
  final bool isCross;

  const _StarSpec(this.x, this.y, this.radius, this.phase, this.isCross);
}

class _StarfieldPainter extends CustomPainter {
  final double progress;

  _StarfieldPainter({required this.progress});

  static final List<_StarSpec> _stars = _buildStars();

  static List<_StarSpec> _buildStars() {
    final rng = math.Random(42);
    return List.generate(42, (i) {
      return _StarSpec(
        rng.nextDouble(),
        rng.nextDouble() * 0.72,
        0.9 + rng.nextDouble() * 1.5,
        rng.nextDouble() * math.pi * 2,
        i % 9 == 0,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final star in _stars) {
      final twinkle =
          0.35 + 0.55 * (0.5 + 0.5 * math.sin(progress * math.pi * 2 + star.phase));
      final cx = star.x * size.width;
      final cy = star.y * size.height;

      paint.color = (star.isCross ? AppColors.paleLavender : Colors.white)
          .withValues(alpha: twinkle * (star.isCross ? 0.75 : 0.5));
      canvas.drawCircle(Offset(cx, cy), star.radius, paint);

      if (star.isCross) {
        final arm = star.radius * 3.1;
        final stroke = Paint()
          ..color = AppColors.paleLavender.withValues(alpha: twinkle * 0.45)
          ..strokeWidth = 0.9
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(cx - arm, cy), Offset(cx + arm, cy), stroke);
        canvas.drawLine(Offset(cx, cy - arm), Offset(cx, cy + arm), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
