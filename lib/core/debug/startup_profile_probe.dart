class StartupProfileProbe {
  static const enabled = bool.fromEnvironment('HEUREKA_PROFILE_STARTUP');
  static final Stopwatch _clock = Stopwatch();
  static final Set<String> _marks = {};

  static void start() {
    if (!enabled) return;
    _marks.clear();
    _clock
      ..reset()
      ..start();
    mark('app_start');
  }

  static void mark(String phase) {
    if (!enabled || !_marks.add(phase)) return;
    // ignore: avoid_print
    print(
      'HEUREKA_STARTUP phase=$phase elapsed_ms=${_clock.elapsedMilliseconds}',
    );
  }
}
