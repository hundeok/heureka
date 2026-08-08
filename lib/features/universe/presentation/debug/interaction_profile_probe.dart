import 'dart:math';

import 'package:flutter/scheduler.dart';

import '../simulation/spatial_metrics.dart';

class InteractionProfileProbe {
  InteractionProfileProbe({
    required this.bodyCount,
    required this.spatialMetrics,
  });

  static const enabled = bool.fromEnvironment('HEUREKA_PROFILE_INTERACTION');

  final int Function() bodyCount;
  final SpatialMetrics Function() spatialMetrics;
  final List<double> _buildMillis = [];
  final List<double> _rasterMillis = [];
  final List<double> _simulationMicros = [];

  void attach() {
    if (enabled) SchedulerBinding.instance.addTimingsCallback(_recordFrames);
  }

  void detach() {
    if (enabled) SchedulerBinding.instance.removeTimingsCallback(_recordFrames);
  }

  void recordSimulation(Duration elapsed) {
    if (!enabled) return;
    _simulationMicros.add(elapsed.inMicroseconds.toDouble());
  }

  void _recordFrames(List<FrameTiming> timings) {
    for (final timing in timings) {
      _buildMillis.add(timing.buildDuration.inMicroseconds / 1000);
      _rasterMillis.add(timing.rasterDuration.inMicroseconds / 1000);
    }
    if (_buildMillis.length < 120) return;

    final buildAverage = _average(_buildMillis);
    final rasterAverage = _average(_rasterMillis);
    final simulationAverage = _average(_simulationMicros);
    final buildMax = _buildMillis.reduce(max);
    final rasterMax = _rasterMillis.reduce(max);
    final spatial = spatialMetrics();
    // ignore: avoid_print
    print(
      'HEUREKA_PROFILE bodies=${bodyCount()} frames=${_buildMillis.length} '
      'build_avg_ms=${buildAverage.toStringAsFixed(2)} '
      'build_max_ms=${buildMax.toStringAsFixed(2)} '
      'raster_avg_ms=${rasterAverage.toStringAsFixed(2)} '
      'raster_max_ms=${rasterMax.toStringAsFixed(2)} '
      'simulation_avg_us=${simulationAverage.toStringAsFixed(1)}'
      ' nearest=${spatial.averageNearestNeighborDistance.toStringAsFixed(1)}'
      ' occupancy=${spatial.occupancyRatio.toStringAsFixed(3)}'
      ' center=${spatial.centerConcentration.toStringAsFixed(3)}'
      ' overlaps=${spatial.overlapCount}'
      ' sleeping=${spatial.sleepingRatio.toStringAsFixed(2)}',
    );
    _buildMillis.clear();
    _rasterMillis.clear();
    _simulationMicros.clear();
  }

  double _average(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((first, second) => first + second) / values.length;
  }
}
