import 'package:dartz/dartz.dart';
import 'package:gymform_app/core/error/failures.dart';
import 'package:gymform_app/features/auth/domain/entities/user_entity.dart';
import 'package:gymform_app/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
    String? name,
  }) async {
    return await repository.register(
      email: email,
      password: password,
      name: name,
    );
  }
}
