import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';

class TenantBrandingLogo extends StatelessWidget {
  final Organization tenant;
  final double size;
  final double iconSize;

  const TenantBrandingLogo({
    super.key,
    required this.tenant,
    this.size = 38,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final logoPath = tenant.branding.logo;
    final primaryColor = tenant.branding.primaryColor;

    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: _buildImageOrFallback(logoPath, primaryColor),
      ),
    );
  }

  Widget _buildImageOrFallback(String logoPath, Color primaryColor) {
    if (logoPath.startsWith('data:image/')) {
      try {
        final commaIdx = logoPath.indexOf(',');
        if (commaIdx != -1) {
          final base64Str = logoPath.substring(commaIdx + 1);
          final bytes = base64Decode(base64Str);
          return Image.memory(
            bytes,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallback(primaryColor),
          );
        }
      } catch (_) {}
    }

    if (logoPath.startsWith('http://') || logoPath.startsWith('https://')) {
      return Image.network(
        logoPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallback(primaryColor),
      );
    }

    if (logoPath.isNotEmpty && logoPath.startsWith('assets/')) {
      return Image.asset(
        logoPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallback(primaryColor),
      );
    }

    return _buildFallback(primaryColor);
  }

  Widget _buildFallback(Color primaryColor) {
    final initials = tenant.name.isNotEmpty ? tenant.name.substring(0, 1).toUpperCase() : 'S';
    return Container(
      color: primaryColor.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.45,
        ),
      ),
    );
  }
}
