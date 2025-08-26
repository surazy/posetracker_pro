import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import './pose_skeleton_painter.dart';

class CameraPreviewOverlay extends StatelessWidget {
  final CameraController? cameraController;
  final List<Map<String, dynamic>> poseKeypoints;
  final double confidenceThreshold;

  const CameraPreviewOverlay({
    super.key,
    required this.cameraController,
    required this.poseKeypoints,
    this.confidenceThreshold = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.primaryLight,
                strokeWidth: 3,
              ),
              SizedBox(height: 2.h),
              Text(
                'Initializing Real-Time Pose Detection...',
                style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 1.h),
              Text(
                'Please ensure good lighting and show full body',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        // Camera preview with proper aspect ratio handling
        Positioned.fill(
          child: AspectRatio(
            aspectRatio: cameraController!.value.aspectRatio,
            child: CameraPreview(cameraController!),
          ),
        ),

        // Real-time pose skeleton overlay
        if (poseKeypoints.isNotEmpty)
          Positioned.fill(
            child: CustomPaint(
              painter: PoseSkeletonPainter(
                keypoints: poseKeypoints,
                confidenceThreshold: confidenceThreshold,
              ),
            ),
          ),

        // Enhanced camera frame with stability indicators
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: poseKeypoints.isNotEmpty
                    ? AppTheme.successLight.withValues(alpha: 0.6)
                    : AppTheme.primaryLight.withValues(alpha: 0.3),
                width: poseKeypoints.isNotEmpty ? 3 : 2,
              ),
            ),
          ),
        ),

        // Corner guides with pose detection status
        _buildCornerGuides(),

        // Real-time feedback overlay
        if (poseKeypoints.isNotEmpty)
          Positioned(
            top: 4.h,
            right: 4.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: AppTheme.successLight.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'LIVE TRACKING',
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCornerGuides() {
    return Stack(
      children: [
        // Top-left corner
        Positioned(
          top: 2.h,
          left: 4.w,
          child: _buildCornerGuide(),
        ),
        // Top-right corner
        Positioned(
          top: 2.h,
          right: 4.w,
          child: Transform.rotate(
            angle: 1.5708, // 90 degrees
            child: _buildCornerGuide(),
          ),
        ),
        // Bottom-left corner
        Positioned(
          bottom: 2.h,
          left: 4.w,
          child: Transform.rotate(
            angle: -1.5708, // -90 degrees
            child: _buildCornerGuide(),
          ),
        ),
        // Bottom-right corner
        Positioned(
          bottom: 2.h,
          right: 4.w,
          child: Transform.rotate(
            angle: 3.14159, // 180 degrees
            child: _buildCornerGuide(),
          ),
        ),
      ],
    );
  }

  Widget _buildCornerGuide() {
    return Container(
      width: 6.w,
      height: 6.w,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppTheme.primaryLight.withValues(alpha: 0.6),
            width: 3,
          ),
          left: BorderSide(
            color: AppTheme.primaryLight.withValues(alpha: 0.6),
            width: 3,
          ),
        ),
      ),
    );
  }
}
