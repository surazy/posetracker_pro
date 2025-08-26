import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PermissionIllustrationWidget extends StatelessWidget {
  const PermissionIllustrationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80.w,
      height: 30.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Phone outline
          Container(
            width: 40.w,
            height: 22.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Phone notch/camera area
                Container(
                  width: 15.w,
                  height: 1.h,
                  margin: EdgeInsets.only(top: 1.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                SizedBox(height: 2.h),
                // Camera preview area
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primaryContainer
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Human silhouette
                        CustomIconWidget(
                          iconName: 'person',
                          size: 12.w,
                          color: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.6),
                        ),
                        // Pose keypoints overlay
                        ...List.generate(8, (index) {
                          final positions = [
                            Offset(0.3, 0.2), // Head
                            Offset(0.2, 0.4), // Left shoulder
                            Offset(0.8, 0.4), // Right shoulder
                            Offset(0.3, 0.6), // Left elbow
                            Offset(0.7, 0.6), // Right elbow
                            Offset(0.4, 0.8), // Left hip
                            Offset(0.6, 0.8), // Right hip
                            Offset(0.5, 0.9), // Center
                          ];
                          return Positioned(
                            left: positions[index].dx * 30.w,
                            top: positions[index].dy * 15.h,
                            child: Container(
                              width: 1.5.w,
                              height: 1.5.w,
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.lightTheme.colorScheme.secondary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme
                                        .lightTheme.colorScheme.secondary
                                        .withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 1.h),
              ],
            ),
          ),
          // Camera icon with pulse animation
          Positioned(
            top: 2.h,
            right: 15.w,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.2),
              duration: const Duration(seconds: 2),
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: CustomIconWidget(
                      iconName: 'camera_alt',
                      size: 6.w,
                      color: AppTheme.lightTheme.colorScheme.onPrimary,
                    ),
                  ),
                );
              },
              onEnd: () {
                // Restart animation
              },
            ),
          ),
        ],
      ),
    );
  }
}
