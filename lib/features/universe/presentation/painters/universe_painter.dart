import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../app/theme/universe_theme.dart';
import '../simulation/universe_simulation.dart';

// Moved text cache out to allow reuse across painter instances if needed.
// For now, it lives in the painter, but we do not clear it on repaint unless explicitly needed.
class UniversePainter extends CustomPainter {
  UniversePainter({required this.simulation, required this.theme})
    : super(repaint: simulation) {
    _linePaint = Paint()
      ..color = theme.relationLineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    _bgPaint = Paint()..style = PaintingStyle.fill;

    _cloudPaint = Paint()
      ..color = theme.cloudFillColors.first
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);

    _corePaint = Paint()
      ..color = theme.cloudFillColors.last
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    _selectedPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
  }

  final UniverseSimulation simulation;
  final UniverseThemeData theme;
  late final Paint _linePaint;
  late final Paint _bgPaint;

  late final Paint _cloudPaint;
  late final Paint _corePaint;
  late final Paint _selectedPaint;

  final Map<String, TextPainter> _textPainters = {};

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Background
    _bgPaint.shader = theme.backgroundGradient.createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, _bgPaint);

    // 2. Draw Edges
    // Using pre-computed activeEdgePairs from the simulation.
    for (final edgeKey in simulation.activeEdgePairs) {
      final parts = edgeKey.split('::');
      if (parts.length != 2) continue;

      final body1 = simulation.bodyById[parts[0]];
      final body2 = simulation.bodyById[parts[1]];

      if (body1 != null && body2 != null) {
        final selected =
            body1.atomId == simulation.selectedAtomId ||
            body2.atomId == simulation.selectedAtomId;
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
      // Compute visual properties based on progress (read-only)
      final fadeOpacity = body.isRemoving
          ? max(0.0, 1.0 - body.removalProgress)
          : body.spawnProgress;

      final currentOpacity = body.opacity * fadeOpacity;

      if (currentOpacity <= 0) continue;

      _cloudPaint.color = theme.cloudFillColors.first.withValues(
        alpha: currentOpacity,
      );
      if (body.atomId == simulation.selectedAtomId) {
        _selectedPaint.color = theme.selectedGlowColor.withValues(
          alpha: currentOpacity * 0.42,
        );
        canvas.drawCircle(
          body.position,
          body.radius * body.scale * 1.08,
          _selectedPaint,
        );
      }
      canvas.drawCircle(body.position, body.radius * body.scale, _cloudPaint);

      final lobeRadius = body.radius * body.scale * 0.58;
      final lobeAngle = (body.id.hashCode % 360) * pi / 180;
      final lobeOffset = body.radius * body.scale * 0.42;
      canvas.drawCircle(
        body.position + Offset(cos(lobeAngle), sin(lobeAngle)) * lobeOffset,
        lobeRadius,
        _cloudPaint,
      );
      canvas.drawCircle(
        body.position - Offset(cos(lobeAngle), sin(lobeAngle)) * lobeOffset,
        lobeRadius * 0.86,
        _cloudPaint,
      );

      _corePaint.color = theme.cloudFillColors.last.withValues(
        alpha: currentOpacity,
      );
      canvas.drawCircle(
        body.position,
        body.radius * body.scale * 0.7,
        _corePaint,
      );

      // Text (Atom Label)
      var textPainter = _textPainters[body.label];
      if (textPainter == null) {
        final textSpan = TextSpan(
          text: body.label,
          style: TextStyle(
            color: theme.textColor,
            fontSize: 14.0,
            fontWeight: FontWeight.w600,
          ),
        );
        textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        );
        textPainter.layout(maxWidth: body.radius * 2);
        _textPainters[body.label] = textPainter;
      }

      // Reuse the cached label layout. During the first half of spawn and final
      // half of removal the label stays hidden instead of allocating per frame.
      if (currentOpacity >= 0.5) {
        final textOffset = Offset(
          body.position.dx - textPainter.width / 2,
          body.position.dy - textPainter.height / 2,
        );
        textPainter.paint(canvas, textOffset);
      }
    }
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
              label: body.label,
              button: true,
              textDirection: TextDirection.ltr,
            ),
          ),
        )
        .toList(growable: false);
  };

  @override
  bool shouldRebuildSemantics(covariant UniversePainter oldDelegate) => true;
}
