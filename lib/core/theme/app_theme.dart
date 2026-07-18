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
  static const _primaryValue = 0xFF803B83; // Maya Purple
  static const primaryColor = Color(_primaryValue);
  
  static const mayaGreen = Color(0xFF70B35B);
  static const mayaOrange = Color(0xFFE98243);
  static const mayaMutedPurple = Color(0xFFA07CA1);
  static const textSelection = Color(0xFFE58D52);

  static final lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFFAFAF9), // Soft warm off-white
    cardColor: const Color(0xFFFFFFFF), // Pure white cards
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      surface: const Color(0xFFFAFAF9),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: textSelection,
      selectionColor: Color(0x66E58D52), // 40% opacity
      selectionHandleColor: textSelection,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      MayaColors(
        primarySoft: Color(0xFFF3E8F4), // Light purple tint
        success: mayaGreen,
        warning: mayaOrange,
        destructive: Color(0xFFEF4444),
        info: mayaMutedPurple,
        gold: mayaOrange,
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
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: textSelection,
      selectionColor: Color(0x88E58D52), // 53% opacity for dark mode
      selectionHandleColor: textSelection,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      MayaColors(
        primarySoft: Color(0xFF2C2430), // Darker purple tint
        success: mayaGreen,
        warning: mayaOrange,
        destructive: Color(0xFFEF4444),
        info: mayaMutedPurple,
        gold: mayaOrange,
      ),
    ],
  );
}
