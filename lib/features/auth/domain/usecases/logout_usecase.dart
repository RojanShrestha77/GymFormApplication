import 'package:dartz/dartz.dart';
import 'package:gymform_app/core/error/failures.dart';
import 'package:gymform_app/features/auth/domain/repositories/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<Either<Failure, void>> call() async {
    return await repository.logout();
  }
}
