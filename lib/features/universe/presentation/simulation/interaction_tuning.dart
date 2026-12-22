import 'package:flutter/foundation.dart';

@immutable
class InteractionTuning {
  const InteractionTuning({
    this.idleForce = 22,
    this.idleFrequencyX = 0.22,
    this.idleFrequencyY = 0.17,
    this.repulsionForce = 5800,
    this.semanticAttractionForce = 1.2,
    this.referenceFrameRetention = 0.95,
    this.releaseVelocityMultiplier = 0.55,
    this.minimumReleaseSpeed = 70,
    this.maximumReleaseSpeed = 1300,
    this.collisionOverlapRatio = 0.18,
    this.minimumClosingSpeed = 35,
    this.recentReleaseDuration = 0.8,
    this.collisionCooldownDuration = 2,
    this.spawnDuration = 0.42,
    this.spawnOutwardSpeed = 36,
    this.removalDuration = 0.5,
    this.flickRemovalSpeed = 1000,
    this.fusionDuration = const Duration(milliseconds: 240),
    this.successPulseDuration = 0.3,
    this.failedPulseDuration = 0.18,
  });

  final double idleForce;
  final double idleFrequencyX;
  final double idleFrequencyY;
  final double repulsionForce;
  final double semanticAttractionForce;
  final double referenceFrameRetention;
  final double releaseVelocityMultiplier;
  final double minimumReleaseSpeed;
  final double maximumReleaseSpeed;
  final double collisionOverlapRatio;
  final double minimumClosingSpeed;
  final double recentReleaseDuration;
  final double collisionCooldownDuration;
  final double spawnDuration;
  final double spawnOutwardSpeed;
  final double removalDuration;
  final double flickRemovalSpeed;
  final Duration fusionDuration;
  final double successPulseDuration;
  final double failedPulseDuration;
}

const defaultInteractionTuning = InteractionTuning();
