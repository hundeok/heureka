import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_content_l10n.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/providers/preferences_provider.dart';
import '../../domain/entities/world_event.dart';
import '../providers/universe_provider.dart';
import '../widgets/sky_onboarding_overlay.dart';
import '../widgets/universe_canvas.dart';

class UniversePage extends ConsumerWidget {
  const UniversePage({super.key});

  Future<void> _toggleSkyEvent(WidgetRef ref, WorldEvent event) async {
    final activeNotifier = ref.read(activeEventIdsProvider.notifier);
    final dismissedNotifier = ref.read(dismissedEventIdsProvider.notifier);
    final wasActive = ref.read(activeEventIdsProvider).contains(event.id);
    activeNotifier.toggleEvent(event.id);
    if (wasActive) {
      dismissedNotifier.markDismissed(event.id);
    } else {
      dismissedNotifier.clearDismissed(event.id);
    }
    final nextActive = ref.read(activeEventIdsProvider);
    final nextDismissed = ref.read(dismissedEventIdsProvider);
    final prefs = ref.read(appPreferencesRepositoryProvider);
    unawaited(prefs.setActiveEventIds(nextActive).catchError((_) {}));
    unawaited(prefs.setDismissedEventIds(nextDismissed).catchError((_) {}));
    ref.read(universeSessionProvider.notifier).resetSession();
    ref.read(feedbackServiceProvider).keepOrbit();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(skyStringsProvider);
    final lang = ref.watch(skyLanguageProvider);
    final contentL10n =
        ref.watch(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final activeEventIds = ref.watch(activeEventIdsProvider);
    final manifest = ref.watch(packManifestProvider).asData?.value;

    WorldEvent? activeEvent;
    if (manifest != null && activeEventIds.isNotEmpty) {
      for (final candidate in manifest.sortedEvents) {
        if (activeEventIds.contains(candidate.id)) {
          activeEvent = candidate;
          break;
        }
      }
      activeEvent ??= manifest.eventById(activeEventIds.first);
    }
    final latestDaily = manifest?.latestDailyEvent;
    final pillEvent = activeEvent ?? latestDaily;
    final pillIsActive = activeEvent != null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const UniverseCanvas(),
          const SkyOnboardingOverlay(),
          Positioned(
            top: 0,
            left: 0,
            right: 72,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 0, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IgnorePointer(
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
                          Text(
                            strings.skyTagline,
                            style: const TextStyle(
                              color: HeurekaTokens.inkSoft,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (pillEvent != null) ...[
                      const SizedBox(height: 8),
                      Material(
                        key: pillIsActive
                            ? const Key('world-event-indicator')
                            : const Key('daily-signal-pill'),
                        color: pillIsActive
                            ? HeurekaTokens.warm.withValues(alpha: 0.16)
                            : HeurekaTokens.paper.withValues(alpha: 0.72),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: pillIsActive
                                ? HeurekaTokens.warm.withValues(alpha: 0.45)
                                : Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: () =>
                              unawaited(_toggleSkyEvent(ref, pillEvent)),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: pillIsActive
                                        ? HeurekaTokens.warm
                                        : HeurekaTokens.inkFaint.withValues(
                                            alpha: 0.45,
                                          ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  '✦ ${contentL10n.eventTitle(pillEvent, lang)}',
                                  style: TextStyle(
                                    color: pillIsActive
                                        ? HeurekaTokens.ink
                                        : HeurekaTokens.inkSoft,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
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
                label: strings.openSettingsTooltip,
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
                label: strings.openConstellationTooltip,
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
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _ConstellationMark(),
                          const SizedBox(width: 9),
                          Text(
                            strings.constellationPill,
                            style: const TextStyle(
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
