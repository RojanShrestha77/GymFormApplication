import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:gymform_app/core/api/api_client.dart';
import 'package:gymform_app/features/exercise/data/datasources/remote/exercise_remote_datasource.dart';
import 'package:gymform_app/features/exercise/data/repositories/exercise_repository.dart';

import 'package:gymform_app/features/exercise/domain/entities/exercise_session_entity.dart';
import 'package:gymform_app/features/exercise/domain/usecases/predict_exercise_usecase.dart';
import 'package:gymform_app/features/exercise/presentation/state/exercise_state.dart';

final exerciseViewModelProvider =
    StateNotifierProvider<ExerciseViewModel, ExerciseState>((ref) {
      final apiClient = ref.read(apiClientProvider);

      final remoteDataSource = ExerciseRemoteDataSourceImpl(
        apiClient: apiClient,
      );
      final repository = ExerciseRepositoryImpl(
        remoteDataSource: remoteDataSource,
      );

      return ExerciseViewModel(
        predictExerciseUseCase: PredictExerciseUseCase(repository),
      );
    });

class ExerciseViewModel extends StateNotifier<ExerciseState> {
  final PredictExerciseUseCase predictExerciseUseCase;

  ExerciseSessionEntity? _currentSession;

  ExerciseViewModel({required this.predictExerciseUseCase})
    : super(ExerciseInitial());

  void startSession() {
    _currentSession = ExerciseSessionEntity(
      totalReps: 0,
      correctReps: 0,
      incorrectReps: 0,
      startTime: DateTime.now(),
    );

    state = ExerciseSessionActive(session: _currentSession!);
  }

  Future<void> predictForm(List<double> landmarks) async {
    if (_currentSession == null) return;

    final result = await predictExerciseUseCase(landmarks: landmarks);

    result.fold((failure) => state = ExerciseError(failure.message), (
      prediction,
    ) {
      // Update session stats
      final isCorrect = prediction.isCorrect;
      _currentSession = ExerciseSessionEntity(
        totalReps: _currentSession!.totalReps + 1,
        correctReps: _currentSession!.correctReps + (isCorrect ? 1 : 0),
        incorrectReps: _currentSession!.incorrectReps + (isCorrect ? 0 : 1),
        startTime: _currentSession!.startTime,
      );

      state = ExerciseSessionActive(
        session: _currentSession!,
        lastPrediction: prediction,
      );
    });
  }

  void endSession() {
    if (_currentSession != null) {
      final completedSession = ExerciseSessionEntity(
        totalReps: _currentSession!.totalReps,
        correctReps: _currentSession!.correctReps,
        incorrectReps: _currentSession!.incorrectReps,
        startTime: _currentSession!.startTime,
        endTime: DateTime.now(),
      );

      state = ExerciseSessionCompleted(completedSession);
      _currentSession = null;
    }
  }

  void reset() {
    _currentSession = null;
    state = ExerciseInitial();
  }
}
