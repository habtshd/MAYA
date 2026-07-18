import 'dart:math' as math;
import 'package:flutter/material.dart';

class PremiumAiFloatingButton extends StatefulWidget {
  final VoidCallback onTap;

  const PremiumAiFloatingButton({super.key, required this.onTap});

  @override
  State<PremiumAiFloatingButton> createState() => _PremiumAiFloatingButtonState();
}

class _PremiumAiFloatingButtonState extends State<PremiumAiFloatingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(); // Continuous 3D orbit
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // We use sin/cos for 3D orbiting math
        final progress = _controller.value;
        final floatY = math.sin(progress * 2 * math.pi) * 15.0; // Moves up and down 15 pixels

        return GestureDetector(
          onTap: widget.onTap,
          child: SizedBox(
            width: 140,
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. The static image (Logo with the figures)
                Image.asset(
                  'assets/images/mayaai_logo.png',
                  width: 140,
                  height: 140,
                  filterQuality: FilterQuality.high,
                  isAntiAlias: true,
                ),
                
                // 2. The dynamic 3D Orbiting Line overlay moving up and down
                Transform.translate(
                  offset: Offset(0, floatY),
                  child: SizedBox(
                    width: 120,
                    height: 120,
                    child: CustomPaint(
                      painter: _OrbitingLinePainter(progress),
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

class _OrbitingLinePainter extends CustomPainter {
  final double progress;
  _OrbitingLinePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radiusX = size.width / 2.2;
    final radiusY = size.height / 4.5; // Squashed to look like a 3D orbit

    // Rotate the 3D orbit ring based on time
    canvas.save();
    canvas.translate(center.dx, center.dy);
    
    // Slow tilt rotation for the 3D orbit effect
    canvas.rotate(math.sin(progress * 2 * math.pi) * 0.2); 

    // Draw a glowing gradient along the ellipse
    final rect = Rect.fromCenter(center: Offset.zero, width: radiusX * 2, height: radiusY * 2);
    paint.shader = SweepGradient(
      colors: [
        Colors.transparent,
        const Color(0xFFE58D52).withValues(alpha: 0.8), 
        const Color(0xFF803B83),
      ],
      stops: const [0.0, 0.5, 1.0],
      transform: GradientRotation(progress * 2 * math.pi),
    ).createShader(rect);

    canvas.drawOval(rect, paint);
    
    // Add a tiny glowing dot at the head of the circulating line
    final headAngle = progress * 2 * math.pi;
    final headX = radiusX * math.cos(headAngle);
    final headY = radiusY * math.sin(headAngle);
    
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(headX, headY), 3.0, dotPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OrbitingLinePainter oldDelegate) => oldDelegate.progress != progress;
}
