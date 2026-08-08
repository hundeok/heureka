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
  });

  final String id;
  final String atomId;
  final String label;
  
  Offset position;
  Offset velocity;
  double radius;
  double opacity;
  double scale;
  bool isDragging;
  bool isRemoving;
  double spawnProgress = 0.0;
  double removalProgress = 0.0;
  
  // Physics properties
  double mass = 1.0;
  
  // Cooldown for collision so we don't trigger 60 times a second
  double collisionCooldown = 0.0;
  
  bool wasRecentlyDragged = false;
  double recentReleaseTimer = 0.0;
}
