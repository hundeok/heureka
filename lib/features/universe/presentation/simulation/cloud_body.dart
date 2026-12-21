import 'dart:math';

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
  }) : labelAspect = labelAspectFor(label),
       idlePhase = (id.hashCode & 0xFFFF).toDouble(),
       _fieldAngle = _computeFieldAngle(id) {
    fieldUnitCos = cos(_fieldAngle);
    fieldUnitSin = sin(_fieldAngle);
    visualHalfWidth = radius * (0.63 * labelAspect + 0.56);
    visualHalfHeight = radius * 0.92;
  }

  static double labelAspectFor(String label) =>
      (1 + (label.length > 9 ? (label.length - 9) * 0.028 : 0.0)).clamp(
        1.0,
        1.52,
      );

  static double _computeFieldAngle(String value) {
    var hash = 28;
    for (final unit in value.codeUnits) {
      hash = 0x1fffffff & (hash * 31 + unit);
    }
    return ((hash % 10000) / 10000) * pi * 2;
  }

  final String id;
  final String atomId;
  final String label;
  final bool isSynthesis;
  final int categoryIndex;
  final int rarityLevel;

  /// Precomputed per-body constants to keep 120Hz physics allocation-free.
  final double labelAspect;
  final double idlePhase;
  final double _fieldAngle;
  late final double fieldUnitCos;
  late final double fieldUnitSin;

  /// Approximate horizontal half-width of the rendered 5-lobe cloud silhouette.
  late final double visualHalfWidth;

  /// Approximate vertical half-height of the rendered 5-lobe cloud silhouette.
  late final double visualHalfHeight;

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
