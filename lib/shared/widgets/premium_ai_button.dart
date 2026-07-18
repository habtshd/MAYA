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
    )..repeat(); // Continuous forward rotation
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
        return GestureDetector(
          onTap: widget.onTap,
          child: SizedBox(
            width: 140,
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The circulating line effect
                SizedBox(
                  width: 110, // Slightly smaller than the image constraints so it circles the figures
                  height: 110,
                  child: CustomPaint(
                    painter: _CirculatingLinePainter(_controller.value),
                  ),
                ),
                // The Logo
                Image.asset(
                  'assets/images/mayaai_logo.png',
                  width: 140,
                  height: 140,
                  filterQuality: FilterQuality.high,
                  isAntiAlias: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CirculatingLinePainter extends CustomPainter {
  final double progress;
  _CirculatingLinePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    final paint = Paint()
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          const Color(0xFFE58D52).withValues(alpha: 0.5), 
          const Color(0xFF803B83),
        ],
        stops: const [0.2, 0.6, 1.0],
        transform: GradientRotation(progress * 2 * math.pi),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Draw the circulating gradient circle
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 2, paint);
  }

  @override
  bool shouldRepaint(covariant _CirculatingLinePainter oldDelegate) => oldDelegate.progress != progress;
}
