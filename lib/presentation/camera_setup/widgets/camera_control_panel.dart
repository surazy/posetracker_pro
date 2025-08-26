import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CameraControlPanel extends StatelessWidget {
  final VoidCallback onFlipCamera;
  final VoidCallback onStartWorkout;
  final bool isReadyToStart;
  final bool isLoading;
  final String readyStateMessage;

  const CameraControlPanel({
    super.key,
    required this.onFlipCamera,
    required this.onStartWorkout,
    required this.isReadyToStart,
    required this.isLoading,
    required this.readyStateMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ready state indicator
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: isReadyToStart
                    ? AppTheme.successLight.withValues(alpha: 0.1)
                    : AppTheme.accentLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isReadyToStart
                      ? AppTheme.successLight.withValues(alpha: 0.3)
                      : AppTheme.accentLight.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  isLoading
                      ? SizedBox(
                          width: 5.w,
                          height: 5.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isReadyToStart
                                  ? AppTheme.successLight
                                  : AppTheme.accentLight,
                            ),
                          ),
                        )
                      : CustomIconWidget(
                          iconName: isReadyToStart ? 'check_circle' : 'warning',
                          color: isReadyToStart
                              ? AppTheme.successLight
                              : AppTheme.accentLight,
                          size: 5.w,
                        ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      readyStateMessage,
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: isReadyToStart
                            ? AppTheme.successLight
                            : AppTheme.accentLight,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            // Control buttons row
            Row(
              children: [
                // Camera flip button
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: IconButton(
                    onPressed: onFlipCamera,
                    icon: CustomIconWidget(
                      iconName: 'flip_camera_ios',
                      color: AppTheme.textPrimaryLight,
                      size: 6.w,
                    ),
                    tooltip: 'Flip Camera',
                  ),
                ),
                SizedBox(width: 4.w),
                // Start workout button
                Expanded(
                  child: ElevatedButton(
                    onPressed: isReadyToStart ? onStartWorkout : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isReadyToStart
                          ? AppTheme.primaryLight
                          : AppTheme.textDisabledLight,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: isReadyToStart ? 4 : 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'play_arrow',
                          color: Colors.white,
                          size: 6.w,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Start Workout',
                          style: AppTheme.lightTheme.textTheme.titleMedium
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
