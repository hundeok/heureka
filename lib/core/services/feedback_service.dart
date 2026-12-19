import 'dart:async';

import 'package:flutter/services.dart';

/// Unified, zero-dependency tactile + bespoke Sky acoustic feedback service
/// (Blueprint §24). Plays warm pentatonic chimes over the ambient audio channel
/// without interrupting background music, and falls back gracefully when no
/// native audio bridge is registered (e.g. unit/widget tests).
class FeedbackService {
  FeedbackService({
    this.hapticsEnabled = true,
    this.soundEnabled = true,
    MethodChannel? audioChannel,
  }) : _audioChannel = audioChannel ?? const MethodChannel('com.heureka/audio');

  static const String tapCloudAsset = 'assets/audio/tap_cloud.wav';
  static const String collisionSparkAsset = 'assets/audio/collision_spark.wav';
  static const String mutateChimeAsset = 'assets/audio/mutate_chime.wav';
  static const String keepOrbitAsset = 'assets/audio/keep_orbit.wav';
  static const String saveConstellationAsset =
      'assets/audio/save_constellation.wav';

  final MethodChannel _audioChannel;

  bool hapticsEnabled;
  bool soundEnabled;

  void configure({bool? hapticsEnabled, bool? soundEnabled}) {
    if (hapticsEnabled != null) this.hapticsEnabled = hapticsEnabled;
    if (soundEnabled != null) this.soundEnabled = soundEnabled;
  }

  void tapCloud() {
    if (hapticsEnabled) unawaited(HapticFeedback.lightImpact());
    if (soundEnabled) _playChime(tapCloudAsset, volume: 0.50);
  }

  void grabCloud() {
    if (hapticsEnabled) unawaited(HapticFeedback.selectionClick());
  }

  void collisionSpark() {
    if (hapticsEnabled) unawaited(HapticFeedback.mediumImpact());
    if (soundEnabled) _playChime(collisionSparkAsset, volume: 0.72);
  }

  void mutateIdea() {
    if (hapticsEnabled) unawaited(HapticFeedback.selectionClick());
    if (soundEnabled) _playChime(mutateChimeAsset, volume: 0.56);
  }

  void keepOrbit() {
    if (hapticsEnabled) unawaited(HapticFeedback.mediumImpact());
    if (soundEnabled) _playChime(keepOrbitAsset, volume: 0.58);
  }

  void saveDiscovery() {
    if (hapticsEnabled) unawaited(HapticFeedback.lightImpact());
    if (soundEnabled) _playChime(saveConstellationAsset, volume: 0.64);
  }

  void _playChime(String asset, {required double volume}) {
    unawaited(_invokePlay(asset, volume));
  }

  Future<void> _invokePlay(String asset, double volume) async {
    try {
      await _audioChannel.invokeMethod<bool>('play', <String, Object>{
        'asset': asset,
        'volume': volume,
      });
    } on MissingPluginException {
      // Widget tests or desktop without native bridge: fall back quietly.
      unawaited(SystemSound.play(SystemSoundType.click));
    } catch (_) {
      // Never block interaction on an audio failure.
    }
  }
}
