import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../layout/constellation_map_layout.dart';

/// Interactive 60fps Spatial Constellation Star Map (Blueprint §15).
/// Renders saved discoveries as luminous stars linked by golden Idea DNA
/// evolution arcs and soft cerulean shared-concept filaments.
class ConstellationMapView extends StatefulWidget {
  const ConstellationMapView({
    super.key,
    required this.discoveries,
    required this.onSelect,
    this.strings = SkyStrings.en,
  });

  final List<Discovery> discoveries;
  final ValueChanged<Discovery> onSelect;
  final SkyStrings strings;

  @override
  State<ConstellationMapView> createState() => _ConstellationMapViewState();
}

class _ConstellationMapViewState extends State<ConstellationMapView> {
  final TransformationController _transformController =
      TransformationController();
  ConstellationMapLayout? _layout;
  List<String> _cachedIds = const [];
  bool _centered = false;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  ConstellationMapLayout _ensureLayout() {
    final ids = widget.discoveries.map((d) => d.id).toList(growable: false);
    if (_layout != null && _sameIds(_cachedIds, ids)) {
      return _layout!;
    }
    _cachedIds = ids;
    _layout = ConstellationMapLayout.compute(widget.discoveries);
    _centered = false;
    return _layout!;
  }

  bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _centerViewportIfNeeded(Size viewport, Size canvasSize) {
    if (_centered || viewport.isEmpty) return;
    _centered = true;
    final dx = (viewport.width - canvasSize.width) / 2;
    final dy = (viewport.height - canvasSize.height) / 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _transformController.value = Matrix4.translationValues(dx, dy, 0);
    });
  }

  void _handleTap(TapUpDetails details, ConstellationMapLayout layout) {
    final hit = layout.hitTest(details.localPosition);
    if (hit != null) {
      widget.onSelect(hit.discovery);
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = _ensureLayout();

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        _centerViewportIfNeeded(viewport, layout.canvasSize);

        return Stack(
          key: const Key('constellation-star-map'),
          children: [
            InteractiveViewer(
              transformationController: _transformController,
              constrained: false,
              boundaryMargin: const EdgeInsets.all(140),
              minScale: 0.65,
              maxScale: 2.2,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _handleTap(details, layout),
                child: SizedBox(
                  width: layout.canvasSize.width,
                  height: layout.canvasSize.height,
                  child: CustomPaint(
                    painter: _ConstellationMapPainter(layout: layout),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 18,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.84),
                    border: Border.all(color: Colors.white),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _LegendDot(color: HeurekaTokens.warm),
                      const SizedBox(width: 6),
                      Text(
                        widget.strings.starMapLegendDna,
                        style: const TextStyle(
                          color: HeurekaTokens.inkSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const _LegendDot(color: HeurekaTokens.accent),
                      const SizedBox(width: 6),
                      Text(
                        widget.strings.starMapLegendShared,
                        style: const TextStyle(
                          color: HeurekaTokens.inkSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ConstellationMapPainter extends CustomPainter {
  _ConstellationMapPainter({required this.layout});

  final ConstellationMapLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Subtle astronomical coordinate rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = HeurekaTokens.accent.withValues(alpha: 0.10);
    for (final factor in [0.18, 0.34, 0.48]) {
      canvas.drawCircle(
        center,
        min(size.width, size.height) * factor,
        ringPaint,
      );
    }

    // Constellation filaments (kinship first, golden Idea DNA evolution on top)
    final kinshipPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = HeurekaTokens.accent.withValues(alpha: 0.28);
    final lineagePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = HeurekaTokens.warm.withValues(alpha: 0.72);

    for (final link in layout.links) {
      if (link.kind != ConstellationLinkKind.kinship) continue;
      canvas.drawLine(
        layout.nodes[link.fromIndex].position,
        layout.nodes[link.toIndex].position,
        kinshipPaint,
      );
    }
    for (final link in layout.links) {
      if (link.kind != ConstellationLinkKind.lineage) continue;
      canvas.drawLine(
        layout.nodes[link.fromIndex].position,
        layout.nodes[link.toIndex].position,
        lineagePaint,
      );
    }

    // Luminous star nodes + crisp editorial labels
    for (final node in layout.nodes) {
      final isEvolved = node.generation > 1;
      final accent = isEvolved ? HeurekaTokens.warm : HeurekaTokens.accentDeep;

      final haloPaint = Paint()..color = accent.withValues(alpha: 0.14);
      canvas.drawCircle(node.position, node.radius * 1.75, haloPaint);

      final corePaint = Paint()..color = Colors.white.withValues(alpha: 0.96);
      canvas.drawCircle(node.position, node.radius, corePaint);

      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isEvolved ? 2.0 : 1.4
        ..color = accent.withValues(alpha: 0.82);
      canvas.drawCircle(node.position, node.radius, rimPaint);

      final sparkPaint = Paint()..color = accent;
      canvas.drawCircle(node.position, 3.2, sparkPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: node.discovery.title,
          style: const TextStyle(
            color: HeurekaTokens.ink,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: 152);

      textPainter.paint(
        canvas,
        Offset(
          node.position.dx - textPainter.width / 2,
          node.position.dy + node.radius + 7,
        ),
      );
      textPainter.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _ConstellationMapPainter oldDelegate) =>
      oldDelegate.layout != layout;
}
