import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;
  LoginUseCase(this._repository);

  Future<({AuthUser user, AuthTokens tokens})> call({
    required String correo,
    required String password,
  }) =>
      _repository.login(correo: correo, password: password);
}
