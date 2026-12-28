import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class MoonStarsIllustration extends StatefulWidget {
  final double size;
  final bool showClouds;
  final bool animate;

  const MoonStarsIllustration({
    super.key,
    this.size = 128,
    this.showClouds = true,
    this.animate = true,
  });

  @override
  State<MoonStarsIllustration> createState() => _MoonStarsIllustrationState();
}

class _MoonStarsIllustrationState extends State<MoonStarsIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 1.35,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _MoonStarsPainter(
              t: _controller.value,
              showClouds: widget.showClouds,
            ),
          );
        },
      ),
    );
  }
}

class _MoonStarsPainter extends CustomPainter {
  final double t;
  final bool showClouds;

  _MoonStarsPainter({required this.t, required this.showClouds});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.48);
    final moonRadius = size.height * 0.28;
    final floatOffset = math.sin(t * math.pi) * size.height * 0.02;
    final moonCenter = center.translate(0, -floatOffset);

    // Outer ambient moonlight halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.lavender.withValues(alpha: 0.28 + 0.06 * t),
          AppColors.softViolet.withValues(alpha: 0.10),
          Colors.transparent,
        ],
        stops: const [0.22, 0.58, 1.0],
      ).createShader(
        Rect.fromCircle(center: moonCenter, radius: moonRadius * 2.15),
      );
    canvas.drawCircle(moonCenter, moonRadius * 2.15, haloPaint);

    // Subtle dashed orbital arc
    final ringPaint = Paint()
      ..color = AppColors.paleLavender.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(moonCenter, moonRadius * 1.42, ringPaint);

    // Soft crescent moon carved using Path.combine
    final fullMoon = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonRadius));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: moonCenter.translate(moonRadius * 0.42, -moonRadius * 0.16),
          radius: moonRadius * 0.84,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, fullMoon, cutout);

    final moonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFFFF3C8),
          AppColors.moonlightGold,
          AppColors.paleLavender,
        ],
      ).createShader(
        Rect.fromCircle(center: moonCenter, radius: moonRadius),
      );
    canvas.drawPath(crescent, moonPaint);

    // Soft delicate moon rim glow
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.45);
    canvas.drawPath(crescent, rimPaint);

    // Sparkle 4-point stars around moon
    _drawFourPointStar(
      canvas,
      moonCenter.translate(-moonRadius * 1.28, -moonRadius * 0.55),
      moonRadius * (0.20 + 0.05 * t),
      AppColors.moonlightGold.withValues(alpha: 0.78 + 0.2 * t),
    );
    _drawFourPointStar(
      canvas,
      moonCenter.translate(moonRadius * 1.08, -moonRadius * 0.68),
      moonRadius * (0.24 - 0.04 * t),
      AppColors.paleLavender.withValues(alpha: 0.88 - 0.15 * t),
    );
    _drawFourPointStar(
      canvas,
      moonCenter.translate(moonRadius * 1.22, moonRadius * 0.28),
      moonRadius * (0.15 + 0.04 * (1 - t)),
      Colors.white.withValues(alpha: 0.75),
    );

    // Tiny constellation dots connected by faint thread
    final c1 = moonCenter.translate(-moonRadius * 1.65, moonRadius * 0.15);
    final c2 = moonCenter.translate(-moonRadius * 1.32, moonRadius * 0.48);
    final c3 = moonCenter.translate(-moonRadius * 0.96, moonRadius * 0.22);
    final linePaint = Paint()
      ..color = AppColors.paleLavender.withValues(alpha: 0.22)
      ..strokeWidth = 0.8;
    canvas.drawLine(c1, c2, linePaint);
    canvas.drawLine(c2, c3, linePaint);

    final dotPaint = Paint()..color = AppColors.paleLavender.withValues(alpha: 0.82);
    canvas.drawCircle(c1, 1.8, dotPaint);
    canvas.drawCircle(c2, 2.2, dotPaint);
    canvas.drawCircle(c3, 1.6, dotPaint);
    canvas.drawCircle(
      moonCenter.translate(moonRadius * 0.62, -moonRadius * 1.08),
      1.7,
      dotPaint,
    );

    if (showClouds) {
      _drawCloud(
        canvas,
        Offset(size.width * 0.34 + t * 3, size.height * 0.78),
        size.width * 0.36,
        AppColors.deepPurple.withValues(alpha: 0.58),
      );
      _drawCloud(
        canvas,
        Offset(size.width * 0.66 - t * 3, size.height * 0.80),
        size.width * 0.42,
        const Color(0xFF282E66).withValues(alpha: 0.76),
      );
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final inner = radius * 0.28;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + inner * 0.5,
        center.dy - inner * 0.5,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + inner * 0.5,
        center.dy + inner * 0.5,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.5,
        center.dy + inner * 0.5,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.5,
        center.dy - inner * 0.5,
        center.dx,
        center.dy - radius,
      )
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawCloud(Canvas canvas, Offset center, double width, Color color) {
    final h = width * 0.28;
    final path = Path();
    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, h * 0.22),
          width: width,
          height: h * 0.72,
        ),
        Radius.circular(h * 0.4),
      ),
    );
    path.addOval(
      Rect.fromCircle(
        center: center.translate(-width * 0.22, -h * 0.05),
        radius: h * 0.48,
      ),
    );
    path.addOval(
      Rect.fromCircle(
        center: center.translate(width * 0.04, -h * 0.22),
        radius: h * 0.58,
      ),
    );
    path.addOval(
      Rect.fromCircle(
        center: center.translate(width * 0.27, -h * 0.02),
        radius: h * 0.42,
      ),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MoonStarsPainter oldDelegate) {
    return oldDelegate.t != t || oldDelegate.showClouds != showClouds;
  }
}
