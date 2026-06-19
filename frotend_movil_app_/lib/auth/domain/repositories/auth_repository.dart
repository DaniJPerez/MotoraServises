import '../entities/auth_user.dart';
import '../../../core/error/failures.dart';

abstract class AuthRepository {
  Future<({AuthUser user, AuthTokens tokens})> login({
    required String correo,
    required String password,
  });

  Future<void> logout({required String refreshToken});

  Future<AuthUser> getMe();

  Future<AuthUser> registerPassenger({
    required String correo,
    required String nombre,
    required String apellido,
    required String telefono,
    required String password,
    required String passwordConfirm,
  });

  Future<({AuthUser user, AuthTokens tokens})> registerDriver({
    required String correo,
    required String nombre,
    required String apellido,
    required String telefono,
    required String password,
    required String passwordConfirm,
    required String numeroLicencia,
    required String fechaVencimientoLicencia,
    required String marca,
    required String modelo,
    required int anio,
    required String placa,
    required String color,
    required String tipoVehiculo,
  });

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirm,
  });

  Future<bool> isLoggedIn();
  Future<String?> getSavedRole();
}
