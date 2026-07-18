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
    )..repeat(reverse: true);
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
          child: Transform.translate(
            offset: Offset(0, -8 * _controller.value), // Float higher
            child: Container(
              // Premium breathing aura/glow effect
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE58D52).withValues(alpha: 0.15 + (0.15 * _controller.value)),
                    blurRadius: 20 + (10 * _controller.value),
                    spreadRadius: 2 + (4 * _controller.value),
                  ),
                  BoxShadow(
                    color: const Color(0xFF803B83).withValues(alpha: 0.1 + (0.1 * _controller.value)),
                    blurRadius: 30 + (20 * _controller.value),
                    spreadRadius: 4 + (8 * _controller.value),
                  ),
                ],
              ),
              child: Transform.scale(
                scale: 1.0 + (0.05 * _controller.value), // Gentle pulse
                child: Image.asset(
                  'assets/images/mayaai_logo.png',
                  width: 140, // EXTREMELY LARGE
                  height: 140,
                  filterQuality: FilterQuality.high,
                  isAntiAlias: true,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
