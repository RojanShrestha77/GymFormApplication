import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gymform_app/core/api/api_client.dart';
import 'package:gymform_app/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:gymform_app/features/auth/data/repositories/auth_repository.dart';
import 'package:gymform_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:gymform_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:gymform_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:gymform_app/features/auth/presentation/state/auth_state.dart';

final authViewModelProvider = StateNotifierProvider<AuthViewModel, AuthState>((
  ref,
) {
  final apiClient = ref.read(apiClientProvider);
  final storage = const FlutterSecureStorage();

  final remoteDataSource = AuthRemoteDataSourceImpl(
    apiClient: apiClient,
    storage: storage,
  );

  final repository = AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    storage: storage,
  );

  return AuthViewModel(
    loginUseCase: LoginUseCase(repository),
    registerUseCase: RegisterUseCase(repository),
    logoutUseCase: LogoutUseCase(repository),
  );
});

class AuthViewModel extends StateNotifier<AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;

  AuthViewModel({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
  }) : super(AuthInitial());

  Future<void> login({required String email, required String password}) async {
    state = AuthLoading();

    final result = await loginUseCase(email: email, password: password);

    result.fold(
      (failure) => state = AuthError(failure.message),
      (user) => state = AuthSuccess(user),
    );
  }

  Future<void> register({
    required String email,
    required String password,
    String? name,
  }) async {
    state = AuthLoading();

    final result = await registerUseCase(
      email: email,
      password: password,
      name: name,
    );

    result.fold(
      (failure) => state = AuthError(failure.message),
      (user) => state = AuthSuccess(user),
    );
  }

  Future<void> logout() async {
    state = AuthLoading();

    final result = await logoutUseCase();

    result.fold(
      (failure) => state = AuthError(failure.message),
      (_) => state = AuthLoggedOut(),
    );
  }
}
