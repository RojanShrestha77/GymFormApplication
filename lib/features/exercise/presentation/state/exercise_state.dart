import 'package:equatable/equatable.dart';
import 'package:gymform_app/features/exercise/domain/entities/prediction_entity.dart';
import 'package:gymform_app/features/exercise/domain/entities/exercise_session_entity.dart';

abstract class ExerciseState extends Equatable {
  const ExerciseState();

  @override
  List<Object?> get props => [];
}

class ExerciseInitial extends ExerciseState {}

class ExerciseLoading extends ExerciseState {}

class ExercisePredictionSuccess extends ExerciseState {
  final PredictionEntity prediction;

  const ExercisePredictionSuccess(this.prediction);

  @override
  List<Object?> get props => [prediction];
}

class ExerciseSessionActive extends ExerciseState {
  final ExerciseSessionEntity session;
  final PredictionEntity? lastPrediction;

  const ExerciseSessionActive({required this.session, this.lastPrediction});

  @override
  List<Object?> get props => [session, lastPrediction];
}

class ExerciseSessionCompleted extends ExerciseState {
  final ExerciseSessionEntity session;

  const ExerciseSessionCompleted(this.session);

  @override
  List<Object?> get props => [session];
}

class ExerciseError extends ExerciseState {
  final String message;

  const ExerciseError(this.message);

  @override
  List<Object?> get props => [message];
}
