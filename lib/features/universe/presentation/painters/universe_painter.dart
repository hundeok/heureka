import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../app/theme/universe_theme.dart';
import '../simulation/cloud_body.dart';
import '../simulation/universe_simulation.dart';

class UniversePainter extends CustomPainter {
  UniversePainter({required this.simulation, required this.theme})
    : _semanticsVersion = simulation.membershipVersion,
      super(repaint: simulation) {
    _linePaint = Paint()
      ..color = theme.relationLineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    _bgPaint = Paint()..style = PaintingStyle.fill;

    _atmospherePaint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 45);

    _cloudPaint = Paint()..color = theme.cloudFillColors.first;

    _cloudShadowPaint = Paint()..color = theme.cloudShadowColor;

    _selectedPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
  }

  final UniverseSimulation simulation;
  final UniverseThemeData theme;
  final int _semanticsVersion;
  late final Paint _linePaint;
  late final Paint _bgPaint;
  late final Paint _atmospherePaint;

  late final Paint _cloudPaint;
  late final Paint _cloudShadowPaint;
  late final Paint _selectedPaint;

  final Map<String, TextPainter> _textPainters = {};
  final Map<String, Path> _cloudPaths = {};

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Background
    _bgPaint.shader = theme.backgroundGradient.createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, _bgPaint);
    _atmospherePaint.color = theme.horizonColor.withValues(alpha: 0.42);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.78),
        width: size.width * 1.35,
        height: size.height * 0.26,
      ),
      _atmospherePaint,
    );
    _atmospherePaint.color = theme.atmosphereColor.withValues(alpha: 0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.16, size.height * 0.28),
        width: size.width * 0.72,
        height: size.height * 0.18,
      ),
      _atmospherePaint,
    );

    // 2. Draw Edges
    final denseGraph = simulation.bodies.length >= 20;
    for (final edgeKey in simulation.activeEdgePairs) {
      final parts = edgeKey.split('::');
      if (parts.length != 2) continue;

      final body1 = simulation.bodyById[parts[0]];
      final body2 = simulation.bodyById[parts[1]];

      if (body1 != null && body2 != null) {
        final selected =
            body1.atomId == simulation.selectedAtomId ||
            body2.atomId == simulation.selectedAtomId;
        if (denseGraph && !selected) {
          if (simulation.selectedAtomId != null ||
              edgeKey.hashCode.abs() % 4 != 0) {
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
    }

    // 3. Draw Cloud Bodies
    for (final body in simulation.bodies) {
      final fadeOpacity = body.isRemoving
          ? max(0.0, 1.0 - body.removalProgress)
          : body.spawnProgress;

      final currentOpacity = body.opacity * fadeOpacity;
      if (currentOpacity <= 0) continue;

      final baseFill = body.isSynthesis
          ? Color.lerp(theme.cloudFillColors.first, HeurekaTokens.warm, 0.16)!
          : Color.lerp(
              theme.cloudFillColors.first,
              theme.categoryTints[body.categoryIndex %
                  theme.categoryTints.length],
              0.07,
            )!;
      _cloudPaint.color = baseFill.withValues(alpha: currentOpacity);
      _cloudShadowPaint.color =
          (body.isSynthesis ? HeurekaTokens.warm : theme.cloudShadowColor)
              .withValues(
                alpha: currentOpacity * (body.isSynthesis ? 0.28 : 0.24),
              );

      if (body.atomId == simulation.selectedAtomId) {
        _selectedPaint.color = theme.selectedGlowColor.withValues(
          alpha: currentOpacity * 0.42,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: body.position,
            width: body.radius * body.scale * 2.35,
            height: body.radius * body.scale * 1.72,
          ),
          _selectedPaint,
        );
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
        final synthRim = _linePaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.074
          ..color = HeurekaTokens.warm.withValues(alpha: currentOpacity * 0.80);
        canvas.drawPath(cloudPath, synthRim);
      } else if (body.isKept) {
        final keptRim = _linePaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.056
          ..color = HeurekaTokens.accent.withValues(
            alpha: currentOpacity * 0.68,
          );
        canvas.drawPath(cloudPath, keptRim);
      }

      canvas.drawPath(cloudPath, _cloudPaint);

      if (!body.isSynthesis && !body.isKept && body.rarityLevel > 0) {
        final rarityPaint = _linePaint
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
          rarityPaint,
        );
      }
      _linePaint.style = PaintingStyle.stroke;

      canvas.restore();

      // Text (Atom Label)
      var textPainter = _textPainters[body.label];
      if (textPainter == null) {
        final textSpan = TextSpan(
          text: body.label,
          style: TextStyle(
            color: theme.textColor,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        );
        textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        );
        textPainter.layout(
          maxWidth: max(body.radius * 2.0, body.visualHalfWidth * 1.56),
        );
        _textPainters[body.label] = textPainter;
      }

      if (currentOpacity >= 0.5) {
        final textOffset = Offset(
          body.position.dx - textPainter.width / 2,
          body.position.dy - textPainter.height / 2,
        );
        textPainter.paint(canvas, textOffset);
      }
    }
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
  bool shouldRebuildSemantics(covariant UniversePainter oldDelegate) {
    return oldDelegate._semanticsVersion != _semanticsVersion ||
        oldDelegate.simulation != simulation;
  }
}
