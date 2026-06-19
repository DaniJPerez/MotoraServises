import '../entities/dashboard_stats.dart';

abstract class AdminRepository {
  Future<DashboardStats> getDashboardStats();
  Future<List<Map<String, dynamic>>> getPendingDrivers();
  Future<bool> approveDriver(String driverId);
  Future<bool> rejectDriver(String driverId);
  Future<List<Map<String, dynamic>>> getUsers();
  Future<bool> suspendUser(String userId, String reason);
  Future<List<Map<String, dynamic>>> getReportedAccounts();
  Future<bool> suspendReportedAccount(String accountId, String reason);
  Future<Map<String, dynamic>> getFares();
  Future<bool> updateFare(String fareId, Map<String, dynamic> fareData);
  Future<List<Map<String, dynamic>>> getRides({String? estado, String? fecha});
  Future<Map<String, dynamic>> getSettings();
  Future<bool> updateSettings(Map<String, dynamic> settings);
}
