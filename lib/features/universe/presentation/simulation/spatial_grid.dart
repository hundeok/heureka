import 'dart:math';

import 'package:flutter/material.dart';

import 'cloud_body.dart';

class SpatialGrid {
  SpatialGrid({required this.cellSize});

  final double cellSize;
  final Map<(int, int), List<CloudBody>> _cells = {};

  void rebuild(Iterable<CloudBody> bodies) {
    _cells.clear();
    for (final body in bodies) {
      _cells.putIfAbsent(_cell(body.position), () => []).add(body);
    }
  }

  Iterable<(CloudBody, CloudBody)> candidatePairs() sync* {
    final emitted = <String>{};
    for (final entry in _cells.entries) {
      final (x, y) = entry.key;
      for (var dx = -1; dx <= 1; dx++) {
        for (var dy = -1; dy <= 1; dy++) {
          final neighbors = _cells[(x + dx, y + dy)];
          if (neighbors == null) continue;
          for (final first in entry.value) {
            for (final second in neighbors) {
              if (identical(first, second)) continue;
              final key = first.id.compareTo(second.id) < 0
                  ? '${first.id}::${second.id}'
                  : '${second.id}::${first.id}';
              if (emitted.add(key)) yield (first, second);
            }
          }
        }
      }
    }
  }

  List<CloudBody> near(Offset point, double radius) {
    final result = <CloudBody>[];
    final reach = max(1, (radius / cellSize).ceil());
    final (x, y) = _cell(point);
    for (var dx = -reach; dx <= reach; dx++) {
      for (var dy = -reach; dy <= reach; dy++) {
        for (final body in _cells[(x + dx, y + dy)] ?? const <CloudBody>[]) {
          if ((body.position - point).distance <= radius) result.add(body);
        }
      }
    }
    return result;
  }

  (int, int) _cell(Offset point) =>
      ((point.dx / cellSize).floor(), (point.dy / cellSize).floor());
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
