import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class GetMeUseCase {
  final AuthRepository _repository;
  GetMeUseCase(this._repository);

  Future<AuthUser> call() => _repository.getMe();
}
