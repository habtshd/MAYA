import 'package:flutter/material.dart';

class MayaColors extends ThemeExtension<MayaColors> {
  final Color primarySoft;
  final Color success;
  final Color warning;
  final Color destructive;
  final Color info;
  final Color gold;

  const MayaColors({
    required this.primarySoft,
    required this.success,
    required this.warning,
    required this.destructive,
    required this.info,
    required this.gold,
  });

  @override
  ThemeExtension<MayaColors> copyWith({
    Color? primarySoft,
    Color? success,
    Color? warning,
    Color? destructive,
    Color? info,
    Color? gold,
  }) {
    return MayaColors(
      primarySoft: primarySoft ?? this.primarySoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      destructive: destructive ?? this.destructive,
      info: info ?? this.info,
      gold: gold ?? this.gold,
    );
  }

  @override
  ThemeExtension<MayaColors> lerp(ThemeExtension<MayaColors>? other, double t) {
    if (other is! MayaColors) return this;
    return MayaColors(
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      info: Color.lerp(info, other.info, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
    );
  }
}

class AppTheme {
  // Brand colors
  static const _primaryValue = 0xFFCD7F32; // Bronze Brand Color
  static const primaryColor = Color(_primaryValue);
  
  static const bronzeLight = Color(0xFFE3A869);
  static const bronzeDark = Color(0xFF8B5A2B);
  static const textSelection = bronzeLight;

  static final lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFFAFAF9), // Soft warm off-white
    cardColor: const Color(0xFFFFFFFF), // Pure white cards
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      surface: const Color(0xFFFAFAF9),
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
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: textSelection,
      selectionColor: Color(0x66E58D52), // 40% opacity
      selectionHandleColor: textSelection,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      MayaColors(
        primarySoft: Color(0xFFF0E6D2), // Light bronze tint
        success: Colors.green,
        warning: bronzeLight,
        destructive: Color(0xFFEF4444),
        info: primaryColor,
        gold: primaryColor,
      ),
    ],
  );

  static final darkTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF1A161E), // Deep charcoal with subtle purple undertone
    cardColor: const Color(0xFF241E29), // Slightly lighter surface
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF1A161E),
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
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: textSelection,
      selectionColor: Color(0x88E58D52), // 53% opacity for dark mode
      selectionHandleColor: textSelection,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      MayaColors(
        primarySoft: Color(0xFF382A1D), // Darker bronze tint
        success: Colors.green,
        warning: bronzeLight,
        destructive: Color(0xFFEF4444),
        info: primaryColor,
        gold: primaryColor,
      ),
    ],
  );
}
