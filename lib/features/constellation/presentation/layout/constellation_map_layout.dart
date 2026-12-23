import 'dart:math';

import 'package:flutter/material.dart';

import '../../../universe/domain/entities/discovery.dart';

enum ConstellationLinkKind { lineage, kinship }

class ConstellationStarNode {
  const ConstellationStarNode({
    required this.discovery,
    required this.position,
    required this.radius,
    required this.generation,
  });

  final Discovery discovery;
  final Offset position;
  final double radius;
  final int generation;
}

class ConstellationLink {
  const ConstellationLink({
    required this.fromIndex,
    required this.toIndex,
    required this.kind,
    required this.strength,
  });

  final int fromIndex;
  final int toIndex;
  final ConstellationLinkKind kind;
  final double strength;
}

/// Deterministic force-clustered spatial layout for the Constellation Star Map
/// (Blueprint §15). Pure Dart geometry so it runs identically in tests and UI.
class ConstellationMapLayout {
  const ConstellationMapLayout({
    required this.canvasSize,
    required this.nodes,
    required this.links,
  });

  final Size canvasSize;
  final List<ConstellationStarNode> nodes;
  final List<ConstellationLink> links;

  static ConstellationMapLayout compute(
    List<Discovery> discoveries, {
    Size minSize = const Size(640, 640),
  }) {
    if (discoveries.isEmpty) {
      return ConstellationMapLayout(
        canvasSize: minSize,
        nodes: const [],
        links: const [],
      );
    }

    final n = discoveries.length;
    final dynamicSide = max(
      minSize.width,
      min(1600.0, 420.0 + sqrt(n) * 190.0),
    );
    final size = Size(dynamicSide, max(minSize.height, dynamicSide * 0.92));
    final center = Offset(size.width / 2, size.height / 2);

    final indexById = <String, int>{
      for (var i = 0; i < n; i++) discoveries[i].id: i,
    };

    // Build lineage (parent -> child) and thematic kinship (shared atoms/tags) links.
    final links = <ConstellationLink>[];
    final seenPairs = <String>{};

    for (var i = 0; i < n; i++) {
      final parentId = discoveries[i].lineage?.parentDiscoveryId;
      if (parentId != null && indexById.containsKey(parentId)) {
        final pIdx = indexById[parentId]!;
        if (pIdx != i) {
          final key = pIdx < i ? '$pIdx::$i' : '$i::$pIdx';
          if (seenPairs.add(key)) {
            links.add(
              ConstellationLink(
                fromIndex: pIdx,
                toIndex: i,
                kind: ConstellationLinkKind.lineage,
                strength: 1.0,
              ),
            );
          }
        }
      }
    }

    for (var i = 0; i < n; i++) {
      final atomsA = discoveries[i].atomIds.toSet();
      final tagsA = discoveries[i].tags.toSet();
      for (var j = i + 1; j < n; j++) {
        final key = '$i::$j';
        if (seenPairs.contains(key)) continue;
        final sharedAtoms = atomsA
            .intersection(discoveries[j].atomIds.toSet())
            .length;
        final sharedTags = tagsA
            .intersection(discoveries[j].tags.toSet())
            .length;
        if (sharedAtoms > 0 || sharedTags >= 2) {
          seenPairs.add(key);
          links.add(
            ConstellationLink(
              fromIndex: i,
              toIndex: j,
              kind: ConstellationLinkKind.kinship,
              strength: sharedAtoms > 0 ? 0.72 : 0.45,
            ),
          );
        }
      }
    }

    // Golden-angle spiral initial placement for uniform, deterministic spacing.
    final positions = List<Offset>.generate(n, (i) {
      if (n == 1) return center;
      final angle = i * 2.399963229728653; // golden angle in radians
      final radius = min(size.width, size.height) * 0.34 * sqrt((i + 0.5) / n);
      return center + Offset(cos(angle) * radius, sin(angle) * radius);
    });

    // 48 iterations of gentle spring attraction + strong overlap repulsion.
    const padding = 88.0;
    const minSep = 148.0;
    for (var iter = 0; iter < 48; iter++) {
      final forces = List<Offset>.filled(n, Offset.zero);

      // Pairwise repulsion to guarantee legible labels and zero star overlap.
      for (var i = 0; i < n; i++) {
        for (var j = i + 1; j < n; j++) {
          var delta = positions[j] - positions[i];
          var dist = delta.distance;
          if (dist < 0.01) {
            delta = Offset(cos(i + j + 1.0), sin(i + j + 1.0));
            dist = 1.0;
          }
          if (dist < minSep * 1.45) {
            final push = (minSep * 1.45 - dist) * 0.22;
            final dir = delta / dist;
            forces[i] -= dir * push;
            forces[j] += dir * push;
          }
        }
      }

      // Spring attraction along lineage & thematic constellation links.
      for (final link in links) {
        final delta = positions[link.toIndex] - positions[link.fromIndex];
        final dist = delta.distance;
        final target = link.kind == ConstellationLinkKind.lineage
            ? 168.0
            : 196.0;
        if (dist > 0.1) {
          final pull = (dist - target) * 0.08 * link.strength;
          final dir = delta / dist;
          forces[link.fromIndex] += dir * pull;
          forces[link.toIndex] -= dir * pull;
        }
      }

      // Soft gravity toward canvas center so isolated stars stay framed.
      for (var i = 0; i < n; i++) {
        forces[i] += (center - positions[i]) * 0.018;
        final next = positions[i] + forces[i] * 0.45;
        positions[i] = Offset(
          next.dx.clamp(padding, size.width - padding).toDouble(),
          next.dy.clamp(padding, size.height - padding).toDouble(),
        );
      }
    }

    final nodes = List<ConstellationStarNode>.generate(n, (i) {
      final d = discoveries[i];
      final gen = d.lineage?.generation ?? 1;
      final radius = (11.0 + min(gen - 1, 3) * 2.2 + d.noveltyScore * 3.0)
          .clamp(11.0, 20.0);
      return ConstellationStarNode(
        discovery: d,
        position: positions[i],
        radius: radius,
        generation: gen,
      );
    }, growable: false);

    return ConstellationMapLayout(
      canvasSize: size,
      nodes: List<ConstellationStarNode>.unmodifiable(nodes),
      links: List<ConstellationLink>.unmodifiable(links),
    );
  }

  ConstellationStarNode? hitTest(Offset point, {double hitRadius = 38.0}) {
    ConstellationStarNode? best;
    var bestDist = double.infinity;
    for (final node in nodes) {
      final dist = (node.position - point).distance;
      if (dist <= max(hitRadius, node.radius + 18) && dist < bestDist) {
        best = node;
        bestDist = dist;
      }
    }
    return best;
  }
}
