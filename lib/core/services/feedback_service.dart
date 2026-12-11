import 'dart:async';

import 'package:flutter/services.dart';

/// Unified, zero-dependency tactile + minimal acoustic feedback service (Blueprint §24).
/// Honors user preferences without blocking UI navigation or frames.
class FeedbackService {
  FeedbackService({this.hapticsEnabled = true, this.soundEnabled = true});

  bool hapticsEnabled;
  bool soundEnabled;

  void configure({bool? hapticsEnabled, bool? soundEnabled}) {
    if (hapticsEnabled != null) this.hapticsEnabled = hapticsEnabled;
    if (soundEnabled != null) this.soundEnabled = soundEnabled;
  }

  void tapCloud() {
    if (hapticsEnabled) unawaited(HapticFeedback.lightImpact());
    if (soundEnabled) unawaited(SystemSound.play(SystemSoundType.click));
  }

  void grabCloud() {
    if (hapticsEnabled) unawaited(HapticFeedback.selectionClick());
  }

  void collisionSpark() {
    if (hapticsEnabled) unawaited(HapticFeedback.mediumImpact());
    if (soundEnabled) unawaited(SystemSound.play(SystemSoundType.click));
  }

  void mutateIdea() {
    if (hapticsEnabled) unawaited(HapticFeedback.selectionClick());
    if (soundEnabled) unawaited(SystemSound.play(SystemSoundType.click));
  }

  void keepOrbit() {
    if (hapticsEnabled) unawaited(HapticFeedback.mediumImpact());
    if (soundEnabled) unawaited(SystemSound.play(SystemSoundType.click));
  }

  void saveDiscovery() {
    if (hapticsEnabled) unawaited(HapticFeedback.lightImpact());
    if (soundEnabled) unawaited(SystemSound.play(SystemSoundType.click));
  }
}
