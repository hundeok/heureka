import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/providers/preferences_provider.dart';
import '../providers/universe_provider.dart';

/// Non-blocking, two-beat whisper guide shown on a player's very first visit to
/// the Sky (Blueprint §22 — "Play First": zero modal walls, zero tutorial popups).
///
/// Beat 1: Tap any cloud to blossom related thoughts.
/// Beat 2: Drag one cloud into another to spark a discovery.
class SkyOnboardingOverlay extends ConsumerWidget {
  const SkyOnboardingOverlay({super.key});

  void _dismiss(WidgetRef ref) {
    ref.read(feedbackServiceProvider).grabCloud();
    ref.read(skyOnboardingProvider.notifier).complete();
    unawaited(
      ref
          .read(appPreferencesRepositoryProvider)
          .setOnboardingCompleted(true)
          .catchError((_) {}),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(skyOnboardingProvider);
    final visible =
        stage == SkyOnboardingStage.tapCloud ||
        stage == SkyOnboardingStage.dragToCollide;
    if (!visible) return const SizedBox.shrink();

    final strings = ref.watch(skyStringsProvider);
    final isStepOne = stage == SkyOnboardingStage.tapCloud;
    final headline = isStepOne
        ? strings.onboardingBeat1
        : strings.onboardingBeat2;

    return Positioned(
      left: 18,
      right: 18,
      bottom: 78,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: Material(
                key: ValueKey<SkyOnboardingStage>(stage),
                color: HeurekaTokens.paper.withValues(alpha: 0.90),
                shape: StadiumBorder(
                  side: BorderSide(
                    color:
                        (isStepOne ? HeurekaTokens.accent : HeurekaTokens.warm)
                            .withValues(alpha: 0.42),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StageGlyph(isStepOne: isStepOne),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          headline,
                          key: const Key('onboarding-prompt-text'),
                          style: const TextStyle(
                            color: HeurekaTokens.ink,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _ProgressDots(stepIndex: isStepOne ? 0 : 1),
                      const SizedBox(width: 4),
                      Semantics(
                        label: strings.dismissSkyGuide,
                        button: true,
                        child: InkWell(
                          key: const Key('onboarding-skip'),
                          customBorder: const CircleBorder(),
                          onTap: () => _dismiss(ref),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              size: 15,
                              color: HeurekaTokens.inkFaint,
                            ),
                          ),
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
    );
  }
}

class _StageGlyph extends StatelessWidget {
  const _StageGlyph({required this.isStepOne});

  final bool isStepOne;

  @override
  Widget build(BuildContext context) {
    final tint = isStepOne ? HeurekaTokens.accent : HeurekaTokens.warm;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: Icon(
        isStepOne ? Icons.touch_app_rounded : Icons.flare_rounded,
        size: 15,
        color: isStepOne ? HeurekaTokens.accentDeep : HeurekaTokens.warm,
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.stepIndex});

  final int stepIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(active: stepIndex == 0, completed: stepIndex > 0),
        const SizedBox(width: 4),
        _dot(active: stepIndex == 1, completed: false),
      ],
    );
  }

  Widget _dot({required bool active, required bool completed}) {
    final color = active
        ? HeurekaTokens.ink
        : completed
        ? HeurekaTokens.accent
        : HeurekaTokens.line;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: active ? 12 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
