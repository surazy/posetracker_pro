import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/camera_control_panel.dart';
import './widgets/confidence_score_display.dart';
import './widgets/confidence_threshold_slider.dart';
import './widgets/exercise_header_overlay.dart';
import './widgets/pose_skeleton_painter.dart';

class CameraSetup extends StatefulWidget {
  const CameraSetup({super.key});

  @override
  State<CameraSetup> createState() => _CameraSetupState();
}

class _CameraSetupState extends State<CameraSetup> with TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isCameraInitialized = false;
  bool _isLoading = true;
  
  // Pose detection variables
  List<Map<String, dynamic>> _currentKeypoints = [];
  double _confidenceThreshold = 0.7;
  double _currentConfidence = 0.0;
  bool _isPoseStable = false;
  int _stableSeconds = 0;
  Timer? _stableTimer;
  Timer? _poseDetectionTimer;
  
  // Exercise data
  String _selectedExercise = 'Push-ups';
  String _exerciseInstruction = 'Position yourself in the camera view and maintain a stable pose for 3 seconds';
  
  // Mock pose detection data
  final List<Map<String, dynamic>> _mockPoseData = [
    {
      "keypoints": [
        {"x": 0.5, "y": 0.2, "confidence": 0.9}, // nose
        {"x": 0.48, "y": 0.18, "confidence": 0.85}, // left eye
        {"x": 0.52, "y": 0.18, "confidence": 0.85}, // right eye
        {"x": 0.46, "y": 0.22, "confidence": 0.8}, // left ear
        {"x": 0.54, "y": 0.22, "confidence": 0.8}, // right ear
        {"x": 0.42, "y": 0.35, "confidence": 0.9}, // left shoulder
        {"x": 0.58, "y": 0.35, "confidence": 0.9}, // right shoulder
        {"x": 0.38, "y": 0.5, "confidence": 0.85}, // left elbow
        {"x": 0.62, "y": 0.5, "confidence": 0.85}, // right elbow
        {"x": 0.35, "y": 0.65, "confidence": 0.8}, // left wrist
        {"x": 0.65, "y": 0.65, "confidence": 0.8}, // right wrist
        {"x": 0.45, "y": 0.7, "confidence": 0.9}, // left hip
        {"x": 0.55, "y": 0.7, "confidence": 0.9}, // right hip
        {"x": 0.43, "y": 0.85, "confidence": 0.85}, // left knee
        {"x": 0.57, "y": 0.85, "confidence": 0.85}, // right knee
        {"x": 0.41, "y": 0.95, "confidence": 0.8}, // left ankle
        {"x": 0.59, "y": 0.95, "confidence": 0.8}, // right ankle
      ],
      "confidence": 0.85
    },
    { "keypoints": [ {"x": 0.52, "y": 0.22, "confidence": 0.75},
{"x": 0.49, "y": 0.19, "confidence": 0.7},
{"x": 0.55, "y": 0.19, "confidence": 0.7},
{"x": 0.47, "y": 0.24, "confidence": 0.65},
{"x": 0.57, "y": 0.24, "confidence": 0.65},
{"x": 0.4, "y": 0.37, "confidence": 0.8},
{"x": 0.6, "y": 0.37, "confidence": 0.8},
{"x": 0.36, "y": 0.52, "confidence": 0.75},
{"x": 0.64, "y": 0.52, "confidence": 0.75},
{"x": 0.33, "y": 0.67, "confidence": 0.7},
{"x": 0.67, "y": 0.67, "confidence": 0.7},
{"x": 0.47, "y": 0.72, "confidence": 0.8},
{"x": 0.53, "y": 0.72, "confidence": 0.8},
{"x": 0.45, "y": 0.87, "confidence": 0.75},
{"x": 0.55, "y": 0.87, "confidence": 0.75},
{"x": 0.43, "y": 0.97, "confidence": 0.7},
{"x": 0.57, "y": 0.97, "confidence": 0.7},
],
"confidence": 0.72 },
{ "keypoints": [ {"x": 0.48, "y": 0.25, "confidence": 0.6},
{"x": 0.46, "y": 0.22, "confidence": 0.55},
{"x": 0.5, "y": 0.22, "confidence": 0.55},
{"x": 0.44, "y": 0.27, "confidence": 0.5},
{"x": 0.52, "y": 0.27, "confidence": 0.5},
{"x": 0.38, "y": 0.4, "confidence": 0.65},
{"x": 0.62, "y": 0.4, "confidence": 0.65},
{"x": 0.34, "y": 0.55, "confidence": 0.6},
{"x": 0.66, "y": 0.55, "confidence": 0.6},
{"x": 0.31, "y": 0.7, "confidence": 0.55},
{"x": 0.69, "y": 0.7, "confidence": 0.55},
{"x": 0.49, "y": 0.75, "confidence": 0.65},
{"x": 0.51, "y": 0.75, "confidence": 0.65},
{"x": 0.47, "y": 0.9, "confidence": 0.6},
{"x": 0.53, "y": 0.9, "confidence": 0.6},
{"x": 0.45, "y": 1.0, "confidence": 0.55},
{"x": 0.55, "y": 1.0, "confidence": 0.55},
],
"confidence": 0.58 },
  ];
  
  int _currentMockIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _startPoseDetection();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _stableTimer?.cancel();
    _poseDetectionTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        // Start with back camera for better pose detection
        _selectedCameraIndex = _cameras.indexWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
        );
        if (_selectedCameraIndex == -1) _selectedCameraIndex = 0;
        
        await _setupCamera();
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> _setupCamera() async {
    if (_cameras.isEmpty) return;
    
    try {
      _cameraController?.dispose();
      
      _cameraController = CameraController(
        _cameras[_selectedCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );
      
      await _cameraController!.initialize();
      
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error setting up camera: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startPoseDetection() {
    _poseDetectionTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) {
        _simulatePoseDetection();
      }
    });
  }

  void _simulatePoseDetection() {
    // Cycle through mock pose data to simulate real-time detection
    final mockData = _mockPoseData[_currentMockIndex % _mockPoseData.length];
    _currentMockIndex++;
    
    final keypoints = (mockData['keypoints'] as List).map((point) => {
      'x': (point['x'] as double) + (math.Random().nextDouble() - 0.5) * 0.02,
      'y': (point['y'] as double) + (math.Random().nextDouble() - 0.5) * 0.02,
      'confidence': (point['confidence'] as double) + (math.Random().nextDouble() - 0.5) * 0.1,
    }).toList();
    
    final confidence = (mockData['confidence'] as double) + (math.Random().nextDouble() - 0.5) * 0.1;
    
    setState(() {
      _currentKeypoints = keypoints;
      _currentConfidence = confidence.clamp(0.0, 1.0);
    });
    
    _checkPoseStability();
  }

  void _checkPoseStability() {
    final isCurrentlyStable = _currentConfidence >= _confidenceThreshold;
    
    if (isCurrentlyStable && !_isPoseStable) {
      // Start stability timer
      _isPoseStable = true;
      _stableSeconds = 0;
      _stableTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_currentConfidence >= _confidenceThreshold) {
          setState(() {
            _stableSeconds++;
          });
          
          if (_stableSeconds >= 3) {
            HapticFeedback.lightImpact();
          }
        } else {
          // Lost stability
          setState(() {
            _isPoseStable = false;
            _stableSeconds = 0;
          });
          timer.cancel();
        }
      });
    } else if (!isCurrentlyStable && _isPoseStable) {
      // Lost stability
      setState(() {
        _isPoseStable = false;
        _stableSeconds = 0;
      });
      _stableTimer?.cancel();
    }
  }

  void _flipCamera() async {
    if (_cameras.length <= 1) return;
    
    setState(() {
      _isLoading = true;
    });
    
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCamera();
    
    HapticFeedback.selectionClick();
  }

  void _startWorkout() {
    HapticFeedback.mediumImpact();
    Navigator.pushNamed(context, '/active-workout-session');
  }

  void _goBack() {
    Navigator.pop(context);
  }

  bool get _isReadyToStart => _isPoseStable && _stableSeconds >= 3;

  String get _readyStateMessage {
    if (_currentConfidence < _confidenceThreshold) {
      return 'Position yourself in the camera view';
    } else if (!_isPoseStable) {
      return 'Hold your position steady...';
    } else if (_stableSeconds < 3) {
      return 'Hold steady for ${3 - _stableSeconds} more seconds';
    } else {
      return 'Ready to start workout!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: Center(
                  child: _isLoading
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryLight,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Initializing Camera...',
                            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'camera_alt',
                            color: Colors.white,
                            size: 15.w,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Camera not available',
                            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                ),
              ),
            ),
          
          // Pose skeleton overlay
          if (_isCameraInitialized && _currentKeypoints.isNotEmpty)
            Positioned.fill(
              child: CustomPaint(
                painter: PoseSkeletonPainter(
                  keypoints: _currentKeypoints,
                  confidenceThreshold: _confidenceThreshold,
                ),
              ),
            ),
          
          // Exercise header overlay
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ExerciseHeaderOverlay(
              exerciseName: _selectedExercise,
              instruction: _exerciseInstruction,
              onBack: _goBack,
            ),
          ),
          
          // Confidence score display
          if (_isCameraInitialized)
            ConfidenceScoreDisplay(
              confidence: _currentConfidence,
              isStable: _isPoseStable,
              stableSeconds: _stableSeconds,
            ),
          
          // Confidence threshold slider
          Positioned(
            left: 4.w,
            right: 4.w,
            bottom: 25.h,
            child: ConfidenceThresholdSlider(
              value: _confidenceThreshold,
              onChanged: (value) {
                setState(() {
                  _confidenceThreshold = value;
                });
                HapticFeedback.selectionClick();
              },
            ),
          ),
          
          // Camera control panel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CameraControlPanel(
              onFlipCamera: _flipCamera,
              onStartWorkout: _startWorkout,
              isReadyToStart: _isReadyToStart,
              isLoading: _isLoading,
              readyStateMessage: _readyStateMessage,
            ),
          ),
        ],
      ),
    );
  }
}