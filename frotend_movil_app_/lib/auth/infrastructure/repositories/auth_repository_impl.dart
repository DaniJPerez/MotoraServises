import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_api_datasource.dart';
import '../models/auth_user_model.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/error/failures.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiDatasource _datasource;
  final FlutterSecureStorage _storage;

  AuthRepositoryImpl(this._datasource, this._storage);

  @override
  Future<({AuthUser user, AuthTokens tokens})> login({
    required String correo,
    required String password,
  }) async {
    try {
      final data = await _datasource.login(correo, password);
      final user = AuthUserModel.fromJson(data['user']);
      final tokens = AuthTokensModel.fromJson(data['tokens'] ?? data);

      await _storage.write(key: StorageKeys.accessToken, value: tokens.access);
      await _storage.write(key: StorageKeys.refreshToken, value: tokens.refresh);
      await _storage.write(key: StorageKeys.userRole, value: user.role);
      await _storage.write(key: StorageKeys.userId, value: user.id.toString());

      return (user: user as AuthUser, tokens: tokens as AuthTokens);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await _datasource.logout(refreshToken);
    } finally {
      await _storage.deleteAll();
    }
  }

  @override
  Future<AuthUser> getMe() async {
    try {
      final data = await _datasource.getMe();
      return AuthUserModel.fromJson(data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<AuthUser> registerPassenger({
    required String correo,
    required String nombre,
    required String apellido,
    required String telefono,
    required String password,
    required String passwordConfirm,
  }) async {
    try {
      final data = await _datasource.registerPassenger({
        'correo': correo,
        'nombre': nombre,
        'apellido': apellido,
        'telefono': telefono,
        'password': password,
        'password_confirm': passwordConfirm,
      });
      return AuthUserModel.fromJson(data['data']['user']);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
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
  }) async {
    try {
      final data = await _datasource.registerDriver({
        'correo': correo,
        'nombre': nombre,
        'apellido': apellido,
        'telefono': telefono,
        'password': password,
        'password_confirm': passwordConfirm,
        'numero_licencia': numeroLicencia,
        'fecha_vencimiento_licencia': fechaVencimientoLicencia,
        'marca': marca,
        'modelo': modelo,
        'anio': anio,
        'placa': placa,
        'color': color,
        'tipo_vehiculo': tipoVehiculo,
      });
      final user = AuthUserModel.fromJson(data['data']['user']);
      final tokens = AuthTokensModel.fromJson(data['data']['tokens']);

      await _storage.write(key: StorageKeys.accessToken, value: tokens.access);
      await _storage.write(key: StorageKeys.refreshToken, value: tokens.refresh);
      await _storage.write(key: StorageKeys.userRole, value: user.role);

      return (user: user as AuthUser, tokens: tokens as AuthTokens);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirm,
  }) async {
    try {
      await _datasource.changePassword({
        'old_password': oldPassword,
        'new_password': newPassword,
        'new_password_confirm': newPasswordConfirm,
      });
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: StorageKeys.accessToken);
    return token != null;
  }

  @override
  Future<String?> getSavedRole() async {
    return _storage.read(key: StorageKeys.userRole);
  }

  AppFailure _mapError(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    if (status == 401) return const UnauthorizedFailure();
    if (status == 400) {
      return ValidationFailure(
        data?['error']?['detail'] ?? 'Datos inválidos.',
        errors: data,
      );
    }
    return ServerFailure(data?['error']?['detail'] ?? 'Error del servidor.');
  }
}
