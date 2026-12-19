import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/universe_theme.dart';
import '../providers/universe_provider.dart';
import '../widgets/sky_onboarding_overlay.dart';
import '../widgets/universe_canvas.dart';

class UniversePage extends ConsumerWidget {
  const UniversePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeEventIds = ref.watch(activeEventIdsProvider);
    final manifest = ref.watch(packManifestProvider).asData?.value;
    final activeEventTitle = activeEventIds.isEmpty || manifest == null
        ? null
        : manifest.eventById(activeEventIds.first)?.title;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const UniverseCanvas(),
          const SkyOnboardingOverlay(),
          SafeArea(
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 72, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HEUREKA',
                      style: TextStyle(
                        color: HeurekaTokens.ink,
                        fontSize: 13,
                        letterSpacing: 2.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Touch a thought. See what gathers.',
                      style: TextStyle(
                        color: HeurekaTokens.inkSoft,
                        fontSize: 12,
                      ),
                    ),
                    if (activeEventTitle != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        key: const Key('world-event-indicator'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: HeurekaTokens.warm.withValues(alpha: 0.14),
                          border: Border.all(
                            color: HeurekaTokens.warm.withValues(alpha: 0.36),
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '✦ $activeEventTitle',
                          style: const TextStyle(
                            color: HeurekaTokens.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 14,
            child: SafeArea(
              child: Semantics(
                label: 'Open settings',
                button: true,
                child: Material(
                  key: const Key('settings-control'),
                  color: HeurekaTokens.paper.withValues(alpha: 0.78),
                  shape: const CircleBorder(
                    side: BorderSide(color: Color(0xBFFFFFFF)),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.push('/settings'),
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: HeurekaTokens.inkSoft,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 18,
            child: SafeArea(
              child: Semantics(
                label: 'Open your Constellation',
                button: true,
                child: Material(
                  key: const Key('constellation-control'),
                  color: HeurekaTokens.paper.withValues(alpha: 0.82),
                  shape: const StadiumBorder(
                    side: BorderSide(color: Color(0xBFFFFFFF)),
                  ),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => context.push('/constellation'),
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(14, 10, 16, 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ConstellationMark(),
                          SizedBox(width: 9),
                          Text(
                            'Constellation',
                            style: TextStyle(
                              color: HeurekaTokens.inkSoft,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConstellationMark extends StatelessWidget {
  const _ConstellationMark();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 21,
    child: CustomPaint(painter: _ConstellationMarkPainter()),
  );
}

class _ConstellationMarkPainter extends CustomPainter {
  const _ConstellationMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = HeurekaTokens.accent.withValues(alpha: 0.35)
      ..strokeWidth = 0.8;
    final point = Paint()..color = HeurekaTokens.accentDeep;
    final points = [
      Offset(size.width * 0.18, size.height * 0.62),
      Offset(size.width * 0.42, size.height * 0.24),
      Offset(size.width * 0.72, size.height * 0.38),
      Offset(size.width * 0.82, size.height * 0.76),
      Offset(size.width * 0.46, size.height * 0.82),
    ];
    for (var index = 0; index < points.length - 1; index++) {
      canvas.drawLine(points[index], points[index + 1], line);
    }
    for (final offset in points) {
      canvas.drawCircle(offset, 1.55, point);
    }
  }

  @override
  bool shouldRepaint(covariant _ConstellationMarkPainter oldDelegate) => false;
}
