import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.nombre,
    required super.apellido,
    required super.correo,
    required super.role,
    required super.estadoCuenta,
    super.telefono,
    super.calificacionPromedio,
    super.driverProfile,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'].toString(),
      nombre: json['nombre'],
      apellido: json['apellido'],
      correo: json['correo'],
      role: json['role'],
      estadoCuenta: json['estado_cuenta'] ?? 'activo',
      telefono: json['telefono'],
      calificacionPromedio: (json['calificacion_promedio'] ?? 0).toDouble(),
      driverProfile: json['driver_profile'] != null
          ? DriverProfileModel.fromJson(json['driver_profile'])
          : null,
    );
  }
}

class AuthTokensModel extends AuthTokens {
  const AuthTokensModel({required super.access, required super.refresh});

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      access: json['access'],
      refresh: json['refresh'],
    );
  }
}

class DriverProfileModel extends DriverProfile {
  const DriverProfileModel({
    required super.id,
    required super.estado,
    required super.disponible,
    required super.numeroLicencia,
    required super.calificacionPromedio,
  });

  factory DriverProfileModel.fromJson(Map<String, dynamic> json) {
    return DriverProfileModel(
      id: json['id'].toString(),
      estado: json['estado'],
      disponible: json['disponible'] ?? false,
      numeroLicencia: json['numero_licencia'] ?? '',
      calificacionPromedio: (json['calificacion_promedio'] ?? 0).toDouble(),
    );
  }
}
