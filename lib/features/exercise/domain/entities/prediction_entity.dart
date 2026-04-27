import 'package:equatable/equatable.dart';

class PredictionEntity extends Equatable {
  final String prediction;
  final double confidence;
  final String message;

  const PredictionEntity({
    required this.prediction,
    required this.confidence,
    required this.message,
  });

  bool get isCorrect => prediction.toLowerCase() == 'correct';

  @override
  List<Object?> get props => [prediction, confidence, message];
}
