enum PumpMode { automatic, manual, off }

class PumpState {
  const PumpState({
    required this.mode,
    required this.running,
    required this.current,
    required this.runtime,
    required this.lastReason,
  });

  final PumpMode mode;
  final bool running;
  final double current;
  final Duration runtime;
  final String lastReason;

  PumpState copyWith({
    PumpMode? mode,
    bool? running,
    double? current,
    Duration? runtime,
    String? lastReason,
  }) {
    return PumpState(
      mode: mode ?? this.mode,
      running: running ?? this.running,
      current: current ?? this.current,
      runtime: runtime ?? this.runtime,
      lastReason: lastReason ?? this.lastReason,
    );
  }
}
