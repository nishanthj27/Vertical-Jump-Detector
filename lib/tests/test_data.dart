import '../models/pose_landmark.dart';

class TestData {
  static List<List<PoseLandmark>> validJumpSequence() {
    final List<List<PoseLandmark>> sequence = [];
    
    // Standing baseline (30 frames)
    for (int i = 0; i < 30; i++) {
      sequence.add(_createStandingFrame(0.5, 0.9));
    }
    
    // Takeoff (10 frames)
    for (int i = 0; i < 10; i++) {
      final progress = i / 10.0;
      final hipY = 0.5 - (0.15 * progress);
      final toeY = 0.9 - (0.05 * progress);
      sequence.add(_createStandingFrame(hipY, toeY));
    }
    
    // In air (8 frames)
    for (int i = 0; i < 8; i++) {
      sequence.add(_createStandingFrame(0.35, 0.85));
    }
    
    // Landing (10 frames)
    for (int i = 0; i < 10; i++) {
      final progress = i / 10.0;
      final hipY = 0.35 + (0.15 * progress);
      final toeY = 0.85 + (0.05 * progress);
      sequence.add(_createStandingFrame(hipY, toeY));
    }
    
    return sequence;
  }
  
  static List<List<PoseLandmark>> toeLiftOnlySequence() {
    final List<List<PoseLandmark>> sequence = [];
    
    // Standing baseline
    for (int i = 0; i < 30; i++) {
      sequence.add(_createStandingFrame(0.5, 0.9));
    }
    
    // Toe lift only
    for (int i = 0; i < 20; i++) {
      final progress = i < 10 ? i / 10.0 : (20 - i) / 10.0;
      final toeY = 0.9 - (0.1 * progress);
      sequence.add(_createStandingFrame(0.5, toeY)); // Hip stays same
    }
    
    return sequence;
  }
  
  static List<List<PoseLandmark>> quickDoubleBounceSequence() {
    final List<List<PoseLandmark>> sequence = [];
    
    // Standing baseline
    for (int i = 0; i < 30; i++) {
      sequence.add(_createStandingFrame(0.5, 0.9));
    }
    
    // First quick bounce (only 4 frames in air - too short)
    for (int i = 0; i < 5; i++) {
      final hipY = i < 3 ? 0.5 - (0.08 * i / 3) : 0.42 + (0.08 * (i - 3) / 2);
      sequence.add(_createStandingFrame(hipY, 0.88));
    }
    
    // Brief ground contact
    for (int i = 0; i < 3; i++) {
      sequence.add(_createStandingFrame(0.5, 0.9));
    }
    
    // Second bounce (valid - 8 frames in air)
    for (int i = 0; i < 15; i++) {
      double hipY;
      if (i < 5) {
        hipY = 0.5 - (0.15 * i / 5);
      } else if (i < 13) {
        hipY = 0.35;
      } else {
        hipY = 0.35 + (0.15 * (i - 13) / 2);
      }
      sequence.add(_createStandingFrame(hipY, 0.87));
    }
    
    return sequence;
  }
  
  static List<List<PoseLandmark>> jumpWithMissingKeypoints() {
    final List<List<PoseLandmark>> sequence = [];
    
    // Standing baseline
    for (int i = 0; i < 30; i++) {
      sequence.add(_createStandingFrame(0.5, 0.9));
    }
    
    // Jump attempt with missing keypoints mid-jump
    for (int i = 0; i < 20; i++) {
      if (i >= 8 && i <= 12) {
        // Missing ankle keypoints during critical phase
        sequence.add(_createIncompleteFrame(0.4, 0.85));
      } else {
        final hipY = i < 10 ? 0.5 - (0.1 * i / 10) : 0.4 + (0.1 * (i - 10) / 10);
        sequence.add(_createStandingFrame(hipY, 0.88));
      }
    }
    
    return sequence;
  }
  
  static List<PoseLandmark> _createStandingFrame(double hipY, double toeY) {
    return [
      PoseLandmark(id: 23, x: 0.45, y: hipY, confidence: 0.9), // Left hip
      PoseLandmark(id: 24, x: 0.55, y: hipY, confidence: 0.9), // Right hip
      PoseLandmark(id: 27, x: 0.45, y: toeY - 0.05, confidence: 0.9), // Left ankle
      PoseLandmark(id: 28, x: 0.55, y: toeY - 0.05, confidence: 0.9), // Right ankle
      PoseLandmark(id: 31, x: 0.45, y: toeY, confidence: 0.9), // Left toe
      PoseLandmark(id: 32, x: 0.55, y: toeY, confidence: 0.9), // Right toe
    ];
  }
  
  static List<PoseLandmark> _createIncompleteFrame(double hipY, double toeY) {
    return [
      PoseLandmark(id: 23, x: 0.45, y: hipY, confidence: 0.9), // Left hip
      PoseLandmark(id: 24, x: 0.55, y: hipY, confidence: 0.9), // Right hip
      // Missing ankle keypoints
      PoseLandmark(id: 31, x: 0.45, y: toeY, confidence: 0.9), // Left toe
      PoseLandmark(id: 32, x: 0.55, y: toeY, confidence: 0.9), // Right toe
    ];
  }
}
