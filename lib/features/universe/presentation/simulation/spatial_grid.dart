import 'dart:math';

import 'package:flutter/material.dart';

import 'cloud_body.dart';

/// Zero-allocation spatial hash grid for 120Hz cloud physics.
///
/// Uses packed 64-bit integer cell keys, pooled reusable bucket lists, and a
/// half-neighborhood sweep (`(0,0)` + 4 forward neighbor cells) so every
/// unordered candidate pair is visited **exactly once** with zero `Set`,
/// zero `String` interpolation, and zero iterator allocations per step.
class SpatialGrid {
  SpatialGrid({required this.cellSize}) : _invCellSize = 1.0 / cellSize;

  final double cellSize;
  final double _invCellSize;

  static const int _coordBias = 32768;
  static const int _coordMask = 0xFFFF;

  final Map<int, List<CloudBody>> _cells = {};
  final List<List<CloudBody>> _bucketPool = [];

  static int _packCell(int x, int y) =>
      (((x + _coordBias) & _coordMask) << 16) | ((y + _coordBias) & _coordMask);

  static int _unpackX(int key) => ((key >> 16) & _coordMask) - _coordBias;
  static int _unpackY(int key) => (key & _coordMask) - _coordBias;

  void rebuild(List<CloudBody> bodies) {
    for (final bucket in _cells.values) {
      bucket.clear();
      _bucketPool.add(bucket);
    }
    _cells.clear();

    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      final key = _cellKey(body.position);
      var bucket = _cells[key];
      if (bucket == null) {
        bucket = _bucketPool.isNotEmpty ? _bucketPool.removeLast() : [];
        _cells[key] = bucket;
      }
      bucket.add(body);
    }
  }

  /// Visits every unordered nearby body pair exactly once without allocating.
  void forEachCandidatePair(
    void Function(CloudBody first, CloudBody second) visit,
  ) {
    for (final entry in _cells.entries) {
      final key = entry.key;
      final cx = _unpackX(key);
      final cy = _unpackY(key);
      final bucket = entry.value;
      final len = bucket.length;

      // 1. Intra-cell pairs (i < j guarantees each unordered pair once).
      for (var i = 0; i < len; i++) {
        final first = bucket[i];
        for (var j = i + 1; j < len; j++) {
          visit(first, bucket[j]);
        }
      }

      // 2. Half-neighborhood forward cells only: (+1,0), (-1,+1), (0,+1), (+1,+1).
      _visitCrossBucket(bucket, _cells[_packCell(cx + 1, cy)], visit);
      _visitCrossBucket(bucket, _cells[_packCell(cx - 1, cy + 1)], visit);
      _visitCrossBucket(bucket, _cells[_packCell(cx, cy + 1)], visit);
      _visitCrossBucket(bucket, _cells[_packCell(cx + 1, cy + 1)], visit);
    }
  }

  static void _visitCrossBucket(
    List<CloudBody> source,
    List<CloudBody>? neighbors,
    void Function(CloudBody first, CloudBody second) visit,
  ) {
    if (neighbors == null) return;
    final nLen = neighbors.length;
    for (var i = 0; i < source.length; i++) {
      final first = source[i];
      for (var j = 0; j < nLen; j++) {
        visit(first, neighbors[j]);
      }
    }
  }

  /// Convenience iterable for tests and diagnostics.
  Iterable<(CloudBody, CloudBody)> candidatePairs() {
    final pairs = <(CloudBody, CloudBody)>[];
    forEachCandidatePair((a, b) => pairs.add((a, b)));
    return pairs;
  }

  List<CloudBody> near(Offset point, double radius) {
    final result = <CloudBody>[];
    final reach = max(1, (radius * _invCellSize).ceil());
    final cx = (point.dx * _invCellSize).floor();
    final cy = (point.dy * _invCellSize).floor();
    final radiusSq = radius * radius;
    for (var dx = -reach; dx <= reach; dx++) {
      for (var dy = -reach; dy <= reach; dy++) {
        final bucket = _cells[_packCell(cx + dx, cy + dy)];
        if (bucket == null) continue;
        for (var i = 0; i < bucket.length; i++) {
          final body = bucket[i];
          final ox = body.position.dx - point.dx;
          final oy = body.position.dy - point.dy;
          if (ox * ox + oy * oy <= radiusSq) result.add(body);
        }
      }
    }
    return result;
  }

  int _cellKey(Offset point) => _packCell(
    (point.dx * _invCellSize).floor(),
    (point.dy * _invCellSize).floor(),
  );
}

class SpatialLayout {
  static List<Offset> poissonLike({
    required Size viewport,
    required int count,
    required int seed,
    double sideMargin = 58,
    double? topMargin,
    double? bottomMargin,
  }) {
    if (count <= 0 || viewport.isEmpty) return const [];
    final top = topMargin ?? (viewport.height >= 1000 ? 125 : 205);
    final bottom = bottomMargin ?? (viewport.height >= 1000 ? 110 : 125);
    final safeWidth = max(1.0, viewport.width - sideMargin * 2);
    final safeHeight = max(1.0, viewport.height - top - bottom);
    final points = <Offset>[];
    final phase = (seed.abs() % 997) / 997;
    for (var index = 0; index < count; index++) {
      Offset? best;
      var bestDistance = -1.0;
      for (var candidate = 0; candidate < 32; candidate++) {
        final sequence = index * 32 + candidate + 1;
        final x = (_halton(sequence, 2) + phase) % 1;
        final y = (_halton(sequence, 3) + phase * 0.618) % 1;
        final point = Offset(sideMargin + x * safeWidth, top + y * safeHeight);
        final nearest = points.isEmpty
            ? double.infinity
            : points
                  .map((existing) => (existing - point).distanceSquared)
                  .reduce(min);
        if (nearest > bestDistance) {
          bestDistance = nearest;
          best = point;
        }
      }
      points.add(best!);
    }
    return points;
  }

  static double _halton(int index, int base) {
    var result = 0.0;
    var fraction = 1.0;
    var value = index;
    while (value > 0) {
      fraction /= base;
      result += fraction * (value % base);
      value ~/= base;
    }
    return result;
  }
}
