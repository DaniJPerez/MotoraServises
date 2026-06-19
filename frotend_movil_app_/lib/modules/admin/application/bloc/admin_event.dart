import 'package:equatable/equatable.dart';

abstract class AdminEvent extends Equatable {
  const AdminEvent();

  @override
  List<Object?> get props => [];
}

class AdminLoadDashboardStats extends AdminEvent {
  const AdminLoadDashboardStats();
}

class AdminLoadPendingDrivers extends AdminEvent {
  const AdminLoadPendingDrivers();
}

class AdminApproveDriver extends AdminEvent {
  final String driverId;

  const AdminApproveDriver(this.driverId);

  @override
  List<Object?> get props => [driverId];
}

class AdminRejectDriver extends AdminEvent {
  final String driverId;

  const AdminRejectDriver(this.driverId);

  @override
  List<Object?> get props => [driverId];
}

class AdminLoadUsers extends AdminEvent {
  const AdminLoadUsers();
}

class AdminSuspendUser extends AdminEvent {
  final String userId;
  final String reason;

  const AdminSuspendUser(this.userId, this.reason);

  @override
  List<Object?> get props => [userId, reason];
}

class AdminLoadReportedAccounts extends AdminEvent {
  const AdminLoadReportedAccounts();
}

class AdminSuspendReportedAccount extends AdminEvent {
  final String accountId;
  final String reason;

  const AdminSuspendReportedAccount(this.accountId, this.reason);

  @override
  List<Object?> get props => [accountId, reason];
}

class AdminLoadFares extends AdminEvent {
  const AdminLoadFares();
}

class AdminUpdateFare extends AdminEvent {
  final String fareId;
  final Map<String, dynamic> fareData;

  const AdminUpdateFare(this.fareId, this.fareData);

  @override
  List<Object?> get props => [fareId, fareData];
}

class AdminLoadRides extends AdminEvent {
  final String? estado;
  final String? fecha;

  const AdminLoadRides({this.estado, this.fecha});

  @override
  List<Object?> get props => [estado, fecha];
}

class AdminLoadSettings extends AdminEvent {
  const AdminLoadSettings();
}

class AdminUpdateSettings extends AdminEvent {
  final Map<String, dynamic> settings;

  const AdminUpdateSettings(this.settings);

  @override
  List<Object?> get props => [settings];
}
