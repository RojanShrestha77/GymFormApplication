import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymform_app/core/services/camera_service.dart';
import 'package:gymform_app/core/services/pose_detection_service.dart';
import 'package:gymform_app/features/exercise/presentation/pages/result_page.dart';
import 'package:gymform_app/features/exercise/presentation/state/exercise_state.dart';
import 'package:gymform_app/features/exercise/presentation/view_model/exercise_view_model.dart';

class CameraPage extends ConsumerStatefulWidget {
  const CameraPage({super.key});

  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage> {
  final CameraService _cameraService = CameraService();
  final PoseDetectionService _poseDetectionService = PoseDetectionService();

  bool _isSessionActive = false;
  bool _isProcessing = false;
  Timer? _predictionTimer;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.intialize();
      if (mounted) setState(() {});

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera error: $e'), backgroundColor: Colors.red,),

        );
      }
    }
  }

  void _startSession() {
    ref.read(exerciseViewModelProvider.notifier).startSession();
    setState(() => _isSessionActive = true);
    _startPoseDetection();
  }

  void _endSession() {
    _stopPoseDetection();
    ref.read(exerciseViewModelProvider.notifier).endSession();
    setState(() => _isSessionActive = false);
  }

  void _startPoseDetection() {
    _cameraService.startImageStream((CameraImage image) async {
      if (_isProcessing) return;
      _isProcessing = true;

      final landmarks = await _poseDetectionService.detectPose(image);

      if(landmarks != null && landmarks.length == 135) {
        // Send Prediction every 2 seconds to avoid overwhelming the API
        _predictionTimer?.cancel();
        _predictionTimer = Timer(const Duration(seconds: 2), () {
          ref.read(exerciseViewModelProvider.notifier).predictForm(landmarks);
        });
      }

      _isProcessing = false;
    });
  }

  void _stopPoseDetection() {
    _predictionTimer?.cancel();
    _cameraService.stopImageStream();
  }

  @override
  void dispose() {
    _predictionTimer?.cancel();
    _cameraService.dispose();
    _poseDetectionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exerciseState = ref.watch(exerciseViewModelProvider);

    ref.listen<ExerciseState>(exerciseViewModelProvider, (previous, next) {
      if (next is ExerciseSessionCompleted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultPage(session: next.session),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Session'),
        actions: [
          if (_isSessionActive)
            IconButton(icon: const Icon(Icons.stop), onPressed: _endSession),
        ],
      ),
      body: Column(
        children: [
          // Camera Preview 
          Expanded(
            flex: 3,
            child: _cameraService.isInitialized 
            ? CameraPreview(_cameraService.Controller!)
            : Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          ),

          // Stats Panel
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: exerciseState is ExerciseSessionActive
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatCard(
                              label: 'Total Reps',
                              value: exerciseState.session.totalReps.toString(),
                              color: Colors.blue,
                            ),
                            _StatCard(
                              label: 'Correct',
                              value: exerciseState.session.correctReps
                                  .toString(),
                              color: Colors.green,
                            ),
                            _StatCard(
                              label: 'Incorrect',
                              value: exerciseState.session.incorrectReps
                                  .toString(),
                              color: Colors.red,
                            ),
                          ],
                        ),
                        if (exerciseState.lastPrediction != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: exerciseState.lastPrediction!.isCorrect
                                  ? Colors.green
                                  : Colors.red,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              exerciseState.lastPrediction!.message,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    )
                  : Center(
                      child: ElevatedButton(
                        onPressed: _startSession,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 48,
                            vertical: 16,
                          ),
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Start Session',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
            ),
          ),

          // Test Button (Remove in production)
            
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }
}
