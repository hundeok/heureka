import 'package:flutter/material.dart';

class UniverseThemeData {
  const UniverseThemeData({
    required this.name,
    required this.backgroundGradient,
    required this.cloudFillColors,
    required this.selectedGlowColor,
    required this.relationLineColor,
    required this.rareParticleStyle,
    required this.textColor,
    required this.ambientMotionMultiplier,
    required this.atmosphericOpacity,
  });

  final String name;
  final LinearGradient backgroundGradient;
  final List<Color> cloudFillColors;
  final Color selectedGlowColor;
  final Color relationLineColor;
  final Color rareParticleStyle;
  final Color textColor;
  final double ambientMotionMultiplier;
  final double atmosphericOpacity;

  static const sky = UniverseThemeData(
    name: 'Sky',
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFE3F2FD),
        Color(0xFFBBDEFB),
      ],
    ),
    cloudFillColors: [
      Color(0x88FFFFFF),
      Color(0x44FFFFFF),
    ],
    selectedGlowColor: Color(0xFF64B5F6),
    relationLineColor: Color(0x6664B5F6),
    rareParticleStyle: Color(0xFFFFD54F),
    textColor: Color(0xFF1565C0),
    ambientMotionMultiplier: 1.0,
    atmosphericOpacity: 0.3,
  );
}
