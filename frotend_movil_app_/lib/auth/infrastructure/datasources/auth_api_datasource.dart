import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/auth_user_model.dart';

abstract class AuthApiDatasource {
  Future<Map<String, dynamic>> login(String correo, String password);
  Future<void> logout(String refreshToken);
  Future<Map<String, dynamic>> getMe();
  Future<Map<String, dynamic>> registerPassenger(Map<String, dynamic> data);
  Future<Map<String, dynamic>> registerDriver(Map<String, dynamic> data);
  Future<void> changePassword(Map<String, dynamic> data);
}

class AuthApiDatasourceImpl implements AuthApiDatasource {
  final ApiClient _client;
  AuthApiDatasourceImpl(this._client);

  @override
  Future<Map<String, dynamic>> login(String correo, String password) async {
    final response = await _client.dio.post(
      ApiConstants.login,
      data: {'correo': correo, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<void> logout(String refreshToken) async {
    await _client.dio.post(
      ApiConstants.logout,
      data: {'refresh': refreshToken},
    );
  }

  @override
  Future<Map<String, dynamic>> getMe() async {
    final response = await _client.dio.get(ApiConstants.me);
    return response.data['data'] as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> registerPassenger(Map<String, dynamic> data) async {
    final response = await _client.dio.post(ApiConstants.register, data: data);
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> registerDriver(Map<String, dynamic> data) async {
    final response = await _client.dio.post(ApiConstants.registerDriver, data: data);
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<void> changePassword(Map<String, dynamic> data) async {
    await _client.dio.post(ApiConstants.changePassword, data: data);
  }
}
