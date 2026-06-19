import 'package:equatable/equatable.dart';

class Conductor extends Equatable {
  final String id;
  final String userId;
  final String numeroLicencia;
  final String fechaVencimientoLicencia;
  final String estado;
  final bool disponible;
  final double? ubicacionLat;
  final double? ubicacionLng;
  final double calificacionPromedio;
  final Vehiculo? vehiculo;

  const Conductor({
    required this.id,
    required this.userId,
    required this.numeroLicencia,
    required this.fechaVencimientoLicencia,
    required this.estado,
    required this.disponible,
    this.ubicacionLat,
    this.ubicacionLng,
    this.calificacionPromedio = 0.0,
    this.vehiculo,
  });

  bool get isActive    => estado == 'activo';
  bool get isPending   => estado == 'pendiente_aprobacion';
  bool get isSuspended => estado == 'suspendido';

  @override
  List<Object?> get props => [id, estado, disponible];
}

class Vehiculo extends Equatable {
  final String id;
  final String marca;
  final String modelo;
  final int anio;
  final String placa;
  final String color;
  final String tipoVehiculo;
  final String estado;

  const Vehiculo({
    required this.id,
    required this.marca,
    required this.modelo,
    required this.anio,
    required this.placa,
    required this.color,
    required this.tipoVehiculo,
    required this.estado,
  });

  @override
  List<Object?> get props => [id, placa];
}
