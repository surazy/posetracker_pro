import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ConfidenceScoreDisplay extends StatelessWidget {
  final double confidence;
  final bool isStable;
  final int stableSeconds;

  const ConfidenceScoreDisplay({
    super.key,
    required this.confidence,
    required this.isStable,
    required this.stableSeconds,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20.h,
      right: 4.w,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: _getConfidenceColor().withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Confidence percentage
            Text(
              '${(confidence * 100).toInt()}%',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
            SizedBox(height: 0.5.h),
            // Confidence label
            Text(
              _getConfidenceLabel(),
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w500,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
            if (isStable && stableSeconds > 0) ...[
              SizedBox(height: 0.5.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: AppTheme.successLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: 'timer',
                      color: Colors.white,
                      size: 3.w,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      '${stableSeconds}s',
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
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

  Color _getConfidenceColor() {
    if (confidence >= 0.7) {
      return AppTheme.successLight;
    } else if (confidence >= 0.5) {
      return AppTheme.accentLight;
    } else {
      return AppTheme.errorLight;
    }
  }

  String _getConfidenceLabel() {
    if (confidence >= 0.7) {
      return 'EXCELLENT';
    } else if (confidence >= 0.5) {
      return 'GOOD';
    } else {
      return 'POOR';
    }
  }
}
