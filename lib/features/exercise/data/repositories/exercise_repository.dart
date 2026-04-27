import 'package:dartz/dartz.dart';
import 'package:gymform_app/core/error/failures.dart';
import 'package:gymform_app/features/exercise/data/datasources/remote/exercise_remote_datasource.dart';
import 'package:gymform_app/features/exercise/domain/entities/prediction_entity.dart';
import 'package:gymform_app/features/exercise/domain/repositories/exercise_repository.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  final ExerciseRemoteDataSource remoteDataSource;

  ExerciseRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, PredictionEntity>> predictExerciseForm({
    required List<double> landmarks,
  }) async {
    try {
      final prediction = await remoteDataSource.predictExerciseForm(
        landmarks: landmarks,
      );
      return Right(prediction);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
