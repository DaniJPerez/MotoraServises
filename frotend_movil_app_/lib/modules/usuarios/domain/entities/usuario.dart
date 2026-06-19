import 'package:equatable/equatable.dart';

class Usuario extends Equatable {
  final String id;
  final String nombre, apellido, correo, telefono, role, estadoCuenta;
  final double calificacionPromedio;

  const Usuario({
    required this.id, required this.nombre, required this.apellido,
    required this.correo, required this.telefono, required this.role,
    required this.estadoCuenta, this.calificacionPromedio = 0.0,
  });

  bool get isSuspended => estadoCuenta == 'suspendido';
  String get nombreCompleto => '$nombre $apellido';

  @override
  List<Object?> get props => [id, correo];
}
