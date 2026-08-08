import 'package:flutter/material.dart';

abstract final class HeurekaTokens {
  static const ink = Color(0xFF17324A);
  static const inkSoft = Color(0xFF526B7E);
  static const inkFaint = Color(0xFF7890A1);
  static const paper = Color(0xFFF9FCFD);
  static const surface = Color(0xFFF3F8FA);
  static const line = Color(0xFFD9E7EC);
  static const accent = Color(0xFF4D829C);
  static const accentDeep = Color(0xFF2E617A);
  static const warm = Color(0xFFD5AA70);

  static const radiusSmall = 12.0;
  static const radiusMedium = 20.0;
  static const radiusLarge = 32.0;
  static const spaceSmall = 8.0;
  static const spaceMedium = 16.0;
  static const spaceLarge = 24.0;
  static const spaceXLarge = 36.0;

  static const motionShort = Duration(milliseconds: 180);
  static const motionMedium = Duration(milliseconds: 320);

  static ThemeData materialTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.light,
      surface: paper,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      fontFamilyFallback: const ['Apple SD Gothic Neo', 'Noto Sans KR'],
      textTheme: ThemeData.light().textTheme.apply(
        bodyColor: ink,
        displayColor: ink,
        fontFamily: 'SF Pro Display',
        fontFamilyFallback: const ['Apple SD Gothic Neo', 'Noto Sans KR'],
      ),
    );
  }
}

class UniverseThemeData {
  const UniverseThemeData({
    required this.name,
    required this.backgroundGradient,
    required this.horizonColor,
    required this.atmosphereColor,
    required this.cloudFillColors,
    required this.cloudShadowColor,
    required this.selectedGlowColor,
    required this.relationLineColor,
    required this.rareParticleStyle,
    required this.textColor,
    required this.categoryTints,
    required this.ambientMotionMultiplier,
    required this.atmosphericOpacity,
  });

  final String name;
  final LinearGradient backgroundGradient;
  final Color horizonColor;
  final Color atmosphereColor;
  final List<Color> cloudFillColors;
  final Color cloudShadowColor;
  final Color selectedGlowColor;
  final Color relationLineColor;
  final Color rareParticleStyle;
  final Color textColor;
  final List<Color> categoryTints;
  final double ambientMotionMultiplier;
  final double atmosphericOpacity;

  static const sky = UniverseThemeData(
    name: 'Sky',
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, 0.56, 1],
      colors: [Color(0xFFC9E3EE), Color(0xFFE8F3F5), Color(0xFFF8F4EA)],
    ),
    horizonColor: Color(0xFFFFF8E8),
    atmosphereColor: Color(0xFFB8D7E1),
    cloudFillColors: [Color(0xF4FFFFFF), Color(0xFFDDEBF0)],
    cloudShadowColor: Color(0x304D7890),
    selectedGlowColor: Color(0xFF5D94AA),
    relationLineColor: Color(0x505F899B),
    rareParticleStyle: HeurekaTokens.warm,
    textColor: HeurekaTokens.ink,
    categoryTints: [
      Color(0xFFB8D9DF),
      Color(0xFFD7C8B7),
      Color(0xFFC7D5C2),
      Color(0xFFD3C8D8),
    ],
    ambientMotionMultiplier: 1,
    atmosphericOpacity: 0.28,
  );
}
