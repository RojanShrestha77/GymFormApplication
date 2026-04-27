import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymform_app/features/exercise/domain/entities/exercise_session_entity.dart';
import 'package:gymform_app/features/exercise/presentation/pages/home_page.dart';
import 'package:gymform_app/features/exercise/presentation/view_model/exercise_view_model.dart';

class ResultPage extends ConsumerWidget {
  final ExerciseSessionEntity session;

  const ResultPage({super.key, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Complete'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 100, color: Colors.green),
            const SizedBox(height: 24),
            const Text(
              'Great Work!',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 48),

            // Stats Cards
            _ResultCard(
              label: 'Total Reps',
              value: session.totalReps.toString(),
              icon: Icons.fitness_center,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            _ResultCard(
              label: 'Correct Form',
              value: session.correctReps.toString(),
              icon: Icons.check,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            _ResultCard(
              label: 'Incorrect Form',
              value: session.incorrectReps.toString(),
              icon: Icons.close,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            _ResultCard(
              label: 'Accuracy',
              value: '${session.accuracy.toStringAsFixed(1)}%',
              icon: Icons.percent,
              color: Colors.deepPurple,
            ),

            const SizedBox(height: 48),

            // Action Buttons
            ElevatedButton(
              onPressed: () {
                ref.read(exerciseViewModelProvider.notifier).reset();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 16,
                ),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Done', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ResultCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
