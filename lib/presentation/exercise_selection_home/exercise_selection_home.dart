import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/camera_test_button_widget.dart';
import './widgets/exercise_card_widget.dart';
import './widgets/greeting_header_widget.dart';
import './widgets/quick_start_fab_widget.dart';

class ExerciseSelectionHome extends StatefulWidget {
  const ExerciseSelectionHome({Key? key}) : super(key: key);

  @override
  State<ExerciseSelectionHome> createState() => _ExerciseSelectionHomeState();
}

class _ExerciseSelectionHomeState extends State<ExerciseSelectionHome>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _userName = 'Alex Johnson';
  String _lastUsedExercise = 'Push-ups';
  bool _isRefreshing = false;

  // Mock exercise data
  final List<Map<String, dynamic>> _exercises = [
    {
      "id": 1,
      "name": "Push-ups",
      "difficulty": "Beginner",
      "caloriesPerRep": "0.5",
      "image":
          "https://images.pexels.com/photos/416809/pexels-photo-416809.jpeg?auto=compress&cs=tinysrgb&w=800",
      "description":
          "Classic upper body exercise targeting chest, shoulders, and triceps",
    },
    {
      "id": 2,
      "name": "Squats",
      "difficulty": "Intermediate",
      "caloriesPerRep": "0.8",
      "image":
          "https://images.pexels.com/photos/4162449/pexels-photo-4162449.jpeg?auto=compress&cs=tinysrgb&w=800",
      "description": "Lower body compound movement for legs and glutes",
    },
    {
      "id": 3,
      "name": "Jumping Jacks",
      "difficulty": "Beginner",
      "caloriesPerRep": "1.2",
      "image":
          "https://images.pexels.com/photos/4162492/pexels-photo-4162492.jpeg?auto=compress&cs=tinysrgb&w=800",
      "description": "Full-body cardio exercise for endurance and coordination",
    },
    {
      "id": 4,
      "name": "Biceps Curls",
      "difficulty": "Beginner",
      "caloriesPerRep": "0.4",
      "image":
          "https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?auto=format&fit=crop&w=800&q=80",
      "description":
          "Isolated arm exercise focusing on biceps muscle development",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshExercises() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isRefreshing = false;
    });
  }

  void _navigateToExercise(Map<String, dynamic> exercise) {
    Navigator.pushNamed(
      context,
      '/camera-setup',
      arguments: exercise,
    );
  }

  void _showExerciseContextMenu(Map<String, dynamic> exercise) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.dividerLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              exercise["name"] as String,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),
            _buildContextMenuItem(
              icon: 'info',
              title: 'View Instructions',
              onTap: () {
                Navigator.pop(context);
                _showExerciseInstructions(exercise);
              },
            ),
            _buildContextMenuItem(
              icon: 'star',
              title: 'Set as Default',
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _lastUsedExercise = exercise["name"] as String;
                });
              },
            ),
            _buildContextMenuItem(
              icon: 'history',
              title: 'Exercise History',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/workout-results');
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildContextMenuItem({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: icon,
        size: 24,
        color: AppTheme.lightTheme.colorScheme.primary,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  void _showExerciseInstructions(Map<String, dynamic> exercise) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          '${exercise["name"]} Instructions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise["description"] as String,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'fitness_center',
                  size: 16,
                  color: AppTheme.textSecondaryLight,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Difficulty: ${exercise["difficulty"]}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'local_fire_department',
                  size: 16,
                  color: AppTheme.accentLight,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Burns ${exercise["caloriesPerRep"]} calories per rep',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToExercise(exercise);
            },
            child: const Text('Start Exercise'),
          ),
        ],
      ),
    );
  }

  void _quickStartWorkout() {
    final lastExercise = _exercises.firstWhere(
      (exercise) => exercise["name"] == _lastUsedExercise,
      orElse: () => _exercises.first,
    );
    _navigateToExercise(lastExercise);
  }

  void _testCamera() {
    Navigator.pushNamed(context, '/camera-permission-request');
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // App bar with camera test button
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PoseTracker Pro',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                  ),
                  CameraTestButtonWidget(
                    onPressed: _testCamera,
                  ),
                ],
              ),
            ),

            // Tab bar
            Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Exercise'),
                  Tab(text: 'History'),
                  Tab(text: 'Settings'),
                ],
                indicator: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: AppTheme.lightTheme.colorScheme.onPrimary,
                unselectedLabelColor: AppTheme.textSecondaryLight,
                dividerColor: Colors.transparent,
              ),
            ),

            // Tab bar view
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Exercise tab
                  RefreshIndicator(
                    onRefresh: _refreshExercises,
                    color: AppTheme.lightTheme.colorScheme.primary,
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 2.h),
                              // Greeting header
                              GreetingHeaderWidget(
                                userName: _userName,
                                currentDate: _getCurrentDate(),
                              ),
                              SizedBox(height: 2.h),
                              // Exercise cards
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4.w),
                                child: Text(
                                  'Choose Your Exercise',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimaryLight,
                                      ),
                                ),
                              ),
                              SizedBox(height: 1.h),
                            ],
                          ),
                        ),
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final exercise = _exercises[index];
                              return ExerciseCardWidget(
                                exerciseName: exercise["name"] as String,
                                difficulty: exercise["difficulty"] as String,
                                caloriesPerRep:
                                    exercise["caloriesPerRep"] as String,
                                imageUrl: exercise["image"] as String,
                                onTap: () => _navigateToExercise(exercise),
                                onLongPress: () =>
                                    _showExerciseContextMenu(exercise),
                              );
                            },
                            childCount: _exercises.length,
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(height: 10.h),
                        ),
                      ],
                    ),
                  ),

                  // History tab
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'history',
                          size: 48,
                          color: AppTheme.textSecondaryLight,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Workout History',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppTheme.textSecondaryLight,
                                  ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Your workout history will appear here',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textSecondaryLight,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Settings tab
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'settings',
                          size: 48,
                          color: AppTheme.textSecondaryLight,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Settings',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppTheme.textSecondaryLight,
                                  ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'App settings and preferences',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textSecondaryLight,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0
          ? QuickStartFabWidget(
              onPressed: _quickStartWorkout,
              lastUsedExercise: _lastUsedExercise,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
