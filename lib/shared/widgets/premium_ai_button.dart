import 'package:flutter/material.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_ai_logo.dart';

class PremiumAiFloatingButton extends StatefulWidget {
  final VoidCallback onTap;
  final Organization? tenant;

  const PremiumAiFloatingButton({
    super.key,
    required this.onTap,
    this.tenant,
  });

  @override
  State<PremiumAiFloatingButton> createState() => _PremiumAiFloatingButtonState();
}

class _PremiumAiFloatingButtonState extends State<PremiumAiFloatingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _dragOffsetY = 0.0;

  // Button size
  static const double _buttonSize = 70.0;

  // Extra padding so the button doesn't sit right against the boundary
  static const double _edgePadding = 8.0;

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
    final mq = MediaQuery.of(context);
    final screenHeight = mq.size.height;
    final statusBarHeight = mq.padding.top;

    // AppBar height (kToolbarHeight = 56) + status bar
    final topBoundary = kToolbarHeight + statusBarHeight;
    // Bottom nav height + system bottom inset
    final bottomBoundary = kBottomNavigationBarHeight + mq.padding.bottom;

    // The FAB default position is near the bottom-right.
    // Its vertical centre is approximately at:
    //   screenHeight - bottomBoundary - _buttonSize/2 - _edgePadding
    //
    // We clamp _dragOffsetY so the button centre stays between topBoundary
    // and (screenHeight - bottomBoundary).
    final fabCenterY = screenHeight - bottomBoundary - _buttonSize / 2 - _edgePadding;

    // How far up the button can travel before its top edge hits the header
    final maxUpOffset = -(fabCenterY - topBoundary - _buttonSize / 2 - _edgePadding);
    // How far down the button can travel before its bottom edge hits the bottom nav
    const maxDownOffset = 0.0; // cannot go below its default position

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Clamp drag within safe bounds
        final clampedDy = _dragOffsetY.clamp(maxUpOffset, maxDownOffset);

        return GestureDetector(
          onTap: widget.onTap,
          onPanUpdate: (details) {
            setState(() {
              _dragOffsetY = (_dragOffsetY + details.delta.dy)
                  .clamp(maxUpOffset, maxDownOffset);
            });
          },
          child: Transform.translate(
            offset: Offset(0, (-6 * _controller.value) + clampedDy), // float + clamped drag
            child: Transform.scale(
              scale: 1.0 + (0.03 * _controller.value), // Gentle pulse
              child: TenantAiLogo(
                logoPath: widget.tenant?.branding.logo,
                primaryColor: widget.tenant?.branding.primaryColor,
                accentColor: widget.tenant?.branding.accentColor,
                size: _buttonSize,
                showBadge: true,
              ),
            ),
          ),
        );
      },
    );
  }
}
