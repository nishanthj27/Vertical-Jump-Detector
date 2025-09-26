class PoseLandmark {
  final int id;
  final double x;
  final double y;
  final double confidence;

  PoseLandmark({
    required this.id,
    required this.x,
    required this.y,
    required this.confidence,
  });

  factory PoseLandmark.fromMap(Map<String, dynamic> map) {
    return PoseLandmark(
      id: map['id'] as int,
      x: map['x'] as double,
      y: map['y'] as double,
      confidence: map['confidence'] as double,
    );
  }
}

enum LandmarkType {
  leftHip(23),
  rightHip(24),
  leftAnkle(27),
  rightAnkle(28),
  leftHeel(29),
  rightHeel(30),
  leftFootIndex(31),
  rightFootIndex(32);

  final int id;
  const LandmarkType(this.id);
}
