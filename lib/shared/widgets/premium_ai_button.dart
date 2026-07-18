import 'package:flutter/material.dart';

class PremiumAiFloatingButton extends StatefulWidget {
  final VoidCallback onTap;

  const PremiumAiFloatingButton({super.key, required this.onTap});

  @override
  State<PremiumAiFloatingButton> createState() => _PremiumAiFloatingButtonState();
}

class _PremiumAiFloatingButtonState extends State<PremiumAiFloatingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true); // Gentle up and down float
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
          onPanUpdate: (details) {
            setState(() {
              // Allow vertical movement along the right edge
              _dragOffset += Offset(0, details.delta.dy);
            });
          },
          child: Transform.translate(
            offset: Offset(0, -6 * _controller.value) + _dragOffset, // Gentle float + drag
            child: Transform.scale(
              scale: 1.0 + (0.03 * _controller.value), // Gentle pulse
              child: Image.asset(
                'assets/images/mayaai_logo.png',
                width: 140,
                height: 140,
                filterQuality: FilterQuality.high,
                isAntiAlias: true,
              ),
            ),
          ),
        );
      },
    );
  }
}
