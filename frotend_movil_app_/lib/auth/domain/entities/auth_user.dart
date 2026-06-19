import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final String id;
  final String nombre;
  final String apellido;
  final String correo;
  final String role;
  final String estadoCuenta;
  final String? telefono;
  final double calificacionPromedio;
  final DriverProfile? driverProfile;

  const AuthUser({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.correo,
    required this.role,
    required this.estadoCuenta,
    this.telefono,
    this.calificacionPromedio = 0.0,
    this.driverProfile,
  });

  bool get isPassenger  => role == 'passenger';
  bool get isDriver     => role == 'driver';
  bool get isAdmin      => role == 'admin' || role == 'super_admin';
  bool get isSuspended  => estadoCuenta == 'suspendido';
  String get nombreCompleto => '$nombre $apellido';

  @override
  List<Object?> get props => [id, correo, role, estadoCuenta];
}

class AuthTokens extends Equatable {
  final String access;
  final String refresh;

  const AuthTokens({required this.access, required this.refresh});

  @override
  List<Object?> get props => [access, refresh];
}

class DriverProfile extends Equatable {
  final String id;
  final String estado;
  final bool disponible;
  final String numeroLicencia;
  final double calificacionPromedio;

  const DriverProfile({
    required this.id,
    required this.estado,
    required this.disponible,
    required this.numeroLicencia,
    required this.calificacionPromedio,
  });

  bool get isActive  => estado == 'activo';
  bool get isPending => estado == 'pendiente_aprobacion';

  @override
  List<Object?> get props => [id, estado, disponible];
}
