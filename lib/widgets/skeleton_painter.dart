import 'package:flutter/material.dart';
import '../models/pose_landmark.dart';

class SkeletonPainter extends CustomPainter {
  final List<PoseLandmark> landmarks;
  final Size imageSize;
  
  // Complete skeleton connections for all 33 points
  static const List<List<int>> connections = [
    // Face connections
    [0, 1], [1, 2], [2, 3], [3, 7],  // Left eye
    [0, 4], [4, 5], [5, 6], [6, 8],  // Right eye
    [9, 10],  // Mouth
    
    // Upper body
    [11, 12],  // Shoulders
    [11, 13], [13, 15],  // Left arm
    [12, 14], [14, 16],  // Right arm
    [15, 17], [15, 19], [15, 21],  // Left hand
    [16, 18], [16, 20], [16, 22],  // Right hand
    
    // Torso
    [11, 23], [12, 24],  // Shoulders to hips
    [23, 24],  // Hips
    
    // Lower body
    [23, 25], [25, 27],  // Left leg
    [24, 26], [26, 28],  // Right leg
    [27, 29], [29, 31],  // Left foot
    [28, 30], [30, 32],  // Right foot
    [27, 31], [28, 32],  // Ankle to toe
  ];

  SkeletonPainter({
    required this.landmarks,
    required this.imageSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.isEmpty) return;

    // Create landmark map for quick lookup
    final landmarkMap = <int, PoseLandmark>{};
    for (final landmark in landmarks) {
      if (landmark.confidence > 0.3) {  // Only draw confident landmarks
        landmarkMap[landmark.id] = landmark;
      }
    }

    // Draw connections first (so they appear behind points)
    final connectionPaint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    for (final connection in connections) {
      final from = landmarkMap[connection[0]];
      final to = landmarkMap[connection[1]];
      
      if (from != null && to != null) {
        final fromPoint = Offset(
          from.x * size.width,
          from.y * size.height,
        );
        final toPoint = Offset(
          to.x * size.width,
          to.y * size.height,
        );
        
        canvas.drawLine(fromPoint, toPoint, connectionPaint);
      }
    }

    // Draw landmarks on top
    for (final landmark in landmarkMap.values) {
      final point = Offset(
        landmark.x * size.width,
        landmark.y * size.height,
      );
      
      // Different colors for different body parts
      Color pointColor;
      if (landmark.id <= 10) {
        pointColor = Colors.orange;  // Face
      } else if (landmark.id <= 22) {
        pointColor = Colors.blue;  // Upper body
      } else if (landmark.id <= 24) {
        pointColor = Colors.red;  // Hips (important for jump detection)
      } else {
        pointColor = Colors.yellow;  // Lower body
      }
      
      final pointPaint = Paint()
        ..color = pointColor
        ..style = PaintingStyle.fill;
      
      // Draw point with white border for visibility
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(point, 8.0, borderPaint);
      canvas.drawCircle(point, 6.0, pointPaint);
      
      // Draw landmark ID for debugging (optional)
      if (landmark.id == 23 || landmark.id == 24) {  // Show hip IDs
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${landmark.id}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, point + const Offset(10, -10));
      }
    }
  }

  @override
  bool shouldRepaint(covariant SkeletonPainter oldDelegate) {
    return true;
  }
}
