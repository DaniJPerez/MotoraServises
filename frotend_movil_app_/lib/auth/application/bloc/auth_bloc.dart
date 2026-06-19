import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/get_me_usecase.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/error/failures.dart';

// ─── EVENTS ───────────────────────────────────────────────────────────────────

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String correo;
  final String password;
  AuthLoginRequested({required this.correo, required this.password});
  @override
  List<Object?> get props => [correo, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthRegisterPassengerRequested extends AuthEvent {
  final String correo, nombre, apellido, telefono, password, passwordConfirm;
  AuthRegisterPassengerRequested({
    required this.correo,
    required this.nombre,
    required this.apellido,
    required this.telefono,
    required this.password,
    required this.passwordConfirm,
  });
  @override
  List<Object?> get props => [correo, nombre];
}

// ─── STATES ───────────────────────────────────────────────────────────────────

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final AuthUser user;
  AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── BLOC ─────────────────────────────────────────────────────────────────────

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetMeUseCase _getMeUseCase;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthBloc(this._loginUseCase, this._logoutUseCase, this._getMeUseCase)
      : super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final token = await _storage.read(key: StorageKeys.accessToken);
      if (token == null) return emit(AuthUnauthenticated());
      final user = await _getMeUseCase();
      emit(AuthAuthenticated(user));
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result = await _loginUseCase(
        correo: event.correo,
        password: event.password,
      );
      emit(AuthAuthenticated(result.user));
    } on UnauthorizedFailure {
      emit(AuthError('Correo o contraseña incorrectos.'));
    } on ValidationFailure catch (e) {
      emit(AuthError(e.message));
    } on NetworkFailure {
      emit(AuthError('Sin conexión a internet.'));
    } catch (e) {
      emit(AuthError('Error inesperado: $e'));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final refreshToken = await _storage.read(key: StorageKeys.refreshToken);
    try {
      if (refreshToken != null) {
        await _logoutUseCase(refreshToken: refreshToken);
      }
    } finally {
      emit(AuthUnauthenticated());
    }
  }
}
