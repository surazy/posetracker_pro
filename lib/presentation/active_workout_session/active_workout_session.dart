import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/camera_preview_overlay.dart';
import './widgets/pose_confidence_indicator.dart';
import './widgets/rep_counter_display.dart';
import './widgets/workout_controls_panel.dart';

class ActiveWorkoutSession extends StatefulWidget {
  const ActiveWorkoutSession({super.key});

  @override
  State<ActiveWorkoutSession> createState() => _ActiveWorkoutSessionState();
}

class _ActiveWorkoutSessionState extends State<ActiveWorkoutSession>
    with WidgetsBindingObserver {
  // Camera and pose detection
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;

  // ML Kit Pose Detection
  PoseDetector? _poseDetector;
  bool _isProcessingImage = false;
  StreamSubscription<CameraImage>? _imageStreamSubscription;

  // Pose detection data
  List<Map<String, dynamic>> _poseKeypoints = [];
  double _overallConfidence = 0.0;
  bool _isPoseDetected = false;
  String? _warningMessage;
  double _confidenceThreshold = 0.5;

  // Pose tracking stability
  List<List<Map<String, dynamic>>> _keypointsHistory = [];
  static const int _historyBufferSize = 5;
  static const double _stabilityThreshold = 0.02;

  // Workout session data
  int _currentReps = 0;
  String _exerciseType = 'Push-ups';
  bool _isPaused = false;
  bool _isSessionActive = true;

  // Timer
  Timer? _workoutTimer;
  Timer? _poseDetectionTimer;
  Timer? _inactivityTimer;
  Duration _elapsedTime = Duration.zero;

  // Exercise-specific data
  double? _currentAngle;
  String? _angleLabel;
  bool _isInDownPosition = false;
  bool _isInUpPosition = false;

  // Biceps curl specific tracking
  bool _isInCurlStartPosition = false;
  double? _previousElbowAngle;

  // Mock pose keypoints for simulation
  final List<Map<String, dynamic>> _mockPoseKeypoints = [
    {"x": 0.5, "y": 0.2, "confidence": 0.8},
    {"x": 0.45, "y": 0.25, "confidence": 0.85},
    {"x": 0.55, "y": 0.25, "confidence": 0.85},
    {"x": 0.4, "y": 0.3, "confidence": 0.8},
    {"x": 0.6, "y": 0.3, "confidence": 0.8},
    {"x": 0.35, "y": 0.4, "confidence": 0.75},
    {"x": 0.65, "y": 0.4, "confidence": 0.75},
    {"x": 0.3, "y": 0.5, "confidence": 0.7},
    {"x": 0.7, "y": 0.5, "confidence": 0.7},
    {"x": 0.45, "y": 0.6, "confidence": 0.8},
    {"x": 0.55, "y": 0.6, "confidence": 0.8},
    {"x": 0.42, "y": 0.7, "confidence": 0.75},
    {"x": 0.58, "y": 0.7, "confidence": 0.75},
    {"x": 0.4, "y": 0.8, "confidence": 0.7},
    {"x": 0.6, "y": 0.8, "confidence": 0.7},
    {"x": 0.38, "y": 0.9, "confidence": 0.65},
    {"x": 0.62, "y": 0.9, "confidence": 0.65},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializePoseDetector();
    _initializeCamera();
    _startWorkoutTimer();
    _startInactivityTimer();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _imageStreamSubscription?.cancel();
    _cameraController?.dispose();
    _poseDetector?.close();
    _workoutTimer?.cancel();
    _inactivityTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _imageStreamSubscription?.cancel();
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  void _initializePoseDetector() {
    final options = PoseDetectorOptions(
      model: PoseDetectionModel.accurate,
      mode: PoseDetectionMode.stream,
    );
    _poseDetector = PoseDetector(options: options);
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        final frontCamera = _cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => _cameras.first,
        );

        _cameraController = CameraController(
          frontCamera,
          ResolutionPreset.high,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.nv21,
        );

        await _cameraController!.initialize();

        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });

          // Start real-time pose detection
          await _startImageStream();
        }
      }
    } catch (e) {
      setState(() {
        _warningMessage = 'Camera initialization failed';
      });
    }
  }

  Future<void> _startImageStream() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      await _cameraController!.startImageStream((CameraImage image) {
        if (!_isProcessingImage && !_isPaused && _isSessionActive) {
          _isProcessingImage = true;
          _processImage(image);
        }
      });
    } catch (e) {
      setState(() {
        _warningMessage = 'Failed to start image stream';
      });
    }
  }

  Future<void> _processImage(CameraImage image) async {
    try {
      final inputImage = _convertCameraImageToInputImage(image);
      if (inputImage != null) {
        final poses = await _poseDetector!.processImage(inputImage);

        if (poses.isNotEmpty && mounted) {
          final pose = poses.first;
          _updatePoseData(pose);
        }
      }
    } catch (e) {
      // Handle pose detection errors silently
    } finally {
      _isProcessingImage = false;
    }
  }

  InputImage? _convertCameraImageToInputImage(CameraImage image) {
    try {
      final camera = _cameras.first;
      final sensorOrientation = camera.sensorOrientation;

      InputImageRotation? rotation;
      if (Platform.isIOS) {
        rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
      } else if (Platform.isAndroid) {
        var rotationCompensation =
            _orientations[_cameraController!.value.deviceOrientation] ?? 0;
        if (camera.lensDirection == CameraLensDirection.front) {
          rotationCompensation =
              (sensorOrientation + rotationCompensation) % 360;
        } else {
          rotationCompensation =
              (sensorOrientation - rotationCompensation + 360) % 360;
        }
        rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
      }

      if (rotation == null) return null;

      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (format == null) return null;

      return InputImage.fromBytes(
        bytes: _concatenatePlanes(image.planes),
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: format,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );
    } catch (e) {
      return null;
    }
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final allBytes = <int>[];
    for (final plane in planes) {
      allBytes.addAll(plane.bytes);
    }
    return Uint8List.fromList(allBytes);
  }

  static const Map<DeviceOrientation, int> _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  void _updatePoseData(Pose pose) {
    final keypoints = <Map<String, dynamic>>[];
    double totalConfidence = 0.0;
    int validPoints = 0;

    // Convert ML Kit pose landmarks to keypoints format
    for (final landmark in pose.landmarks.values) {
      final confidence = landmark.likelihood;
      keypoints.add({
        "x": landmark.x / (_cameraController?.value.previewSize?.width ?? 1),
        "y": landmark.y / (_cameraController?.value.previewSize?.height ?? 1),
        "confidence": confidence,
      });

      if (confidence > _confidenceThreshold) {
        totalConfidence += confidence;
        validPoints++;
      }
    }

    final avgConfidence = validPoints > 0 ? totalConfidence / validPoints : 0.0;

    // Apply stability filtering
    final stabilizedKeypoints = _applyStabilityFilter(keypoints);

    setState(() {
      _poseKeypoints = stabilizedKeypoints;
      _overallConfidence = avgConfidence;
      _isPoseDetected =
          avgConfidence > _confidenceThreshold && validPoints >= 8;

      // Update warning messages based on detection quality
      if (avgConfidence < 0.4) {
        _warningMessage = 'Move closer to camera';
      } else if (avgConfidence < 0.6) {
        _warningMessage = 'Improve lighting';
      } else if (validPoints < 8) {
        _warningMessage = 'Show full body in frame';
      } else {
        _warningMessage = null;
      }
    });

    // Calculate exercise-specific metrics with real pose data
    if (_isPoseDetected) {
      _calculateExerciseMetrics();
    }
  }

  List<Map<String, dynamic>> _applyStabilityFilter(
      List<Map<String, dynamic>> currentKeypoints) {
    // Add current keypoints to history
    _keypointsHistory.add(currentKeypoints);

    // Maintain buffer size
    if (_keypointsHistory.length > _historyBufferSize) {
      _keypointsHistory.removeAt(0);
    }

    // If we don't have enough history, return current keypoints
    if (_keypointsHistory.length < 3) {
      return currentKeypoints;
    }

    // Calculate stabilized keypoints using moving average
    final stabilized = <Map<String, dynamic>>[];

    for (int i = 0; i < currentKeypoints.length; i++) {
      double avgX = 0, avgY = 0, avgConfidence = 0;
      int validFrames = 0;

      for (final frame in _keypointsHistory) {
        if (i < frame.length) {
          final point = frame[i];
          final confidence = point['confidence'] as double;

          if (confidence > _confidenceThreshold) {
            avgX += point['x'] as double;
            avgY += point['y'] as double;
            avgConfidence += confidence;
            validFrames++;
          }
        }
      }

      if (validFrames > 0) {
        stabilized.add({
          "x": avgX / validFrames,
          "y": avgY / validFrames,
          "confidence": avgConfidence / validFrames,
        });
      } else {
        // Use current point if no valid history
        stabilized.add(currentKeypoints[i]);
      }
    }

    return stabilized;
  }

  void _startWorkoutTimer() {
    _workoutTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!_isPaused && _isSessionActive) {
        setState(() {
          _elapsedTime = Duration(seconds: _elapsedTime.inSeconds + 1);
        });
      }
    });
  }

  void _startPoseDetection() {
    _poseDetectionTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      if (!_isPaused && _isSessionActive) {
        _simulatePoseDetection();
      }
    });
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(Duration(minutes: 10), () {
      if (_isSessionActive) {
        _showInactivityDialog();
      }
    });
  }

  void _simulatePoseDetection() {
    // Simulate realistic pose detection with variations
    final random = Random();
    final baseConfidence = 0.7 + (random.nextDouble() * 0.25);

    // Create dynamic keypoints with slight variations
    final dynamicKeypoints = _mockPoseKeypoints.map((point) {
      final variation = (random.nextDouble() - 0.5) * 0.02;
      return {
        "x": (point["x"] as double) + variation,
        "y": (point["y"] as double) + variation,
        "confidence": baseConfidence + (random.nextDouble() * 0.2 - 0.1),
      };
    }).toList();

    setState(() {
      _poseKeypoints = dynamicKeypoints;
      _overallConfidence = baseConfidence;
      _isPoseDetected = baseConfidence > _confidenceThreshold;

      // Update warning message based on confidence
      if (baseConfidence < 0.6) {
        _warningMessage = 'Poor lighting detected';
      } else if (baseConfidence < 0.7) {
        _warningMessage = 'Move closer to camera';
      } else {
        _warningMessage = null;
      }
    });

    // Simulate exercise-specific angle calculation and rep counting
    _calculateExerciseMetrics();
  }

  void _calculateExerciseMetrics() {
    if (_poseKeypoints.length < 16) return;

    switch (_exerciseType.toLowerCase()) {
      case 'push-ups':
        _calculatePushUpMetrics();
        break;
      case 'squats':
        _calculateSquatMetrics();
        break;
      case 'jumping jacks':
        _calculateJumpingJackMetrics();
        break;
      case 'biceps curls':
        _calculateBicepsCurlMetrics();
        break;
    }
  }

  void _calculatePushUpMetrics() {
    // Use real elbow angle calculation
    final leftElbowAngle = _calculateElbowAngle(true);
    final rightElbowAngle = _calculateElbowAngle(false);

    if (leftElbowAngle != null && rightElbowAngle != null) {
      final avgElbowAngle = (leftElbowAngle + rightElbowAngle) / 2;

      setState(() {
        _currentAngle = avgElbowAngle;
        _angleLabel = 'Elbow';
      });

      // Improved rep counting logic
      if (avgElbowAngle < 90 && !_isInDownPosition && _isInUpPosition) {
        _isInDownPosition = true;
        _isInUpPosition = false;
      } else if (avgElbowAngle > 140 && _isInDownPosition && !_isInUpPosition) {
        _isInDownPosition = false;
        _isInUpPosition = true;
        _incrementRep();
      } else if (avgElbowAngle > 120 &&
          !_isInUpPosition &&
          !_isInDownPosition) {
        _isInUpPosition = true;
      }
    }
  }

  void _calculateSquatMetrics() {
    // Use real knee angle calculation
    final leftKneeAngle = _calculateKneeAngle(true);
    final rightKneeAngle = _calculateKneeAngle(false);

    if (leftKneeAngle != null && rightKneeAngle != null) {
      final avgKneeAngle = (leftKneeAngle + rightKneeAngle) / 2;

      setState(() {
        _currentAngle = avgKneeAngle;
        _angleLabel = 'Knee';
      });

      // Improved rep counting logic
      if (avgKneeAngle < 100 && !_isInDownPosition && _isInUpPosition) {
        _isInDownPosition = true;
        _isInUpPosition = false;
      } else if (avgKneeAngle > 150 && _isInDownPosition && !_isInUpPosition) {
        _isInDownPosition = false;
        _isInUpPosition = true;
        _incrementRep();
      } else if (avgKneeAngle > 140 && !_isInUpPosition && !_isInDownPosition) {
        _isInUpPosition = true;
      }
    }
  }

  void _calculateJumpingJackMetrics() {
    // Calculate arm spread angle using shoulder and wrist positions
    final armSpreadAngle = _calculateArmSpreadAngle();

    if (armSpreadAngle != null) {
      setState(() {
        _currentAngle = armSpreadAngle;
        _angleLabel = 'Arm Spread';
      });

      // Rep counting logic
      if (armSpreadAngle > 140 && !_isInUpPosition && _isInDownPosition) {
        _isInUpPosition = true;
        _isInDownPosition = false;
      } else if (armSpreadAngle < 60 && _isInUpPosition && !_isInDownPosition) {
        _isInUpPosition = false;
        _isInDownPosition = true;
        _incrementRep();
      } else if (armSpreadAngle < 80 &&
          !_isInDownPosition &&
          !_isInUpPosition) {
        _isInDownPosition = true;
      }
    }
  }

  void _calculateBicepsCurlMetrics() {
    // Calculate elbow angle for biceps curl
    final leftElbowAngle = _calculateElbowAngle(true);
    final rightElbowAngle = _calculateElbowAngle(false);

    if (leftElbowAngle != null && rightElbowAngle != null) {
      final avgElbowAngle = (leftElbowAngle + rightElbowAngle) / 2;

      setState(() {
        _currentAngle = avgElbowAngle;
        _angleLabel = 'Elbow';
      });

      // Biceps curl rep counting - looking for flexion and extension
      if (avgElbowAngle < 60 && !_isInUpPosition && _isInCurlStartPosition) {
        _isInUpPosition = true; // Curl up position (flexed)
        _isInCurlStartPosition = false;
      } else if (avgElbowAngle > 140 &&
          _isInUpPosition &&
          !_isInCurlStartPosition) {
        _isInUpPosition = false;
        _isInCurlStartPosition = true; // Back to start position
        _incrementRep();
      } else if (avgElbowAngle > 120 &&
          !_isInCurlStartPosition &&
          !_isInUpPosition) {
        _isInCurlStartPosition = true; // Initialize start position
      }
    }
  }

  double? _calculateElbowAngle(bool isLeft) {
    // Calculate elbow angle using shoulder, elbow, and wrist positions
    if (_poseKeypoints.length < 16) return null;

    final shoulderIndex = isLeft ? 11 : 12; // Left/Right shoulder
    final elbowIndex = isLeft ? 13 : 14; // Left/Right elbow
    final wristIndex = isLeft ? 15 : 16; // Left/Right wrist

    if (shoulderIndex < _poseKeypoints.length &&
        elbowIndex < _poseKeypoints.length &&
        wristIndex < _poseKeypoints.length) {
      final shoulder = _poseKeypoints[shoulderIndex];
      final elbow = _poseKeypoints[elbowIndex];
      final wrist = _poseKeypoints[wristIndex];

      if ((shoulder['confidence'] as double) > _confidenceThreshold &&
          (elbow['confidence'] as double) > _confidenceThreshold &&
          (wrist['confidence'] as double) > _confidenceThreshold) {
        return _calculateAngle(
          shoulder['x'] as double,
          shoulder['y'] as double,
          elbow['x'] as double,
          elbow['y'] as double,
          wrist['x'] as double,
          wrist['y'] as double,
        );
      }
    }
    return null;
  }

  double? _calculateKneeAngle(bool isLeft) {
    // Calculate knee angle using hip, knee, and ankle positions
    if (_poseKeypoints.length < 28) return null;

    final hipIndex = isLeft ? 23 : 24; // Left/Right hip
    final kneeIndex = isLeft ? 25 : 26; // Left/Right knee
    final ankleIndex = isLeft ? 27 : 28; // Left/Right ankle

    if (hipIndex < _poseKeypoints.length &&
        kneeIndex < _poseKeypoints.length &&
        ankleIndex < _poseKeypoints.length) {
      final hip = _poseKeypoints[hipIndex];
      final knee = _poseKeypoints[kneeIndex];
      final ankle = _poseKeypoints[ankleIndex];

      if ((hip['confidence'] as double) > _confidenceThreshold &&
          (knee['confidence'] as double) > _confidenceThreshold &&
          (ankle['confidence'] as double) > _confidenceThreshold) {
        return _calculateAngle(
          hip['x'] as double,
          hip['y'] as double,
          knee['x'] as double,
          knee['y'] as double,
          ankle['x'] as double,
          ankle['y'] as double,
        );
      }
    }
    return null;
  }

  double? _calculateArmSpreadAngle() {
    // Calculate arm spread using both shoulders and wrists
    if (_poseKeypoints.length < 17) return null;

    final leftShoulder = _poseKeypoints[11];
    final rightShoulder = _poseKeypoints[12];
    final leftWrist = _poseKeypoints[15];
    final rightWrist = _poseKeypoints[16];

    if ((leftShoulder['confidence'] as double) > _confidenceThreshold &&
        (rightShoulder['confidence'] as double) > _confidenceThreshold &&
        (leftWrist['confidence'] as double) > _confidenceThreshold &&
        (rightWrist['confidence'] as double) > _confidenceThreshold) {
      // Calculate the angle between shoulder line and extended arms
      final shoulderVector = [
        (rightShoulder['x'] as double) - (leftShoulder['x'] as double),
        (rightShoulder['y'] as double) - (leftShoulder['y'] as double),
      ];

      final leftArmVector = [
        (leftWrist['x'] as double) - (leftShoulder['x'] as double),
        (leftWrist['y'] as double) - (leftShoulder['y'] as double),
      ];

      final rightArmVector = [
        (rightWrist['x'] as double) - (rightShoulder['x'] as double),
        (rightWrist['y'] as double) - (rightShoulder['y'] as double),
      ];

      // Calculate angle between left and right arm vectors
      final dotProduct = leftArmVector[0] * rightArmVector[0] +
          leftArmVector[1] * rightArmVector[1];
      final leftMagnitude = sqrt(leftArmVector[0] * leftArmVector[0] +
          leftArmVector[1] * leftArmVector[1]);
      final rightMagnitude = sqrt(rightArmVector[0] * rightArmVector[0] +
          rightArmVector[1] * rightArmVector[1]);

      if (leftMagnitude > 0 && rightMagnitude > 0) {
        final cosAngle = dotProduct / (leftMagnitude * rightMagnitude);
        final angleRad = acos(cosAngle.clamp(-1.0, 1.0));
        return angleRad * (180.0 / pi);
      }
    }
    return null;
  }

  double _calculateAngle(
      double x1, double y1, double x2, double y2, double x3, double y3) {
    // Calculate angle at point (x2, y2) formed by points (x1, y1) and (x3, y3)
    final vector1 = [x1 - x2, y1 - y2];
    final vector2 = [x3 - x2, y3 - y2];

    final dotProduct = vector1[0] * vector2[0] + vector1[1] * vector2[1];
    final magnitude1 = sqrt(vector1[0] * vector1[0] + vector1[1] * vector1[1]);
    final magnitude2 = sqrt(vector2[0] * vector2[0] + vector2[1] * vector2[1]);

    if (magnitude1 > 0 && magnitude2 > 0) {
      final cosAngle = dotProduct / (magnitude1 * magnitude2);
      final angleRad = acos(cosAngle.clamp(-1.0, 1.0));
      return angleRad * (180.0 / pi);
    }

    return 0.0;
  }

  void _incrementRep() {
    setState(() {
      _currentReps++;
    });

    // Haptic feedback
    HapticFeedback.lightImpact();

    // Reset inactivity timer
    _startInactivityTimer();
  }

  void _togglePauseResume() {
    setState(() {
      _isPaused = !_isPaused;
    });

    if (_isPaused) {
      _poseDetectionTimer?.cancel();
    } else {
      _startPoseDetection();
    }
  }

  void _stopWorkout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Stop Workout?',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          'Are you sure you want to stop your workout session? Your progress will be saved.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _endWorkoutSession();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text('Stop Workout'),
          ),
        ],
      ),
    );
  }

  void _endWorkoutSession() {
    setState(() {
      _isSessionActive = false;
    });

    _workoutTimer?.cancel();
    _poseDetectionTimer?.cancel();
    _inactivityTimer?.cancel();

    // Navigate to workout results
    Navigator.pushReplacementNamed(
      context,
      '/workout-results',
      arguments: {
        'reps': _currentReps,
        'duration': _elapsedTime,
        'exerciseType': _exerciseType,
        'caloriesBurned': _calculateCaloriesBurned(),
      },
    );
  }

  int _calculateCaloriesBurned() {
    // Updated calorie calculation with biceps curls
    final minutes = _elapsedTime.inMinutes;
    switch (_exerciseType.toLowerCase()) {
      case 'push-ups':
        return (minutes * 8).round();
      case 'squats':
        return (minutes * 10).round();
      case 'jumping jacks':
        return (minutes * 12).round();
      case 'biceps curls':
        return (minutes * 6).round();
      default:
        return (minutes * 8).round();
    }
  }

  void _showInactivityDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Session Timeout',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          'Your workout session has been inactive for 10 minutes. Would you like to continue or end the session?',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _endWorkoutSession();
            },
            child: Text('End Session'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startInactivityTimer();
            },
            child: Text('Continue'),
          ),
        ],
      ),
    );
  }

  String _formatElapsedTime() {
    final minutes = _elapsedTime.inMinutes;
    final seconds = _elapsedTime.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview with pose overlay
          Positioned.fill(
            child: CameraPreviewOverlay(
              cameraController: _cameraController,
              poseKeypoints: _poseKeypoints,
              confidenceThreshold: _confidenceThreshold,
            ),
          ),

          // Rep counter display
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: RepCounterDisplay(
              currentReps: _currentReps,
              exerciseType: _exerciseType,
              currentAngle: _currentAngle,
              angleLabel: _angleLabel,
            ),
          ),

          // Pose confidence indicator
          PoseConfidenceIndicator(
            overallConfidence: _overallConfidence,
            isPoseDetected: _isPoseDetected,
            warningMessage: _warningMessage,
          ),

          // Workout controls panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: WorkoutControlsPanel(
              isPaused: _isPaused,
              elapsedTime: _formatElapsedTime(),
              onPauseResume: _togglePauseResume,
              onStop: _stopWorkout,
            ),
          ),

          // Pause overlay
          if (_isPaused)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'pause_circle_filled',
                        color: Colors.white,
                        size: 80,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'WORKOUT PAUSED',
                        style: AppTheme.lightTheme.textTheme.headlineSmall
                            ?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Tap Resume to continue',
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}