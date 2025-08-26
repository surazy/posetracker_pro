import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RepCounterDisplay extends StatelessWidget {
  final int currentReps;
  final String exerciseType;
  final double? currentAngle;
  final String? angleLabel;

  const RepCounterDisplay({
    super.key,
    required this.currentReps,
    required this.exerciseType,
    this.currentAngle,
    this.angleLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.95),
            AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.85),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Exercise type
            Text(
              exerciseType.toUpperCase(),
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondaryLight,
                letterSpacing: 1.2,
              ),
            ),

            SizedBox(height: 1.h),

            // Rep counter
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  currentReps.toString(),
                  style: AppTheme.lightTheme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryLight,
                    fontSize: 48.sp,
                  ),
                ),
                SizedBox(width: 2.w),
                Text(
                  'REPS',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondaryLight,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),

            // Angle indicator (if available)
            if (currentAngle != null && angleLabel != null) ...[
              SizedBox(height: 1.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getAngleColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getAngleColor(),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: 'straighten',
                      color: _getAngleColor(),
                      size: 16,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      '$angleLabel: ${currentAngle!.toInt()}°',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _getAngleColor(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getAngleColor() {
    if (currentAngle == null) return AppTheme.textSecondaryLight;

    // Different angle ranges for different exercises
    switch (exerciseType.toLowerCase()) {
      case 'push-ups':
        return currentAngle! < 90
            ? AppTheme.successLight
            : AppTheme.accentLight;
      case 'squats':
        return currentAngle! < 100
            ? AppTheme.successLight
            : AppTheme.accentLight;
      case 'jumping jacks':
        return currentAngle! > 120
            ? AppTheme.successLight
            : AppTheme.accentLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }
}
