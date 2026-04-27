import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymform_app/features/exercise/presentation/pages/result_page.dart';
import 'package:gymform_app/features/exercise/presentation/state/exercise_state.dart';
import 'package:gymform_app/features/exercise/presentation/view_model/exercise_view_model.dart';

class CameraPage extends ConsumerStatefulWidget {
  const CameraPage({super.key});

  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage> {
  bool _isSessionActive = false;

  @override
  void initState() {
    super.initState();
    // TODO: Initialize camera
  }

  void _startSession() {
    ref.read(exerciseViewModelProvider.notifier).startSession();
    setState(() => _isSessionActive = true);
  }

  void _endSession() {
    ref.read(exerciseViewModelProvider.notifier).endSession();
    setState(() => _isSessionActive = false);
  }

  void _simulatePrediction() {
    // TODO: Replace with actual landmark data from camera
    final dummyLandmarks = List.generate(135, (index) => 0.5);
    ref.read(exerciseViewModelProvider.notifier).predictForm(dummyLandmarks);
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
          // Camera Preview Placeholder
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.black,
              child: const Center(
                child: Text(
                  'Camera Preview\n(Coming Soon)',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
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
          if (_isSessionActive)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _simulatePrediction,
                child: const Text('Simulate Rep (Test)'),
              ),
            ),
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
