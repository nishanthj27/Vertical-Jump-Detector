class JumpDetectionConstants {
  // Reduced thresholds for easier jump detection
  static const double upThreshold = 0.08;  // Reduced from 0.12
  static const double downThreshold = 0.04;  // Reduced from 0.06
  static const int minAirFrames = 4;  // Reduced from 6
  static const double maxBaselineVariation = 0.01;
  static const double toeLiftThreshold = 0.03;  // Reduced from 0.04
  static const double velocityThreshold = 0.003;  // Reduced from 0.005
  
  // Smoothing parameters
  static const double smoothingAlpha = 0.4;
  static const int baselineFrames = 30;
  
  // Confidence thresholds
  static const double minLandmarkConfidence = 0.5;
  
  // UI Constants
  static const double skeletonStrokeWidth = 3.0;
  static const double landmarkRadius = 6.0;
}
