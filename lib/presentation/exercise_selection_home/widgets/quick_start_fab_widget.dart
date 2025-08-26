import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class QuickStartFabWidget extends StatelessWidget {
  final VoidCallback onPressed;
  final String lastUsedExercise;

  const QuickStartFabWidget({
    Key? key,
    required this.onPressed,
    required this.lastUsedExercise,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: FloatingActionButton.extended(
        onPressed: onPressed,
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        elevation: 4.0,
        icon: CustomIconWidget(
          iconName: 'play_arrow',
          size: 24,
          color: AppTheme.lightTheme.colorScheme.onPrimary,
        ),
        label: Text(
          lastUsedExercise.isNotEmpty
              ? 'Quick Start: $lastUsedExercise'
              : 'Quick Start Workout',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
