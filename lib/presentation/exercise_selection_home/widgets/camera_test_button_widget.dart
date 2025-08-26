import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CameraTestButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;

  const CameraTestButtonWidget({
    Key? key,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(right: 2.w),
      child: IconButton(
        onPressed: onPressed,
        icon: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color:
                AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: CustomIconWidget(
            iconName: 'camera_alt',
            size: 20,
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
        tooltip: 'Test Camera',
      ),
    );
  }
}
