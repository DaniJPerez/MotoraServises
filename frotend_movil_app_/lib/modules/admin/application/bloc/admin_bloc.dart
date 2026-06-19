import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frotend_movil_app_/modules/admin/domain/repositories/admin_repository.dart';
import 'admin_event.dart';
import 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final AdminRepository _repository;

  AdminBloc(this._repository) : super(const AdminInitial()) {
    on<AdminLoadDashboardStats>(_onLoadDashboardStats);
    on<AdminLoadPendingDrivers>(_onLoadPendingDrivers);
    on<AdminApproveDriver>(_onApproveDriver);
    on<AdminRejectDriver>(_onRejectDriver);
    on<AdminLoadUsers>(_onLoadUsers);
    on<AdminSuspendUser>(_onSuspendUser);
    on<AdminLoadReportedAccounts>(_onLoadReportedAccounts);
    on<AdminSuspendReportedAccount>(_onSuspendReportedAccount);
    on<AdminLoadFares>(_onLoadFares);
    on<AdminUpdateFare>(_onUpdateFare);
    on<AdminLoadRides>(_onLoadRides);
    on<AdminLoadSettings>(_onLoadSettings);
    on<AdminUpdateSettings>(_onUpdateSettings);
  }

  Future<void> _onLoadDashboardStats(
    AdminLoadDashboardStats event,
    Emitter<AdminState> emit,
  ) async {
    emit(const AdminLoading());
    try {
      final stats = await _repository.getDashboardStats();
      emit(AdminDashboardLoaded(stats));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadPendingDrivers(
    AdminLoadPendingDrivers event,
    Emitter<AdminState> emit,
  ) async {
    emit(const AdminLoading());
    try {
      final drivers = await _repository.getPendingDrivers();
      emit(AdminDriversLoaded(drivers));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onApproveDriver(
    AdminApproveDriver event,
    Emitter<AdminState> emit,
  ) async {
    try {
      await _repository.approveDriver(event.driverId);
      emit(const AdminActionSuccess('Conductor aprobado exitosamente'));
      add(const AdminLoadPendingDrivers());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onRejectDriver(
    AdminRejectDriver event,
    Emitter<AdminState> emit,
  ) async {
    try {
      await _repository.rejectDriver(event.driverId);
      emit(const AdminActionSuccess('Conductor rechazado exitosamente'));
      add(const AdminLoadPendingDrivers());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadUsers(
    AdminLoadUsers event,
    Emitter<AdminState> emit,
  ) async {
    emit(const AdminLoading());
    try {
      final users = await _repository.getUsers();
      emit(AdminUsersLoaded(users));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onSuspendUser(
    AdminSuspendUser event,
    Emitter<AdminState> emit,
  ) async {
    try {
      await _repository.suspendUser(event.userId, event.reason);
      emit(const AdminActionSuccess('Usuario suspendido exitosamente'));
      add(const AdminLoadUsers());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadReportedAccounts(
    AdminLoadReportedAccounts event,
    Emitter<AdminState> emit,
  ) async {
    emit(const AdminLoading());
    try {
      final accounts = await _repository.getReportedAccounts();
      emit(AdminReportedAccountsLoaded(accounts));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onSuspendReportedAccount(
    AdminSuspendReportedAccount event,
    Emitter<AdminState> emit,
  ) async {
    try {
      await _repository.suspendReportedAccount(event.accountId, event.reason);
      emit(const AdminActionSuccess('Cuenta suspendida exitosamente'));
      add(const AdminLoadReportedAccounts());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadFares(
    AdminLoadFares event,
    Emitter<AdminState> emit,
  ) async {
    emit(const AdminLoading());
    try {
      final fare = await _repository.getFares();
      emit(AdminFaresLoaded(fare));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onUpdateFare(
    AdminUpdateFare event,
    Emitter<AdminState> emit,
  ) async {
    try {
      await _repository.updateFare(event.fareId, event.fareData);
      emit(const AdminActionSuccess('Tarifa actualizada exitosamente'));
      add(const AdminLoadFares());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadRides(
    AdminLoadRides event,
    Emitter<AdminState> emit,
  ) async {
    emit(const AdminLoading());
    try {
      final rides = await _repository.getRides(estado: event.estado, fecha: event.fecha);
      emit(AdminRidesLoaded(rides));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onLoadSettings(
    AdminLoadSettings event,
    Emitter<AdminState> emit,
  ) async {
    emit(const AdminLoading());
    try {
      final settings = await _repository.getSettings();
      emit(AdminSettingsLoaded(settings));
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  Future<void> _onUpdateSettings(
    AdminUpdateSettings event,
    Emitter<AdminState> emit,
  ) async {
    try {
      await _repository.updateSettings(event.settings);
      emit(const AdminActionSuccess('Configuración actualizada exitosamente'));
      add(const AdminLoadSettings());
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }
}
