import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PermissionContentWidget extends StatelessWidget {
  const PermissionContentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Main headline
        Text(
          'Camera Access Required',
          style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 3.h),
        // Explanatory text
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Text(
            'We need camera access to track your exercise form and count repetitions automatically.',
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: 2.h),
        // Additional benefits
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            children: [
              _buildBenefitItem(
                context,
                'Real-time pose detection',
                'track_changes',
              ),
              SizedBox(height: 1.h),
              _buildBenefitItem(
                context,
                'Automatic rep counting',
                'fitness_center',
              ),
              SizedBox(height: 1.h),
              _buildBenefitItem(
                context,
                'Form correction feedback',
                'check_circle',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitItem(BuildContext context, String text, String iconName) {
    return Row(
      children: [
        CustomIconWidget(
          iconName: iconName,
          size: 5.w,
          color: AppTheme.lightTheme.colorScheme.secondary,
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Text(
            text,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
