import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PoseConfidenceIndicator extends StatelessWidget {
  final double overallConfidence;
  final bool isPoseDetected;
  final String? warningMessage;

  const PoseConfidenceIndicator({
    super.key,
    required this.overallConfidence,
    required this.isPoseDetected,
    this.warningMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 15.h,
      right: 4.w,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getConfidenceColor(),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.shadowLight,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Confidence indicator
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomIconWidget(
                  iconName: isPoseDetected ? 'visibility' : 'visibility_off',
                  color: _getConfidenceColor(),
                  size: 16,
                ),
                SizedBox(width: 1.w),
                Text(
                  '${(overallConfidence * 100).toInt()}%',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _getConfidenceColor(),
                  ),
                ),
              ],
            ),

            // Confidence bar
            SizedBox(height: 0.5.h),
            Container(
              width: 15.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.dividerLight,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: overallConfidence.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),

            // Warning message
            if (warningMessage != null) ...[
              SizedBox(height: 0.5.h),
              Container(
                constraints: BoxConstraints(maxWidth: 25.w),
                child: Text(
                  warningMessage!,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.errorLight,
                    fontSize: 10.sp,
                  ),
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getConfidenceColor() {
    if (!isPoseDetected) return AppTheme.errorLight;

    if (overallConfidence > 0.8) {
      return AppTheme.successLight;
    } else if (overallConfidence > 0.6) {
      return AppTheme.accentLight;
    } else {
      return AppTheme.errorLight;
    }
  }
}
