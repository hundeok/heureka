import 'package:flutter/material.dart';

class CloudBody {
  CloudBody({
    required this.id,
    required this.atomId,
    required this.label,
    required this.position,
    this.velocity = Offset.zero,
    this.radius = 40.0,
    this.opacity = 1.0,
    this.scale = 1.0,
    this.isDragging = false,
    this.isRemoving = false,
    this.isSynthesis = false,
    this.isKept = false,
    this.categoryIndex = 0,
    this.rarityLevel = 0,
  });

  final String id;
  final String atomId;
  final String label;
  final bool isSynthesis;
  final int categoryIndex;
  final int rarityLevel;

  Offset position;
  Offset velocity;
  double radius;
  double opacity;
  double scale;
  bool isDragging;
  bool isRemoving;
  bool isKept;
  double spawnProgress = 0.0;
  double removalProgress = 0.0;
  double successPulseRemaining = 0.0;
  double failedPulseRemaining = 0.0;
  bool isSleeping = false;
  double stillDuration = 0.0;
  Offset previousPosition = Offset.zero;

  // Physics properties
  double mass = 1.0;

  bool wasRecentlyDragged = false;
  double recentReleaseTimer = 0.0;
}
