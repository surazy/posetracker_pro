import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class PoseSkeletonPainter extends CustomPainter {
  final List<Map<String, dynamic>> keypoints;
  final double confidenceThreshold;

  PoseSkeletonPainter({
    required this.keypoints,
    this.confidenceThreshold = 0.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (keypoints.isEmpty) return;

    final paint = Paint()
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // Draw skeleton connections
    _drawSkeletonConnections(canvas, size, paint);

    // Draw keypoints
    _drawKeypoints(canvas, size);
  }

  void _drawSkeletonConnections(Canvas canvas, Size size, Paint paint) {
    final connections = [
      // Face
      [0, 1], [1, 2], [2, 3], [3, 7],
      [0, 4], [4, 5], [5, 6], [6, 8],
      // Torso
      [9, 10], [11, 12], [11, 13], [13, 15],
      [12, 14], [14, 16], [11, 23], [12, 24],
      [23, 24],
      // Left arm
      [11, 13], [13, 15], [15, 17], [15, 19], [15, 21], [17, 19],
      // Right arm
      [12, 14], [14, 16], [16, 18], [16, 20], [16, 22], [18, 20],
      // Left leg
      [23, 25], [25, 27], [27, 29], [29, 31], [27, 31],
      // Right leg
      [24, 26], [26, 28], [28, 30], [30, 32], [28, 32],
    ];

    for (final connection in connections) {
      if (connection[0] < keypoints.length &&
          connection[1] < keypoints.length) {
        final point1 = keypoints[connection[0]];
        final point2 = keypoints[connection[1]];

        final confidence1 = (point1['confidence'] as double?) ?? 0.0;
        final confidence2 = (point2['confidence'] as double?) ?? 0.0;

        if (confidence1 > confidenceThreshold &&
            confidence2 > confidenceThreshold) {
          final x1 = (point1['x'] as double) * size.width;
          final y1 = (1 - (point1['y'] as double)) * size.height; // flip Y
          final x2 = (point2['x'] as double) * size.width;
          final y2 = (1 - (point2['y'] as double)) * size.height; // flip Y

          paint.color = _getConfidenceColor(confidence1, confidence2);

          canvas.drawLine(
            Offset(x1, y1),
            Offset(x2, y2),
            paint,
          );
        }
      }
    }
  }

  void _drawKeypoints(Canvas canvas, Size size) {
    final pointPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < keypoints.length; i++) {
      final point = keypoints[i];
      final confidence = (point['confidence'] as double?) ?? 0.0;

      if (confidence > confidenceThreshold) {
        final x = (point['x'] as double) * size.width;
        final y = (1 - (point['y'] as double)) * size.height; // flip Y

        pointPaint.color = _getConfidenceColor(confidence, confidence);

        canvas.drawCircle(
          Offset(x, y),
          confidence > 0.8 ? 6.0 : 4.0,
          pointPaint,
        );
      }
    }
  }

  Color _getConfidenceColor(double conf1, double conf2) {
    final avgConfidence = (conf1 + conf2) / 2;

    if (avgConfidence > 0.8) {
      return AppTheme.successLight;
    } else if (avgConfidence > 0.6) {
      return AppTheme.accentLight;
    } else {
      return AppTheme.errorLight;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
