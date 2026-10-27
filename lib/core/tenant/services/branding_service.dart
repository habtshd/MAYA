import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';

final brandingServiceProvider = Provider<BrandingService>((ref) {
  return BrandingService();
});

class BrandingService {
  ThemeData buildLightTheme(BrandingConfig branding) {
    final primary = branding.primaryColor;
    final secondary = branding.secondaryColor;
    final accent = branding.accentColor;

    final buttonBg = branding.buttonColor;
    final buttonFg = branding.buttonTextColor;
    final iconColor = branding.iconColor;
    final textColor = branding.textColor;
    final headerColor = branding.headerColor;

    return ThemeData(
      useMaterial3: true,
      fontFamily: branding.fontFamily.isNotEmpty ? branding.fontFamily : 'Inter',
      scaffoldBackgroundColor: const Color(0xFFFAFAF9),
      cardColor: const Color(0xFFFFFFFF),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        brightness: Brightness.light,
        surface: const Color(0xFFFAFAF9),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonBg,
          foregroundColor: buttonFg,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      iconTheme: IconThemeData(color: iconColor),
      primaryIconTheme: IconThemeData(color: iconColor),
      appBarTheme: AppBarTheme(
        backgroundColor: headerColor,
        elevation: 0,
        iconTheme: IconThemeData(color: iconColor),
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFFFFFFFF),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.3),
        selectionHandleColor: primary,
      ),
      extensions: <ThemeExtension<dynamic>>[
        MayaColors(
          primarySoft: primary.withValues(alpha: 0.15),
          success: const Color(0xFF16A34A),
          warning: accent,
          destructive: const Color(0xFFEF4444),
          info: primary,
          gold: primary,
        ),
      ],
    );
  }

  ThemeData buildDarkTheme(BrandingConfig branding) {
    final primary = branding.primaryColor;
    final secondary = branding.secondaryColor;
    final accent = branding.accentColor;
    final buttonBg = branding.buttonColor;
    final buttonFg = branding.buttonTextColor;
    final iconColor = branding.iconColor;
    final textColor = branding.textColorHex.isNotEmpty ? branding.textColor : Colors.white;
    final headerColor = branding.headerBackgroundColor.isNotEmpty ? branding.headerColor : const Color(0xFF241E29);

    return ThemeData(
      useMaterial3: true,
      fontFamily: branding.fontFamily.isNotEmpty ? branding.fontFamily : 'Inter',
      scaffoldBackgroundColor: const Color(0xFF1A161E),
      cardColor: const Color(0xFF241E29),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        brightness: Brightness.dark,
        surface: const Color(0xFF1A161E),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonBg,
          foregroundColor: buttonFg,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      iconTheme: IconThemeData(color: iconColor),
      primaryIconTheme: IconThemeData(color: iconColor),
      appBarTheme: AppBarTheme(
        backgroundColor: headerColor,
        elevation: 0,
        iconTheme: IconThemeData(color: iconColor),
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF241E29),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08), width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.4),
        selectionHandleColor: primary,
      ),
      extensions: <ThemeExtension<dynamic>>[
        MayaColors(
          primarySoft: primary.withValues(alpha: 0.25),
          success: const Color(0xFF22C55E),
          warning: accent,
          destructive: const Color(0xFFEF4444),
          info: primary,
          gold: primary,
        ),
      ],
    );
  }
}
