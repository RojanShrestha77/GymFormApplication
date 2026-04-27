import 'package:dartz/dartz.dart';
import 'package:gymform_app/core/error/failures.dart';
import 'package:gymform_app/features/exercise/domain/entities/prediction_entity.dart';

abstract class ExerciseRepository {
  Future<Either<Failure, PredictionEntity>> predictExerciseForm({
    required List<double> landmarks,
  });
}
