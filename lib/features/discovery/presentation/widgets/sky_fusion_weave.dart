import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/universe_theme.dart';

/// Zero-overhead pure-vector orbital convergence graphic displayed briefly
/// inside [DiscoverySheet] while live AI synthesizes an uncurated / Gen 2+
/// collision. Uses only vector circles/arcs (< 0.1ms/frame, zero blur).
class SkyFusionWeave extends StatefulWidget {
  const SkyFusionWeave({super.key, required this.statusText});

  final String statusText;

  @override
  State<SkyFusionWeave> createState() => _SkyFusionWeaveState();
}

class _SkyFusionWeaveState extends State<SkyFusionWeave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('live-fusion-weave'),
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 156,
            height: 156,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _SkyFusionWeavePainter(progress: _controller.value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.statusText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: HeurekaTokens.inkSoft,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkyFusionWeavePainter extends CustomPainter {
  const _SkyFusionWeavePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final theta = progress * math.pi * 2;
    final breath = 0.5 + 0.5 * math.sin(theta);

    // 1. Concentric serene orbital guide rings
    final outerRing = Paint()
      ..color = HeurekaTokens.line.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, 62, outerRing);
    canvas.drawCircle(
      center,
      38 + breath * 4,
      Paint()
        ..color = HeurekaTokens.accent.withValues(alpha: 0.18 + breath * 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // 2. Sweeping warm golden filament arc
    final arcRect = Rect.fromCircle(center: center, radius: 50);
    canvas.drawArc(
      arcRect,
      theta - 0.6,
      math.pi * 0.72,
      false,
      Paint()
        ..color = HeurekaTokens.warm.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.8,
    );
    canvas.drawArc(
      arcRect,
      theta + math.pi - 0.6,
      math.pi * 0.52,
      false,
      Paint()
        ..color = HeurekaTokens.accent.withValues(alpha: 0.34)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.4,
    );

    // 3. Two harmonic ingredient orbs spiraling closer and farther gracefully
    final orbitRadius = 46 - 14 * math.sin(theta * 0.5).abs();
    final orbA = Offset(
      center.dx + math.cos(theta) * orbitRadius,
      center.dy + math.sin(theta) * orbitRadius * 0.78,
    );
    final orbB = Offset(
      center.dx + math.cos(theta + math.pi) * orbitRadius,
      center.dy + math.sin(theta + math.pi) * orbitRadius * 0.78,
    );

    // Subtle connecting thread between the two thoughts
    canvas.drawLine(
      orbA,
      orbB,
      Paint()
        ..color = HeurekaTokens.warm.withValues(alpha: 0.24)
        ..strokeWidth = 1.0,
    );

    // Soft halo + crisp core for Orb A (warm gold)
    canvas.drawCircle(
      orbA,
      14,
      Paint()..color = HeurekaTokens.warm.withValues(alpha: 0.14),
    );
    canvas.drawCircle(orbA, 6.5, Paint()..color = HeurekaTokens.warm);

    // Soft halo + crisp core for Orb B (sky slate accent)
    canvas.drawCircle(
      orbB,
      14,
      Paint()..color = HeurekaTokens.accent.withValues(alpha: 0.14),
    );
    canvas.drawCircle(orbB, 6.5, Paint()..color = HeurekaTokens.accentDeep);

    // 4. Breathing central spark star
    final coreRadius = 3.5 + breath * 2.2;
    canvas.drawCircle(
      center,
      coreRadius + 6,
      Paint()
        ..color = HeurekaTokens.warm.withValues(alpha: 0.12 + breath * 0.1),
    );
    canvas.drawCircle(center, coreRadius, Paint()..color = HeurekaTokens.ink);
  }

  @override
  bool shouldRepaint(covariant _SkyFusionWeavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
