class SafetyTimerState {
  const SafetyTimerState({
    required this.isActive,
    required this.totalSeconds,
    required this.remainingSeconds,
  });

  final bool isActive;
  final int totalSeconds;
  final int remainingSeconds;

  SafetyTimerState copyWith({
    bool? isActive,
    int? totalSeconds,
    int? remainingSeconds,
  }) {
    return SafetyTimerState(
      isActive: isActive ?? this.isActive,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    );
  }

  factory SafetyTimerState.inactive() {
    return const SafetyTimerState(
      isActive: false,
      totalSeconds: 0,
      remainingSeconds: 0,
    );
  }
}
