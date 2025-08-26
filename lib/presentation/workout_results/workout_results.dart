import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/achievement_card_widget.dart';
import './widgets/completion_badge_widget.dart';
import './widgets/progress_chart_widget.dart';
import './widgets/social_sharing_widget.dart';
import './widgets/statistics_card_widget.dart';

class WorkoutResults extends StatefulWidget {
  const WorkoutResults({Key? key}) : super(key: key);

  @override
  State<WorkoutResults> createState() => _WorkoutResultsState();
}

class _WorkoutResultsState extends State<WorkoutResults>
    with TickerProviderStateMixin {
  late AnimationController _celebrationController;
  late AnimationController _fadeController;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _fadeAnimation;

  // Mock workout data
  final Map<String, dynamic> workoutData = {
    "sessionId": "session_20250826_001",
    "exerciseType": "Push-ups",
    "totalReps": 45,
    "duration": "12:34",
    "caloriesBurned": "68",
    "averageRepsPerMinute": "3.6",
    "poseConfidenceScore": "94%",
    "startTime": "2025-08-26T18:00:00Z",
    "endTime": "2025-08-26T18:12:34Z",
  };

  final List<Map<String, dynamic>> repProgressData = [
    {"minute": 1, "reps": 8},
    {"minute": 2, "reps": 12},
    {"minute": 3, "reps": 15},
    {"minute": 4, "reps": 18},
    {"minute": 5, "reps": 22},
    {"minute": 6, "reps": 25},
    {"minute": 7, "reps": 28},
    {"minute": 8, "reps": 32},
    {"minute": 9, "reps": 36},
    {"minute": 10, "reps": 39},
    {"minute": 11, "reps": 42},
    {"minute": 12, "reps": 45},
  ];

  final List<Map<String, dynamic>> achievements = [
    {
      "id": "personal_best_reps",
      "title": "Personal Best!",
      "description": "Most reps in a single session",
      "icon": "star",
      "isNew": true,
    },
    {
      "id": "consistency_streak",
      "title": "5-Day Streak",
      "description": "Worked out 5 days in a row",
      "icon": "local_fire_department",
      "isNew": false,
    },
    {
      "id": "form_master",
      "title": "Form Master",
      "description": "Maintained 90%+ pose confidence",
      "icon": "verified",
      "isNew": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startCelebrationAnimation();
  }

  void _initializeAnimations() {
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _celebrationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
  }

  void _startCelebrationAnimation() {
    Future.delayed(const Duration(milliseconds: 300), () {
      _celebrationController.forward();
      _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Workout Results'),
        leading: IconButton(
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            '/exercise-selection-home',
            (route) => false,
          ),
          icon: CustomIconWidget(
            iconName: 'close',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _showDetailedBreakdown(context),
            icon: CustomIconWidget(
              iconName: 'info_outline',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 6.w,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshResults,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(4.w),
          child: Column(
            children: [
              // Celebration Badge
              AnimatedBuilder(
                animation: _celebrationAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _celebrationAnimation.value,
                    child: CompletionBadgeWidget(
                      totalReps: workoutData['totalReps'] as int,
                      exerciseType: workoutData['exerciseType'] as String,
                    ),
                  );
                },
              ),

              SizedBox(height: 4.h),

              // Statistics Cards
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatisticsCardWidget(
                          title: 'Workout Duration',
                          value: workoutData['duration'] as String,
                          unit: 'minutes',
                          iconName: 'timer',
                          iconColor: AppTheme.lightTheme.colorScheme.primary,
                        ),
                        StatisticsCardWidget(
                          title: 'Calories Burned',
                          value: workoutData['caloriesBurned'] as String,
                          unit: 'kcal',
                          iconName: 'local_fire_department',
                          iconColor: AppTheme.lightTheme.colorScheme.error,
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatisticsCardWidget(
                          title: 'Avg Reps/Min',
                          value: workoutData['averageRepsPerMinute'] as String,
                          unit: 'reps/min',
                          iconName: 'speed',
                          iconColor: AppTheme.lightTheme.colorScheme.secondary,
                        ),
                        StatisticsCardWidget(
                          title: 'Pose Confidence',
                          value: workoutData['poseConfidenceScore'] as String,
                          unit: 'accuracy',
                          iconName: 'verified',
                          iconColor: AppTheme.lightTheme.colorScheme.tertiary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 4.h),

              // Progress Chart
              FadeTransition(
                opacity: _fadeAnimation,
                child: ProgressChartWidget(
                  repData: repProgressData,
                ),
              ),

              SizedBox(height: 4.h),

              // Achievements
              FadeTransition(
                opacity: _fadeAnimation,
                child: AchievementCardWidget(
                  achievements: achievements,
                ),
              ),

              SizedBox(height: 4.h),

              // Social Sharing
              FadeTransition(
                opacity: _fadeAnimation,
                child: SocialSharingWidget(
                  totalReps: workoutData['totalReps'] as int,
                  exerciseType: workoutData['exerciseType'] as String,
                  duration: workoutData['duration'] as String,
                  calories: workoutData['caloriesBurned'] as String,
                ),
              ),

              SizedBox(height: 6.h),

              // Action Buttons
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _saveWorkout(context),
                        icon: CustomIconWidget(
                          iconName: 'save',
                          color: Colors.white,
                          size: 5.w,
                        ),
                        label: Text('Save Workout'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 3.5.h),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _startAnotherWorkout(context),
                        icon: CustomIconWidget(
                          iconName: 'fitness_center',
                          color: AppTheme.lightTheme.colorScheme.primary,
                          size: 5.w,
                        ),
                        label: Text('Start Another Workout'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 3.5.h),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshResults() async {
    await Future.delayed(const Duration(seconds: 1));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Workout results updated and synced!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showDetailedBreakdown(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detailed Breakdown',
                    style:
                        AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  _buildDetailItem(
                      'Session ID', workoutData['sessionId'] as String),
                  _buildDetailItem('Start Time', '6:00 PM'),
                  _buildDetailItem('End Time', '6:12 PM'),
                  _buildDetailItem(
                      'Exercise Type', workoutData['exerciseType'] as String),
                  _buildDetailItem(
                      'Total Repetitions', '${workoutData['totalReps']} reps'),
                  _buildDetailItem('Best Minute', '4th minute (6 reps)'),
                  _buildDetailItem('Pose Detection Accuracy',
                      workoutData['poseConfidenceScore'] as String),
                  _buildDetailItem('Calories Calculation',
                      'Based on body weight and exercise intensity'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 35.w,
            child: Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _saveWorkout(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content:
            Text('Workout saved successfully! Data synced to health apps.'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _startAnotherWorkout(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/exercise-selection-home',
      (route) => false,
    );
  }
}
