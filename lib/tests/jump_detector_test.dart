import 'package:flutter_test/flutter_test.dart';
import '../utils/jump_detector.dart';
import '../models/pose_landmark.dart';
import 'test_data.dart';

void main() {
  group('JumpDetector Tests', () {
    late JumpDetector detector;

    setUp(() {
      detector = JumpDetector();
    });

    test('Valid jump sequence should increment count', () {
      final sequence = TestData.validJumpSequence();
      
      for (final frame in sequence) {
        detector.processFrame(frame);
      }
      
      expect(detector.state.jumpCount, equals(1));
    });

    test('Toe lift only should not count as jump', () {
      final sequence = TestData.toeLiftOnlySequence();
      
      for (final frame in sequence) {
        detector.processFrame(frame);
      }
      
      expect(detector.state.jumpCount, equals(0));
    });

    test('Quick double bounce should count based on min air frames', () {
      final sequence = TestData.quickDoubleBounceSequence();
      
      for (final frame in sequence) {
        detector.processFrame(frame);
      }
      
      // Should only count valid jumps with sufficient air time
      expect(detector.state.jumpCount, lessThanOrEqualTo(1));
    });

    test('Missing keypoints should pause detection', () {
      final sequence = TestData.jumpWithMissingKeypoints();
      
      for (final frame in sequence) {
        detector.processFrame(frame);
      }
      
      expect(detector.state.jumpCount, equals(0));
    });

    test('Reset should clear all state', () {
      // Process some frames
      final sequence = TestData.validJumpSequence();
      for (final frame in sequence) {
        detector.processFrame(frame);
      }
      
      // Reset
      detector.reset();
      
      expect(detector.state.jumpCount, equals(0));
      expect(detector.state.frameIndex, equals(0));
    });
  });
}
