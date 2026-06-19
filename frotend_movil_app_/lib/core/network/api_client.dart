import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/api_constants.dart';
import '../error/failures.dart';

class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(_storage, _dio),
      PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
        error: true,
        compact: true,
      ),
    ]);
  }

  Dio get dio => _dio;

  AppFailure handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
        return const NetworkFailure();
      case DioExceptionType.receiveTimeout:
        return const ServerFailure('El servidor tardó demasiado en responder.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        if (status == 401) return const UnauthorizedFailure();
        if (status == 404) {
          return NotFoundFailure(data?['error']?['detail'] ?? 'Recurso no encontrado.');
        }
        if (status == 400 || status == 422) {
          return ValidationFailure(
            data?['error']?['detail'] ?? 'Datos inválidos.',
            errors: data,
          );
        }
        if (status == 403) {
          return const ServerFailure('No tienes permiso para realizar esta acción.', statusCode: 403);
        }
        if (status == 409) {
          return ServerFailure(
            data?['error'] ?? 'Ya tienes un viaje activo. Cancélalo antes de pedir uno nuevo.',
            statusCode: 409,
          );
        }
        return ServerFailure(
          data?['error']?['detail'] ?? 'Error del servidor.',
          statusCode: status,
        );
      default:
        return const UnknownFailure();
    }
  }
}

class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;
  final Dio _dio;

  _AuthInterceptor(this._storage, this._dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip auth header for login/register endpoints
    final publicPaths = [
      ApiConstants.login,
      ApiConstants.register,
      ApiConstants.registerDriver,
      ApiConstants.tokenRefresh,
    ];
    if (publicPaths.any((p) => options.path.contains(p))) {
      return handler.next(options);
    }

    final token = await _storage.read(key: StorageKeys.accessToken);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Try to refresh token
      final refreshToken = await _storage.read(key: StorageKeys.refreshToken);
      if (refreshToken != null) {
        try {
          final response = await _dio.post(
            ApiConstants.tokenRefresh,
            data: {'refresh': refreshToken},
          );
          final newAccess = response.data['access'];
          await _storage.write(key: StorageKeys.accessToken, value: newAccess);

          // Retry original request
          err.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
          final retryResponse = await _dio.fetch(err.requestOptions);
          return handler.resolve(retryResponse);
        } catch (_) {
          // Refresh failed - clear tokens
          await _storage.deleteAll();
        }
      }
    }
    handler.next(err);
  }
}
