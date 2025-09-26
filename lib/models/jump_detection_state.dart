enum JumpState {
  ground,
  potentialTakeoff,
  inAir,
  landed,
}

class JumpDetectionState {
  final JumpState state;
  final int frameIndex;
  final int jumpCount;
  final double baselineHip;
  final double baselineToe;
  final int inAirStartFrame;
  final int potentialStartFrame;

  JumpDetectionState({
    required this.state,
    required this.frameIndex,
    required this.jumpCount,
    required this.baselineHip,
    required this.baselineToe,
    required this.inAirStartFrame,
    required this.potentialStartFrame,
  });

  JumpDetectionState copyWith({
    JumpState? state,
    int? frameIndex,
    int? jumpCount,
    double? baselineHip,
    double? baselineToe,
    int? inAirStartFrame,
    int? potentialStartFrame,
  }) {
    return JumpDetectionState(
      state: state ?? this.state,
      frameIndex: frameIndex ?? this.frameIndex,
      jumpCount: jumpCount ?? this.jumpCount,
      baselineHip: baselineHip ?? this.baselineHip,
      baselineToe: baselineToe ?? this.baselineToe,
      inAirStartFrame: inAirStartFrame ?? this.inAirStartFrame,
      potentialStartFrame: potentialStartFrame ?? this.potentialStartFrame,
    );
  }

  static JumpDetectionState initial() {
    return JumpDetectionState(
      state: JumpState.ground,
      frameIndex: 0,
      jumpCount: 0,
      baselineHip: 0.5,
      baselineToe: 0.9,
      inAirStartFrame: 0,
      potentialStartFrame: 0,
    );
  }
}
