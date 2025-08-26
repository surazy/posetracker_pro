import 'package:flutter/material.dart';
import '../presentation/active_workout_session/active_workout_session.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/camera_setup/camera_setup.dart';
import '../presentation/camera_permission_request/camera_permission_request.dart';
import '../presentation/exercise_selection_home/exercise_selection_home.dart';
import '../presentation/workout_results/workout_results.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String activeWorkoutSession = '/active-workout-session';
  static const String splash = '/splash-screen';
  static const String cameraSetup = '/camera-setup';
  static const String cameraPermissionRequest = '/camera-permission-request';
  static const String exerciseSelectionHome = '/exercise-selection-home';
  static const String workoutResults = '/workout-results';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    activeWorkoutSession: (context) => const ActiveWorkoutSession(),
    splash: (context) => const SplashScreen(),
    cameraSetup: (context) => const CameraSetup(),
    cameraPermissionRequest: (context) => const CameraPermissionRequest(),
    exerciseSelectionHome: (context) => const ExerciseSelectionHome(),
    workoutResults: (context) => const WorkoutResults(),
    // TODO: Add your other routes here
  };
}
