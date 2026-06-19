import 'package:equatable/equatable.dart';
import 'package:frotend_movil_app_/modules/admin/domain/entities/dashboard_stats.dart';

abstract class AdminState extends Equatable {
  const AdminState();

  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {
  const AdminInitial();
}

class AdminLoading extends AdminState {
  const AdminLoading();
}

class AdminDashboardLoaded extends AdminState {
  final DashboardStats stats;

  const AdminDashboardLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

class AdminDriversLoaded extends AdminState {
  final List<Map<String, dynamic>> drivers;

  const AdminDriversLoaded(this.drivers);

  @override
  List<Object?> get props => [drivers];
}

class AdminUsersLoaded extends AdminState {
  final List<Map<String, dynamic>> users;

  const AdminUsersLoaded(this.users);

  @override
  List<Object?> get props => [users];
}

class AdminReportedAccountsLoaded extends AdminState {
  final List<Map<String, dynamic>> accounts;

  const AdminReportedAccountsLoaded(this.accounts);

  @override
  List<Object?> get props => [accounts];
}

class AdminFaresLoaded extends AdminState {
  final Map<String, dynamic> fare;

  const AdminFaresLoaded(this.fare);

  @override
  List<Object?> get props => [fare];
}

class AdminRidesLoaded extends AdminState {
  final List<Map<String, dynamic>> rides;

  const AdminRidesLoaded(this.rides);

  @override
  List<Object?> get props => [rides];
}

class AdminSettingsLoaded extends AdminState {
  final Map<String, dynamic> settings;

  const AdminSettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

class AdminActionSuccess extends AdminState {
  final String message;

  const AdminActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminError extends AdminState {
  final String message;

  const AdminError(this.message);

  @override
  List<Object?> get props => [message];
}
