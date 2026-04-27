import 'package:equatable/equatable.dart';

class ExerciseSessionEntity extends Equatable {
  final int totalReps;
  final int correctReps;
  final int incorrectReps;
  final DateTime startTime;
  final DateTime? endTime;

  const ExerciseSessionEntity({
    required this.totalReps,
    required this.correctReps,
    required this.incorrectReps,
    required this.startTime,
    this.endTime,
  });

  double get accuracy => totalReps > 0 ? (correctReps / totalReps) * 100 : 0;

  @override
  List<Object?> get props => [
    totalReps,
    correctReps,
    incorrectReps,
    startTime,
    endTime,
  ];
}
