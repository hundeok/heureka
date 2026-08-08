import 'dart:math';

import 'package:flutter/material.dart';

import 'cloud_body.dart';

class SpatialMetrics {
  const SpatialMetrics({
    required this.averageNearestNeighborDistance,
    required this.occupancyRatio,
    required this.centerConcentration,
    required this.overlapCount,
    required this.sleepingRatio,
  });

  final double averageNearestNeighborDistance;
  final double occupancyRatio;
  final double centerConcentration;
  final int overlapCount;
  final double sleepingRatio;

  factory SpatialMetrics.measure(List<CloudBody> bodies, Size viewport) {
    if (bodies.isEmpty || viewport.isEmpty) {
      return const SpatialMetrics(
        averageNearestNeighborDistance: 0,
        occupancyRatio: 0,
        centerConcentration: 0,
        overlapCount: 0,
        sleepingRatio: 0,
      );
    }
    var nearestTotal = 0.0;
    var overlaps = 0;
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = -double.infinity;
    var maxY = -double.infinity;
    for (var index = 0; index < bodies.length; index++) {
      final body = bodies[index];
      minX = min(minX, body.position.dx - body.radius);
      minY = min(minY, body.position.dy - body.radius);
      maxX = max(maxX, body.position.dx + body.radius);
      maxY = max(maxY, body.position.dy + body.radius);
      var nearest = double.infinity;
      for (var other = 0; other < bodies.length; other++) {
        if (index == other) continue;
        final distance = (body.position - bodies[other].position).distance;
        nearest = min(nearest, distance);
        if (other > index && distance < body.radius + bodies[other].radius) {
          overlaps++;
        }
      }
      if (nearest.isFinite) nearestTotal += nearest;
    }
    final boundsArea = max(0, maxX - minX) * max(0, maxY - minY);
    final center = viewport.center(Offset.zero);
    final halfDiagonal = center.distance;
    final averageCenterDistance =
        bodies
            .map((body) => (body.position - center).distance)
            .reduce((a, b) => a + b) /
        bodies.length;
    return SpatialMetrics(
      averageNearestNeighborDistance: bodies.length == 1
          ? 0
          : nearestTotal / bodies.length,
      occupancyRatio: (boundsArea / (viewport.width * viewport.height)).clamp(
        0,
        1,
      ),
      centerConcentration:
          1 - (averageCenterDistance / max(1, halfDiagonal)).clamp(0, 1),
      overlapCount: overlaps,
      sleepingRatio:
          bodies.where((body) => body.isSleeping).length / bodies.length,
    );
  }
}
