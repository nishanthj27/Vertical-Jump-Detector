import 'dart:math';
import '../models/pose_landmark.dart';
import '../models/jump_detection_state.dart';
import 'constants.dart';
import 'landmark_smoother.dart';

class JumpDetector {
  final LandmarkSmoother _smoother = LandmarkSmoother();
  final List<double> _baselineHipValues = [];
  final List<double> _previousHipY = [];
  List<String> _lastMissingKeypoints = [];
  
  JumpDetectionState _state = JumpDetectionState.initial();
  DateTime _lastJumpTime = DateTime.now();

  JumpDetectionState processFrame(List<PoseLandmark> landmarks) {
    // Increment frame index
    _state = _state.copyWith(frameIndex: _state.frameIndex + 1);

    // Check visibility
    final requiredLandmarks = _getRequiredLandmarks(landmarks);
    if (requiredLandmarks == null) {
      return _state; // Missing landmarks, don't process
    }

    // Apply smoothing
    for (final landmark in landmarks) {
      if (landmark.confidence >= JumpDetectionConstants.minLandmarkConfidence) {
        _smoother.updateLandmark(landmark.id, landmark.x, landmark.y);
      }
    }

    // Get smoothed values
    final hipY = _getHipY(requiredLandmarks);
    final leftToeY = _smoother.getSmoothedY(LandmarkType.leftFootIndex.id) ?? 0.9;
    final rightToeY = _smoother.getSmoothedY(LandmarkType.rightFootIndex.id) ?? 0.9;
    final minToeY = min(leftToeY, rightToeY);

    // Update baseline if stable
    _updateBaseline(hipY);

    // Calculate displacements (positive = upward movement)
    final hipDisplacement = _state.baselineHip - hipY;
    final toeDisplacement = _state.baselineToe - minToeY;

    // Calculate velocity
    final velocity = _calculateVelocity(hipY);

    // State machine logic
    switch (_state.state) {
      case JumpState.ground:
        if (hipDisplacement >= JumpDetectionConstants.upThreshold &&
            !_isJustToeLift(hipDisplacement, toeDisplacement)) {
          _state = _state.copyWith(
            state: JumpState.potentialTakeoff,
            potentialStartFrame: _state.frameIndex,
          );
        }
        break;

      case JumpState.potentialTakeoff:
        if (hipDisplacement >= JumpDetectionConstants.upThreshold &&
            velocity > JumpDetectionConstants.velocityThreshold) {
          _state = _state.copyWith(
            state: JumpState.inAir,
            inAirStartFrame: _state.frameIndex,
          );
        } else if (hipDisplacement < JumpDetectionConstants.upThreshold * 0.7) {
          _state = _state.copyWith(state: JumpState.ground);
        }
        break;

      case JumpState.inAir:
        if (hipDisplacement <= JumpDetectionConstants.downThreshold) {
          final airDuration = _state.frameIndex - _state.inAirStartFrame;
          if (airDuration >= JumpDetectionConstants.minAirFrames &&
              _debounceJump()) {
            _state = _state.copyWith(
              jumpCount: _state.jumpCount + 1,
              state: JumpState.ground,
            );
          } else {
            _state = _state.copyWith(state: JumpState.ground);
          }
        }
        break;

      case JumpState.landed:
        _state = _state.copyWith(state: JumpState.ground);
        break;
    }

    return _state;
  }

  Map<LandmarkType, PoseLandmark>? _getRequiredLandmarks(
      List<PoseLandmark> landmarks) {
    final Map<LandmarkType, PoseLandmark> required = {};
    
    // Check for essential landmarks
    final essentialTypes = [
      LandmarkType.leftHip,
      LandmarkType.rightHip,
      LandmarkType.leftAnkle,
      LandmarkType.rightAnkle,
      LandmarkType.leftFootIndex,
      LandmarkType.rightFootIndex,
    ];
    
    for (final landmark in landmarks) {
      for (final type in essentialTypes) {
        if (landmark.id == type.id &&
            landmark.confidence >= JumpDetectionConstants.minLandmarkConfidence) {
          required[type] = landmark;
        }
      }
    }

    // Check if all required landmarks are present
    if (required.length < 6) {
      // Update missing keypoints list
      final missing = <String>[];
      for (final type in essentialTypes) {
        if (!required.containsKey(type)) {
          missing.add(type.name);
        }
      }
      _lastMissingKeypoints = missing;
      return null;
    }

    _lastMissingKeypoints = [];
    return required;
  }

  double _getHipY(Map<LandmarkType, PoseLandmark> landmarks) {
    final leftHip = _smoother.getSmoothedY(LandmarkType.leftHip.id);
    final rightHip = _smoother.getSmoothedY(LandmarkType.rightHip.id);
    
    if (leftHip != null && rightHip != null) {
      return (leftHip + rightHip) / 2;
    }
    return leftHip ?? rightHip ?? 0.5;
  }

  void _updateBaseline(double hipY) {
    _baselineHipValues.add(hipY);
    if (_baselineHipValues.length > JumpDetectionConstants.baselineFrames) {
      _baselineHipValues.removeAt(0);
    }

    if (_baselineHipValues.length >= 10) {
      final mean = _baselineHipValues.reduce((a, b) => a + b) / 
                   _baselineHipValues.length;
      final variance = _baselineHipValues
          .map((v) => pow(v - mean, 2))
          .reduce((a, b) => a + b) / _baselineHipValues.length;

      if (variance < JumpDetectionConstants.maxBaselineVariation) {
        _state = _state.copyWith(baselineHip: mean);
      }
    }
  }

  double _calculateVelocity(double currentHipY) {
    _previousHipY.add(currentHipY);
    if (_previousHipY.length > 5) {
      _previousHipY.removeAt(0);
    }

    if (_previousHipY.length >= 2) {
      final deltaY = _previousHipY.last - _previousHipY.first;
      final deltaFrames = _previousHipY.length - 1;
      return -deltaY / deltaFrames; // Negative because Y increases downward
    }
    return 0;
  }

  bool _isJustToeLift(double hipDisplacement, double toeDisplacement) {
    return toeDisplacement > JumpDetectionConstants.toeLiftThreshold &&
           hipDisplacement < JumpDetectionConstants.upThreshold * 0.5;
  }

  bool _debounceJump() {
    final now = DateTime.now();
    if (now.difference(_lastJumpTime).inMilliseconds > 500) {
      _lastJumpTime = now;
      return true;
    }
    return false;
  }

  void reset() {
    _state = JumpDetectionState.initial();
    _smoother.reset();
    _baselineHipValues.clear();
    _previousHipY.clear();
    _lastMissingKeypoints.clear();
  }

  JumpDetectionState get state => _state;
  List<String> get missingKeypoints => _lastMissingKeypoints;
}
