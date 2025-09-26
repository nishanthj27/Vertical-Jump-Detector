import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../models/pose_landmark.dart' as app_models;
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PoseDetectorService {
  PoseDetector? _poseDetector;
  bool _isDetecting = false;
  bool _isInitialized = false;
  
  Future<void> initialize() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final options = PoseDetectorOptions(
        mode: PoseDetectionMode.stream,
        model: PoseDetectionModel.base,
      );
      
      _poseDetector = PoseDetector(options: options);
      _isInitialized = true;
      print('✓ PoseDetector initialized successfully');
    } catch (e) {
      print('✗ Error initializing PoseDetector: $e');
      _isInitialized = false;
      
      if (e is MissingPluginException) {
        print('Plugin not ready, retrying in 2 seconds...');
        await Future.delayed(const Duration(seconds: 2));
        await initialize();
      }
    }
  }
  
  Future<List<app_models.PoseLandmark>?> detectPose(CameraImage image) async {
    if (!_isInitialized) {
      print('PoseDetector not initialized, skipping frame');
      return null;
    }
    
    if (_isDetecting || _poseDetector == null) {
      return null;
    }
    
    _isDetecting = true;
    
    try {
      final bytes = Uint8List(image.planes.fold<int>(
        0, (prev, plane) => prev + plane.bytes.length));
      
      int offset = 0;
      for (final plane in image.planes) {
        bytes.setRange(offset, offset + plane.bytes.length, plane.bytes);
        offset += plane.bytes.length;
      }
      
      // For front camera in portrait mode, we need rotation270deg
      final metadata = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.rotation270deg,
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: metadata,
      );
      
      final poses = await _poseDetector!.processImage(inputImage);
      
      if (poses.isEmpty) return [];
      
      final pose = poses.first;
      final landmarks = <app_models.PoseLandmark>[];
      
      // All 33 pose landmarks mapping
      final allLandmarks = {
        PoseLandmarkType.nose: 0,
        PoseLandmarkType.leftEyeInner: 1,
        PoseLandmarkType.leftEye: 2,
        PoseLandmarkType.leftEyeOuter: 3,
        PoseLandmarkType.rightEyeInner: 4,
        PoseLandmarkType.rightEye: 5,
        PoseLandmarkType.rightEyeOuter: 6,
        PoseLandmarkType.leftEar: 7,
        PoseLandmarkType.rightEar: 8,
        PoseLandmarkType.leftMouth: 9,
        PoseLandmarkType.rightMouth: 10,
        PoseLandmarkType.leftShoulder: 11,
        PoseLandmarkType.rightShoulder: 12,
        PoseLandmarkType.leftElbow: 13,
        PoseLandmarkType.rightElbow: 14,
        PoseLandmarkType.leftWrist: 15,
        PoseLandmarkType.rightWrist: 16,
        PoseLandmarkType.leftPinky: 17,
        PoseLandmarkType.rightPinky: 18,
        PoseLandmarkType.leftIndex: 19,
        PoseLandmarkType.rightIndex: 20,
        PoseLandmarkType.leftThumb: 21,
        PoseLandmarkType.rightThumb: 22,
        PoseLandmarkType.leftHip: 23,
        PoseLandmarkType.rightHip: 24,
        PoseLandmarkType.leftKnee: 25,
        PoseLandmarkType.rightKnee: 26,
        PoseLandmarkType.leftAnkle: 27,
        PoseLandmarkType.rightAnkle: 28,
        PoseLandmarkType.leftHeel: 29,
        PoseLandmarkType.rightHeel: 30,
        PoseLandmarkType.leftFootIndex: 31,
        PoseLandmarkType.rightFootIndex: 32,
      };
      
      allLandmarks.forEach((type, id) {
        final landmark = pose.landmarks[type];
        if (landmark != null) {
          // For front camera, just mirror the X coordinate
          landmarks.add(app_models.PoseLandmark(
            id: id,
            x: 1.0 - (landmark.x / image.width),  // Mirror X for front camera
            y: landmark.y / image.height,  // Keep Y as is
            confidence: landmark.likelihood,
          ));
        }
      });
      
      return landmarks;
    } catch (e) {
      if (e is! MissingPluginException) {
        print('Error in pose detection: $e');
      }
      return null;
    } finally {
      _isDetecting = false;
    }
  }
  
  void dispose() {
    _poseDetector?.close();
    _poseDetector = null;
    _isInitialized = false;
  }
}
