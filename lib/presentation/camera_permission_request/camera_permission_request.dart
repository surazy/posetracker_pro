import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/permission_buttons_widget.dart';
import './widgets/permission_content_widget.dart';
import './widgets/permission_denied_widget.dart';
import './widgets/permission_illustration_widget.dart';
import './widgets/privacy_bottom_sheet_widget.dart';

enum PermissionState {
  initial,
  loading,
  granted,
  denied,
  permanentlyDenied,
}

class CameraPermissionRequest extends StatefulWidget {
  const CameraPermissionRequest({super.key});

  @override
  State<CameraPermissionRequest> createState() =>
      _CameraPermissionRequestState();
}

class _CameraPermissionRequestState extends State<CameraPermissionRequest>
    with TickerProviderStateMixin {
  PermissionState _permissionState = PermissionState.initial;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkInitialPermissionStatus();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _checkInitialPermissionStatus() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      setState(() => _permissionState = PermissionState.granted);
      _navigateToHome();
    } else if (status.isPermanentlyDenied) {
      setState(() => _permissionState = PermissionState.permanentlyDenied);
    }
  }

  Future<void> _requestCameraPermission() async {
    setState(() => _permissionState = PermissionState.loading);

    try {
      final status = await Permission.camera.request();

      // Add haptic feedback
      HapticFeedback.lightImpact();

      if (status.isGranted) {
        setState(() => _permissionState = PermissionState.granted);
        await Future.delayed(const Duration(milliseconds: 500));
        _navigateToHome();
      } else if (status.isPermanentlyDenied) {
        setState(() => _permissionState = PermissionState.permanentlyDenied);
      } else {
        setState(() => _permissionState = PermissionState.denied);
      }
    } catch (e) {
      setState(() => _permissionState = PermissionState.denied);
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacementNamed(context, '/exercise-selection-home');
  }

  void _showPrivacyBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PrivacyBottomSheetWidget(),
    );
  }

  Future<void> _openAppSettings() async {
    await openAppSettings();
  }

  void _navigateBack() {
    Navigator.pushReplacementNamed(context, '/splash-screen');
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: _navigateBack,
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            size: 6.w,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Column(
                children: [
                  SizedBox(height: 2.h),
                  // Illustration
                  const PermissionIllustrationWidget(),
                  SizedBox(height: 4.h),
                  // Content based on permission state
                  _buildContent(),
                  SizedBox(height: 4.h),
                  // Buttons based on permission state
                  _buildButtons(),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_permissionState) {
      case PermissionState.denied:
      case PermissionState.permanentlyDenied:
        return PermissionDeniedWidget(
          onOpenSettings: _openAppSettings,
          isPermanentlyDenied:
              _permissionState == PermissionState.permanentlyDenied,
        );
      case PermissionState.granted:
        return Column(
          children: [
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.secondary
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'check_circle',
                size: 12.w,
                color: AppTheme.lightTheme.colorScheme.secondary,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Camera Access Granted!',
              style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              'Great! You\'re all set to start tracking your workouts.',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      default:
        return const PermissionContentWidget();
    }
  }

  Widget _buildButtons() {
    switch (_permissionState) {
      case PermissionState.denied:
      case PermissionState.permanentlyDenied:
        return const SizedBox
            .shrink(); // Buttons are handled in PermissionDeniedWidget
      case PermissionState.granted:
        return SizedBox(
          width: double.infinity,
          height: 6.h,
          child: ElevatedButton(
            onPressed: _navigateToHome,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
              foregroundColor: AppTheme.lightTheme.colorScheme.onSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'arrow_forward',
                  size: 5.w,
                  color: AppTheme.lightTheme.colorScheme.onSecondary,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Continue to Home',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      default:
        return PermissionButtonsWidget(
          onAllowCamera: _requestCameraPermission,
          onLearnMore: _showPrivacyBottomSheet,
          isLoading: _permissionState == PermissionState.loading,
        );
    }
  }
}
