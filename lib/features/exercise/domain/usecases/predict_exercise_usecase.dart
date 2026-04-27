import 'package:dartz/dartz.dart';
import 'package:gymform_app/core/error/failures.dart';
import 'package:gymform_app/features/exercise/domain/entities/prediction_entity.dart';
import 'package:gymform_app/features/exercise/domain/repositories/exercise_repository.dart';

class PredictExerciseUseCase {
  final ExerciseRepository repository;

  PredictExerciseUseCase(this.repository);

  Future<Either<Failure, PredictionEntity>> call({
    required List<double> landmarks,
  }) async {
    return await repository.predictExerciseForm(landmarks: landmarks);
  }
}
