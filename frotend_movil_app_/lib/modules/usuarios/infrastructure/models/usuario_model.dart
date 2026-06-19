import '../../domain/entities/usuario.dart';

class UsuarioModel extends Usuario {
  const UsuarioModel({
    required super.id, required super.nombre, required super.apellido,
    required super.correo, required super.telefono, required super.role,
    required super.estadoCuenta, super.calificacionPromedio,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> j) => UsuarioModel(
    id: j['id'].toString(), nombre: j['nombre'] ?? '', apellido: j['apellido'] ?? '',
    correo: j['correo'] ?? '', telefono: j['telefono'] ?? '',
    role: j['role'] ?? 'passenger', estadoCuenta: j['estado_cuenta'] ?? 'activo',
    calificacionPromedio: (j['calificacion_promedio'] ?? 0).toDouble(),
  );
}
