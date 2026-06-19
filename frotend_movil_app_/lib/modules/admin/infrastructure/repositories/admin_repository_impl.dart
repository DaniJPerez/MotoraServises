import 'package:frotend_movil_app_/modules/admin/domain/entities/dashboard_stats.dart';
import 'package:frotend_movil_app_/modules/admin/domain/repositories/admin_repository.dart';
import 'package:frotend_movil_app_/modules/admin/infrastructure/datasources/admin_api_datasource.dart';
import 'package:frotend_movil_app_/modules/admin/infrastructure/models/dashboard_stats_model.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminApiDatasource _datasource;

  AdminRepositoryImpl(this._datasource);

  @override
  Future<DashboardStats> getDashboardStats() async {
    final data = await _datasource.getDashboardStats();
    return DashboardStatsModel.fromJson(data);
  }

  @override
  Future<List<Map<String, dynamic>>> getPendingDrivers() {
    return _datasource.getPendingDrivers();
  }

  @override
  Future<bool> approveDriver(String driverId) async {
    await _datasource.approveDriver(driverId);
    return true;
  }

  @override
  Future<bool> rejectDriver(String driverId) async {
    await _datasource.rejectDriver(driverId);
    return true;
  }

  @override
  Future<List<Map<String, dynamic>>> getUsers() {
    return _datasource.getUsers();
  }

  @override
  Future<bool> suspendUser(String userId, String reason) async {
    await _datasource.suspendUser(userId, reason);
    return true;
  }

  @override
  Future<List<Map<String, dynamic>>> getReportedAccounts() {
    return _datasource.getReportedAccounts();
  }

  @override
  Future<bool> suspendReportedAccount(String accountId, String reason) async {
    await _datasource.suspendReportedAccount(accountId, reason);
    return true;
  }

  @override
  Future<Map<String, dynamic>> getFares() {
    return _datasource.getFares();
  }

  @override
  Future<bool> updateFare(String fareId, Map<String, dynamic> fareData) async {
    await _datasource.updateFare(fareId, fareData);
    return true;
  }

  @override
  Future<List<Map<String, dynamic>>> getRides({String? estado, String? fecha}) {
    return _datasource.getRides(estado: estado, fecha: fecha);
  }

  @override
  Future<Map<String, dynamic>> getSettings() {
    return _datasource.getSettings();
  }

  @override
  Future<bool> updateSettings(Map<String, dynamic> settings) async {
    await _datasource.updateSettings(settings);
    return true;
  }
}
