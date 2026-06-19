import '../../domain/entities/conductor.dart';

class VehiculoModel extends Vehiculo {
  const VehiculoModel({
    required super.id,
    required super.marca,
    required super.modelo,
    required super.anio,
    required super.placa,
    required super.color,
    required super.tipoVehiculo,
    required super.estado,
  });

  factory VehiculoModel.fromJson(Map<String, dynamic> json) => VehiculoModel(
        id: json['id'].toString(),
        marca: json['marca'] ?? '',
        modelo: json['modelo'] ?? '',
        anio: json['anio'] ?? 0,
        placa: json['placa'] ?? '',
        color: json['color'] ?? '',
        tipoVehiculo: json['tipo_vehiculo'] ?? 'sedan',
        estado: json['estado'] ?? 'activo',
      );
}

class ConductorModel extends Conductor {
  const ConductorModel({
    required super.id,
    required super.userId,
    required super.numeroLicencia,
    required super.fechaVencimientoLicencia,
    required super.estado,
    required super.disponible,
    super.ubicacionLat,
    super.ubicacionLng,
    super.calificacionPromedio,
    super.vehiculo,
  });

  factory ConductorModel.fromJson(Map<String, dynamic> json) => ConductorModel(
        id: json['id'].toString(),
        userId: json['user_id']?.toString() ?? json['user']?['id']?.toString() ?? '',
        numeroLicencia: json['numero_licencia'] ?? '',
        fechaVencimientoLicencia: json['fecha_vencimiento_licencia'] ?? '',
        estado: json['estado'] ?? 'pendiente_aprobacion',
        disponible: json['disponible'] ?? false,
        ubicacionLat: json['ubicacion_actual_lat'] != null
            ? (json['ubicacion_actual_lat'] as num).toDouble()
            : null,
        ubicacionLng: json['ubicacion_actual_lng'] != null
            ? (json['ubicacion_actual_lng'] as num).toDouble()
            : null,
        calificacionPromedio: (json['calificacion_promedio'] ?? 0).toDouble(),
        vehiculo: json['vehiculo'] != null
            ? VehiculoModel.fromJson(json['vehiculo'])
            : null,
      );
}
