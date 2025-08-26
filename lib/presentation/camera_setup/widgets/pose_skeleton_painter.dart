import 'package:flutter/material.dart';

class PoseSkeletonPainter extends CustomPainter {
  final List<Map<String, dynamic>> keypoints;
  final double confidenceThreshold;

  PoseSkeletonPainter({
    required this.keypoints,
    required this.confidenceThreshold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (keypoints.isEmpty) return;

    // Define skeleton connections (33 keypoints structure)
    final connections = [
      // Face
      [0, 1], [1, 2], [2, 3], [3, 7], [0, 4], [4, 5], [5, 6], [6, 8],
      // Torso
      [9, 10], [11, 12], [11, 13], [13, 15], [15, 17], [15, 19], [15, 21],
      [12, 14], [14, 16], [16, 18], [16, 20], [16, 22],
      // Arms
      [11, 23], [12, 24], [23, 25], [24, 26], [25, 27], [26, 28], [27, 29],
      [28, 30], [29, 31], [30, 32],
      // Legs
      [23, 24], [23, 25], [24, 26], [25, 27], [26, 28], [27, 29], [28, 30],
    ];

    for (final connection in connections) {
      if (connection[0] < keypoints.length &&
          connection[1] < keypoints.length) {
        final point1 = keypoints[connection[0]];
        final point2 = keypoints[connection[1]];

        final confidence1 = (point1['confidence'] as double? ?? 0.0);
        final confidence2 = (point2['confidence'] as double? ?? 0.0);

        if (confidence1 > 0.3 && confidence2 > 0.3) {
          final x1 = (point1['x'] as double? ?? 0.0) * size.width;
          final y1 = (point1['y'] as double? ?? 0.0) * size.height;
          final x2 = (point2['x'] as double? ?? 0.0) * size.width;
          final y2 = (point2['y'] as double? ?? 0.0) * size.height;

          Color lineColor = Colors.red;
          if (confidence1 > 0.7 && confidence2 > 0.7) {
            lineColor = Colors.green;
          } else if (confidence1 > 0.5 && confidence2 > 0.5) {
            lineColor = Colors.yellow;
          }

          final paint = Paint()
            ..color = lineColor
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round;

          canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
        }
      }
    }

    // Draw keypoints
    for (int i = 0; i < keypoints.length; i++) {
      final point = keypoints[i];
      final confidence = (point['confidence'] as double? ?? 0.0);

      if (confidence > 0.3) {
        final x = (point['x'] as double? ?? 0.0) * size.width;
        final y = (point['y'] as double? ?? 0.0) * size.height;

        Color pointColor = Colors.red;
        if (confidence > 0.7) {
          pointColor = Colors.green;
        } else if (confidence > 0.5) {
          pointColor = Colors.yellow;
        }

        final paint = Paint()
          ..color = pointColor
          ..style = PaintingStyle.fill;

        canvas.drawCircle(Offset(x, y), 4.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
