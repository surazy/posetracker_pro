import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  double _loadingProgress = 0.0;
  String _loadingText = "Initializing...";
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startInitialization();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));

    _pulseController.repeat(reverse: true);
    _fadeController.forward();
  }

  Future<void> _startInitialization() async {
    try {
      // Hide system UI for full-screen experience
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

      // Step 1: Initialize pose detection models
      await _initializePoseDetection();

      // Step 2: Check camera permissions
      await _checkCameraPermissions();

      // Step 3: Initialize ML Kit services
      await _initializeMLKit();

      // Step 4: Prepare exercise configurations
      await _prepareExerciseConfigurations();

      // Step 5: Complete initialization
      await _completeInitialization();
    } catch (e) {
      setState(() {
        _hasError = true;
        _loadingText = "Initialization failed";
      });
    }
  }

  Future<void> _initializePoseDetection() async {
    setState(() {
      _loadingProgress = 0.2;
      _loadingText = "Loading pose detection models...";
    });

    // Simulate model loading time
    await Future.delayed(const Duration(milliseconds: 800));
  }

  Future<void> _checkCameraPermissions() async {
    setState(() {
      _loadingProgress = 0.4;
      _loadingText = "Checking camera permissions...";
    });

    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _initializeMLKit() async {
    setState(() {
      _loadingProgress = 0.6;
      _loadingText = "Initializing ML Kit services...";
    });

    await Future.delayed(const Duration(milliseconds: 700));
  }

  Future<void> _prepareExerciseConfigurations() async {
    setState(() {
      _loadingProgress = 0.8;
      _loadingText = "Preparing exercise configurations...";
    });

    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _completeInitialization() async {
    setState(() {
      _loadingProgress = 1.0;
      _loadingText = "Ready to track your poses!";
    });

    await Future.delayed(const Duration(milliseconds: 800));

    // Restore system UI before navigation
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    // Navigate to exercise selection home
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/exercise-selection-home');
    }
  }

  void _retryInitialization() {
    setState(() {
      _hasError = false;
      _loadingProgress = 0.0;
      _loadingText = "Initializing...";
    });
    _startInitialization();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.lightTheme.primaryColor,
              AppTheme.lightTheme.primaryColor.withValues(alpha: 0.8),
              AppTheme.lightTheme.colorScheme.secondary,
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo with pulse animation
                Expanded(
                  flex: 3,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: Container(
                            width: 35.w,
                            height: 35.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomIconWidget(
                                    iconName: 'accessibility_new',
                                    color: AppTheme.lightTheme.primaryColor,
                                    size: 12.w,
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    'POSE',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color:
                                              AppTheme.lightTheme.primaryColor,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 2.0,
                                          fontSize: 10.sp,
                                        ),
                                  ),
                                  Text(
                                    'TRACKER',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: AppTheme
                                              .lightTheme.colorScheme.secondary,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.5,
                                          fontSize: 8.sp,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // App Name
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    'PoseTracker Pro',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: 1.h),

                // Tagline
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Text(
                    'AI-Powered Fitness Companion',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w400,
                          fontSize: 12.sp,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: 6.h),

                // Loading Section
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Loading Progress Bar
                      Container(
                        width: 60.w,
                        height: 0.8.h,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _loadingProgress,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 3.h),

                      // Loading Text
                      Text(
                        _loadingText,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 11.sp,
                            ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 2.h),

                      // Progress Percentage
                      !_hasError
                          ? Text(
                              '${(_loadingProgress * 100).toInt()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                  ),
                            )
                          : Container(),

                      // Error State
                      _hasError
                          ? Column(
                              children: [
                                SizedBox(height: 2.h),
                                CustomIconWidget(
                                  iconName: 'error_outline',
                                  color: Colors.white,
                                  size: 8.w,
                                ),
                                SizedBox(height: 2.h),
                                ElevatedButton(
                                  onPressed: _retryInitialization,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor:
                                        AppTheme.lightTheme.primaryColor,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 1.5.h,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  child: Text(
                                    'Retry',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Container(),
                    ],
                  ),
                ),

                // Bottom spacing
                SizedBox(height: 4.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
