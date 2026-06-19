import 'package:frotend_movil_app_/core/network/api_client.dart';

abstract class AdminApiDatasource {
  Future<Map<String, dynamic>> getDashboardStats();
  Future<List<Map<String, dynamic>>> getPendingDrivers();
  Future<Map<String, dynamic>> approveDriver(String driverId);
  Future<Map<String, dynamic>> rejectDriver(String driverId);
  Future<List<Map<String, dynamic>>> getUsers();
  Future<Map<String, dynamic>> suspendUser(String userId, String reason);
  Future<List<Map<String, dynamic>>> getReportedAccounts();
  Future<Map<String, dynamic>> suspendReportedAccount(String accountId, String reason);
  Future<Map<String, dynamic>> getFares();
  Future<Map<String, dynamic>> updateFare(String fareId, Map<String, dynamic> fareData);
  Future<List<Map<String, dynamic>>> getRides({String? estado, String? fecha});
  Future<Map<String, dynamic>> getSettings();
  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> settings);
}

class AdminApiDatasourceImpl implements AdminApiDatasource {
  final ApiClient _client;

  AdminApiDatasourceImpl(this._client);

  @override
  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _client.dio.get('/api/v1/admin/dashboard/stats/');
    return response.data['data'] ?? response.data;
  }

  @override
  Future<List<Map<String, dynamic>>> getPendingDrivers() async {
    final response = await _client.dio.get('/api/v1/admin/drivers/pending/');
    final data = response.data['data'] ?? response.data['results'] ?? response.data;
    if (data is List) return List<Map<String, dynamic>>.from(data);
    return [];
  }

  @override
  Future<Map<String, dynamic>> approveDriver(String driverId) async {
    final response = await _client.dio.post(
      '/api/v1/admin/drivers/$driverId/approve/',
      data: {'action': 'approve'},
    );
    return response.data['data'] ?? response.data;
  }

  @override
  Future<Map<String, dynamic>> rejectDriver(String driverId) async {
    final response = await _client.dio.post(
      '/api/v1/admin/drivers/$driverId/approve/',
      data: {'action': 'reject'},
    );
    return response.data['data'] ?? response.data;
  }

  @override
  Future<List<Map<String, dynamic>>> getUsers() async {
    final response = await _client.dio.get('/api/v1/admin/users/');
    final data = response.data['data'] ?? response.data['results'] ?? response.data;
    if (data is List) return List<Map<String, dynamic>>.from(data);
    return [];
  }

  @override
  Future<Map<String, dynamic>> suspendUser(String userId, String reason) async {
    final response = await _client.dio.post(
      '/api/v1/admin/users/$userId/suspend/',
      data: {'reason': reason},
    );
    return response.data['data'] ?? response.data;
  }

  @override
  Future<List<Map<String, dynamic>>> getReportedAccounts() async {
    final response = await _client.dio.get('/api/v1/admin/reported-accounts/');
    final data = response.data['data'] ?? response.data['results'] ?? response.data;
    if (data is List) return List<Map<String, dynamic>>.from(data);
    return [];
  }

  @override
  Future<Map<String, dynamic>> suspendReportedAccount(String accountId, String reason) async {
    final response = await _client.dio.post(
      '/api/v1/admin/accounts/$accountId/suspend/',
      data: {'reason': reason},
    );
    return response.data['data'] ?? response.data;
  }

  @override
  Future<Map<String, dynamic>> getFares() async {
    final response = await _client.dio.get('/api/v1/admin/fares/');
    return response.data['data'] ?? response.data;
  }

  @override
  Future<Map<String, dynamic>> updateFare(String fareId, Map<String, dynamic> fareData) async {
    final response = await _client.dio.put(
      '/api/v1/admin/fares/$fareId/',
      data: fareData,
    );
    return response.data['data'] ?? response.data;
  }

  @override
  Future<List<Map<String, dynamic>>> getRides({String? estado, String? fecha}) async {
    final queryParams = <String, dynamic>{};
    if (estado != null) queryParams['estado'] = estado;
    if (fecha != null) queryParams['fecha'] = fecha;

    final response = await _client.dio.get(
      '/api/v1/admin/rides/',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    final data = response.data['data'] ?? response.data['results'] ?? response.data;
    if (data is List) return List<Map<String, dynamic>>.from(data);
    return [];
  }

  @override
  Future<Map<String, dynamic>> getSettings() async {
    final response = await _client.dio.get('/api/v1/admin/settings/');
    return response.data['data'] ?? response.data;
  }

  @override
  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> settings) async {
    final response = await _client.dio.put(
      '/api/v1/admin/settings/',
      data: settings,
    );
    return response.data['data'] ?? response.data;
  }
}
