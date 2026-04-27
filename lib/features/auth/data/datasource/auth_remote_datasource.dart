import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gymform_app/core/api/api_client.dart';
import 'package:gymform_app/core/api/api_endpoints.dart';
import 'package:gymform_app/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({
    required String email,
    required String password,
    String? name,
  });
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;
  final FlutterSecureStorage storage;

  AuthRemoteDataSourceImpl({required this.apiClient, required this.storage});

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await apiClient.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        // Backend returns: {"access_token": "...", "token_type": "bearer"}
        final token = response.data['access_token'];
        await storage.write(key: 'auth_token', value: token);

        // Create a user entity from email (backend doesn't return user object)
        return UserModel(
          id: email, // Use email as ID for now
          email: email,
          name: null,
        );
      } else {
        throw Exception('Login failed');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Login failed');
    }
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await apiClient.post(
        ApiEndpoints.register,
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        // Backend returns: {"access_token": "...", "token_type": "bearer"}
        final token = response.data['access_token'];
        await storage.write(key: 'auth_token', value: token);

        // Create a user entity from email (backend doesn't return user object)
        return UserModel(
          id: email, // Use email as ID for now
          email: email,
          name: name,
        );
      } else {
        throw Exception('Registration failed');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Registration failed');
    }
  }

  @override
  Future<void> logout() async {
    await storage.delete(key: 'auth_token');
  }
}
