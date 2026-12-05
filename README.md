# PoseTracker Pro

A Flutter prototype for a pose-tracking experience. It includes exercise selection, camera setup, a workout session with a skeleton overlay and rep display, and a results screen. This README does not claim that motion tracking or any particular device configuration has been validated.

## Run locally

With Flutter installed and a supported device or emulator selected:

```sh
flutter pub get
flutter run
```

Use `flutter analyze` to check the Dart source. See the [app entry point](lib/main.dart), [workout session](lib/presentation/active_workout_session/active_workout_session.dart), and [results screen](lib/presentation/workout_results/workout_results.dart). Use a real test device when checking camera and pose behavior.
