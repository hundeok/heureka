import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../app/theme/universe_theme.dart';
import '../simulation/cloud_body.dart';
import '../simulation/universe_simulation.dart';

/// Static Sky backdrop painter placed inside its own [RepaintBoundary].
/// Rasterized ONCE per viewport resize instead of re-creating shaders and
/// running two 45px full-screen blur passes at 60–120Hz.
class SkyBackdropPainter extends CustomPainter {
  SkyBackdropPainter({required this.theme});

  final UniverseThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = theme.backgroundGradient.createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Soft radial horizon & atmospheric glow (zero Gaussian blur pass).
    final horizonCenter = Offset(size.width * 0.5, size.height * 0.78);
    final horizonRadius = size.width * 0.78;
    final horizonPaint = Paint()
      ..shader = ui.Gradient.radial(horizonCenter, horizonRadius, [
        theme.horizonColor.withValues(alpha: 0.42),
        theme.horizonColor.withValues(alpha: 0.0),
      ]);
    canvas.drawCircle(horizonCenter, horizonRadius, horizonPaint);

    final atmosphereCenter = Offset(size.width * 0.16, size.height * 0.28);
    final atmosphereRadius = size.width * 0.48;
    final atmospherePaint = Paint()
      ..shader = ui.Gradient.radial(atmosphereCenter, atmosphereRadius, [
        theme.atmosphereColor.withValues(alpha: 0.10),
        theme.atmosphereColor.withValues(alpha: 0.0),
      ]);
    canvas.drawCircle(atmosphereCenter, atmosphereRadius, atmospherePaint);
  }

  @override
  bool shouldRepaint(covariant SkyBackdropPainter oldDelegate) =>
      oldDelegate.theme != theme;
}

/// Zero-blur, allocation-minimized foreground painter for live Idea Clouds and
/// semantic filaments. Holds persistent cached [Path] & [TextPainter] maps with
/// bounded eviction + proper native [TextPainter.dispose] for marathon sessions.
class UniversePainter extends CustomPainter {
  UniversePainter({required this.simulation, required this.theme})
    : _semanticsVersion = simulation.membershipVersion,
      _synthesisFill = Color.lerp(
        theme.cloudFillColors.first,
        HeurekaTokens.warm,
        0.16,
      )!,
      _categoryFills = List<Color>.unmodifiable(
        theme.categoryTints.map(
          (tint) => Color.lerp(theme.cloudFillColors.first, tint, 0.07)!,
        ),
      ),
      super(repaint: simulation) {
    _linePaint = Paint()
      ..color = theme.relationLineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    _cloudPaint = Paint()..color = theme.cloudFillColors.first;
    _cloudShadowPaint = Paint()..color = theme.cloudShadowColor;
    _selectedOuterPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0;
    _selectedInnerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
  }

  static const int _maxCacheEntries = 96;

  final UniverseSimulation simulation;
  final UniverseThemeData theme;
  final int _semanticsVersion;
  final Color _synthesisFill;
  final List<Color> _categoryFills;

  late final Paint _linePaint;
  late final Paint _cloudPaint;
  late final Paint _cloudShadowPaint;
  late final Paint _selectedOuterPaint;
  late final Paint _selectedInnerPaint;

  final Map<String, TextPainter> _textPainters = {};
  final Map<String, Path> _cloudPaths = {};
  int _lastPrunedMembershipVersion = -1;

  void disposeCaches() {
    for (final painter in _textPainters.values) {
      painter.dispose();
    }
    _textPainters.clear();
    _cloudPaths.clear();
  }

  void _pruneCachesIfNeeded() {
    final version = simulation.membershipVersion;
    if (version == _lastPrunedMembershipVersion) return;
    _lastPrunedMembershipVersion = version;
    if (_cloudPaths.length <= _maxCacheEntries &&
        _textPainters.length <= _maxCacheEntries) {
      return;
    }

    final liveIds = <String>{};
    final liveLabels = <String>{};
    for (var i = 0; i < simulation.bodies.length; i++) {
      final body = simulation.bodies[i];
      liveIds.add(body.id);
      liveLabels.add(body.label);
    }

    _cloudPaths.removeWhere((id, _) => !liveIds.contains(id));
    final staleLabels = <String>[];
    for (final entry in _textPainters.entries) {
      if (!liveLabels.contains(entry.key)) {
        entry.value.dispose();
        staleLabels.add(entry.key);
      }
    }
    for (var i = 0; i < staleLabels.length; i++) {
      _textPainters.remove(staleLabels[i]);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _pruneCachesIfNeeded();

    // 1. Draw Pre-Resolved Semantic Filaments (zero string split, zero map lookup)
    final bodies = simulation.bodies;
    final denseGraph = bodies.length >= 20;
    final selectedAtomId = simulation.selectedAtomId;
    final edges = simulation.resolvedEdges;

    for (var i = 0; i < edges.length; i++) {
      final edge = edges[i];
      final body1 = edge.first;
      final body2 = edge.second;
      final selected =
          body1.atomId == selectedAtomId || body2.atomId == selectedAtomId;
      if (denseGraph && !selected) {
        if (selectedAtomId != null || !edge.denseVisible) {
          continue;
        }
      }
      _linePaint
        ..color = selected
            ? theme.selectedGlowColor.withValues(alpha: 0.52)
            : theme.relationLineColor
        ..strokeWidth = selected ? 2.6 : 1.5;
      canvas.drawLine(body1.position, body2.position, _linePaint);
    }

    // 2. Draw Cloud Bodies (zero MaskFilter.blur, zero Color.lerp per frame)
    final categoryCount = _categoryFills.length;
    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      final fadeOpacity = body.isRemoving
          ? max(0.0, 1.0 - body.removalProgress)
          : body.spawnProgress;

      final currentOpacity = body.opacity * fadeOpacity;
      if (currentOpacity <= 0) continue;

      final baseFill = body.isSynthesis
          ? _synthesisFill
          : _categoryFills[body.categoryIndex % categoryCount];
      _cloudPaint.color = baseFill.withValues(alpha: currentOpacity);
      _cloudShadowPaint.color =
          (body.isSynthesis ? HeurekaTokens.warm : theme.cloudShadowColor)
              .withValues(
                alpha: currentOpacity * (body.isSynthesis ? 0.28 : 0.24),
              );

      if (body.atomId == selectedAtomId) {
        // Soft concentric non-blur halo (avoids expensive GPU offscreen blur pass).
        final haloRect = Rect.fromCenter(
          center: body.position,
          width: body.radius * body.scale * 2.35,
          height: body.radius * body.scale * 1.72,
        );
        _selectedOuterPaint.color = theme.selectedGlowColor.withValues(
          alpha: currentOpacity * 0.14,
        );
        _selectedInnerPaint.color = theme.selectedGlowColor.withValues(
          alpha: currentOpacity * 0.42,
        );
        canvas.drawOval(haloRect, _selectedOuterPaint);
        canvas.drawOval(haloRect, _selectedInnerPaint);
      }

      final cloudPath = _cloudPaths.putIfAbsent(
        body.id,
        () => _buildCloudPath(body.id, body.label),
      );
      canvas.save();
      canvas.translate(body.position.dx, body.position.dy);
      canvas.scale(body.radius * body.scale);
      canvas.save();
      canvas.translate(0, 0.045);
      canvas.drawPath(cloudPath, _cloudShadowPaint);
      canvas.restore();

      // Draw synthesis/kept halo behind the opaque cloud fill so the outer rim
      // forms one continuous silhouette without internal lobe seams.
      if (body.isSynthesis) {
        _linePaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.074
          ..color = HeurekaTokens.warm.withValues(alpha: currentOpacity * 0.80);
        canvas.drawPath(cloudPath, _linePaint);
      } else if (body.isKept) {
        _linePaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.056
          ..color = HeurekaTokens.accent.withValues(
            alpha: currentOpacity * 0.68,
          );
        canvas.drawPath(cloudPath, _linePaint);
      }

      canvas.drawPath(cloudPath, _cloudPaint);

      if (!body.isSynthesis && !body.isKept && body.rarityLevel > 0) {
        _linePaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = body.rarityLevel == 2 ? 0.032 : 0.018
          ..color = theme.rareParticleStyle.withValues(
            alpha: currentOpacity * (body.rarityLevel == 2 ? 0.55 : 0.28),
          );
        canvas.drawArc(
          const Rect.fromLTRB(-1.04, -0.75, 1.04, 0.75),
          -pi * 0.9,
          pi * 0.5,
          false,
          _linePaint,
        );
      }

      canvas.restore();

      // Text (Atom Label)
      var textPainter = _textPainters[body.label];
      if (textPainter == null) {
        textPainter = _buildLabelPainter(body);
        _textPainters[body.label] = textPainter;
      }

      if (currentOpacity >= 0.5) {
        textPainter.paint(
          canvas,
          Offset(
            body.position.dx - textPainter.width * 0.5,
            body.position.dy - textPainter.height * 0.5,
          ),
        );
      }
    }
  }

  TextPainter _buildLabelPainter(CloudBody body) {
    final maxWidth = max(body.radius * 2.0, body.visualHalfWidth * 1.62);
    final isSingleWord = !body.label.contains(' ') && !body.label.contains('-');
    var fontSize = 12.5;
    TextPainter buildWith(double size) {
      return TextPainter(
        text: TextSpan(
          text: body.label,
          style: TextStyle(
            color: theme.textColor,
            fontSize: size,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: maxWidth);
    }

    var painter = buildWith(fontSize);
    if (isSingleWord) {
      // Prevent ugly mid-word syllable breaks (e.g. "Bioluminescen / ce").
      while (painter.computeLineMetrics().length > 1 && fontSize > 10.0) {
        painter.dispose();
        fontSize -= 0.75;
        painter = buildWith(fontSize);
      }
    }
    return painter;
  }

  Path _buildCloudPath(String id, String label) {
    final hash = id.hashCode.abs();
    double unit(int shift) => ((hash >> shift) & 0xFF) / 255;
    final labelAspect = CloudBody.labelAspectFor(label);
    final lean = (unit(2) - 0.5) * 0.16;
    final path = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(lean, 0.15),
          width: 1.75 * labelAspect,
          height: 1.02,
        ),
      )
      ..addOval(
        Rect.fromCenter(
          center: Offset(-0.62 * labelAspect, -0.02 + unit(4) * 0.12),
          width: 0.94 + unit(6) * 0.22,
          height: 0.86 + unit(8) * 0.2,
        ),
      )
      ..addOval(
        Rect.fromCenter(
          center: Offset(0.63 * labelAspect, 0.04 - unit(10) * 0.12),
          width: 0.86 + unit(12) * 0.24,
          height: 0.78 + unit(14) * 0.2,
        ),
      )
      ..addOval(
        Rect.fromCenter(
          center: Offset(-0.22 + lean, -0.42),
          width: 0.96 + unit(16) * 0.2,
          height: 0.92 + unit(18) * 0.22,
        ),
      )
      ..addOval(
        Rect.fromCenter(
          center: Offset(0.3 + lean, -0.28 + unit(20) * 0.08),
          width: 0.82 + unit(22) * 0.2,
          height: 0.76 + unit(24) * 0.16,
        ),
      );
    return path;
  }

  @override
  bool shouldRepaint(covariant UniversePainter oldDelegate) {
    return oldDelegate.simulation != simulation || oldDelegate.theme != theme;
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    return simulation.bodies
        .map(
          (body) => CustomPainterSemantics(
            rect: Rect.fromCircle(
              center: body.position,
              radius: body.radius + 10,
            ),
            properties: SemanticsProperties(
              label: body.isSynthesis
                  ? 'Discovery cloud: ${body.label}'
                  : body.label,
              button: true,
              textDirection: TextDirection.ltr,
            ),
          ),
        )
        .toList(growable: false);
  };

  @override
  bool shouldRebuildSemantics(covariant UniversePainter oldDelegate) =>
      oldDelegate._semanticsVersion != simulation.membershipVersion;
}
