import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';

/// A dynamic, branded AI Logo widget that automatically adapts to the
/// institution's active logo, brand colors, and visual identity.
class TenantAiLogo extends ConsumerWidget {
  final String? logoPath;
  final Color? primaryColor;
  final Color? accentColor;
  final double size;
  final bool showBadge;
  final Organization? tenant;

  const TenantAiLogo({
    super.key,
    this.logoPath,
    this.primaryColor,
    this.accentColor,
    this.size = 44,
    this.showBadge = true,
    this.tenant,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Organization? activeTenant = tenant;
    try {
      activeTenant ??= ref.watch(tenantProvider);
    } catch (_) {}

    final effectivePrimary = primaryColor ?? activeTenant?.branding.primaryColor ?? const Color(0xFFCD7F32);
    final effectiveAccent = accentColor ?? activeTenant?.branding.accentColor ?? const Color(0xFFE58D52);

    String effectiveLogo = (logoPath ?? '').trim();
    if (effectiveLogo.isEmpty || (activeTenant != null && effectiveLogo == activeTenant.branding.logo)) {
      effectiveLogo = (activeTenant?.branding.effectiveAiLogo ?? '').trim();
    }

    final badgeSize = (size * 0.34).clamp(13.0, 26.0);
    final iconSize = (badgeSize * 0.65).clamp(8.0, 16.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // 1. Glowing outer border and container
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: effectivePrimary.withValues(alpha: 0.35),
                width: size > 50 ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: effectivePrimary.withValues(alpha: 0.18),
                  blurRadius: size > 50 ? 10 : 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: Padding(
                padding: EdgeInsets.all(size * 0.08),
                child: _buildLogoImage(effectiveLogo, effectivePrimary),
              ),
            ),
          ),

          // 2. Branded AI Sparkle Badge overlay
          if (showBadge)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      effectiveAccent,
                      effectivePrimary,
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: iconSize,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLogoImage(String path, Color fallbackColor) {
    if (path.isEmpty || path == 'assets/images/mayaai_logo.png') {
      return Image.asset(
        'assets/images/mayaai_logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        errorBuilder: (_, __, ___) => _buildFallback(fallbackColor),
      );
    }

    if (path.startsWith('data:image/')) {
      try {
        final commaIdx = path.indexOf(',');
        if (commaIdx != -1) {
          final base64Str = path.substring(commaIdx + 1);
          final bytes = base64Decode(base64Str);
          return Image.memory(
            bytes,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            isAntiAlias: true,
            errorBuilder: (_, __, ___) => _buildFallback(fallbackColor),
          );
        }
      } catch (_) {}
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        errorBuilder: (_, __, ___) => _buildFallback(fallbackColor),
      );
    }

    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        errorBuilder: (_, __, ___) => _buildFallback(fallbackColor),
      );
    }

    return _buildFallback(fallbackColor);
  }

  Widget _buildFallback(Color color) {
    return Container(
      color: color.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(Icons.school, size: size * 0.45, color: color),
    );
  }
}
