import 'package:dio/dio.dart';
import 'package:gymform_app/core/api/api_client.dart';
import 'package:gymform_app/core/api/api_endpoints.dart';
import 'package:gymform_app/features/exercise/data/models/prediction_model.dart';

abstract class ExerciseRemoteDataSource {
  Future<PredictionModel> predictExerciseForm({
    required List<double> landmarks,
  });
}

class ExerciseRemoteDataSourceImpl implements ExerciseRemoteDataSource {
  final ApiClient apiClient;

  ExerciseRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PredictionModel> predictExerciseForm({
    required List<double> landmarks,
  }) async {
    try {
      final response = await apiClient.post(
        ApiEndpoints.predict,
        data: {'landmarks': landmarks},
      );

      if (response.statusCode == 200) {
        return PredictionModel.fromJson(response.data);
      } else {
        throw Exception('Prediction failed');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Prediction failed');
    }
  }
}
