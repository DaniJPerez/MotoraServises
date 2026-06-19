import '../../domain/entities/viaje.dart';

class ViajeModel extends Viaje {
  const ViajeModel({
    required super.id,
    required super.idUsuario,
    super.idConductor,
    required super.estado,
    required super.origenLat,
    required super.origenLng,
    required super.destinoLat,
    required super.destinoLng,
    super.direccionOrigen,
    super.direccionDestino,
    super.distanciaKm,
    super.duracionMinutos,
    super.tarifaBase,
    super.tarifaTotal,
    super.metodoPago,
    required super.fechaSolicitud,
    super.fechaInicio,
    super.fechaFin,
    super.conductorNombre,
    super.conductorApellido,
    super.conductorTelefono,
    super.conductorCalificacion,
  });

  factory ViajeModel.fromJson(Map<String, dynamic> json) {
    return ViajeModel(
      id: json['id'].toString(),
      idUsuario: (json['usuario_id'] ?? json['id_usuario'] ?? '').toString(),
      idConductor: json['conductor_id']?.toString() ?? json['id_conductor']?.toString(),
      estado: json['estado_viaje'] ?? json['estado'] ?? 'solicitado',
      origenLat: (json['origen_lat'] ?? 0).toDouble(),
      origenLng: (json['origen_lng'] ?? 0).toDouble(),
      destinoLat: (json['destino_lat'] ?? 0).toDouble(),
      destinoLng: (json['destino_lng'] ?? 0).toDouble(),
      direccionOrigen: json['direccion_origen'] ?? '',
      direccionDestino: json['direccion_destino'] ?? '',
      distanciaKm: (json['distancia_km'] ?? 0).toDouble(),
      duracionMinutos: (json['duracion_minutos'] ?? 0).toDouble(),
      tarifaBase: (json['tarifa_base'] ?? 0).toDouble(),
      tarifaTotal: (json['tarifa_total'] ?? 0).toDouble(),
      metodoPago: json['metodo_pago'] ?? 'efectivo',
      fechaSolicitud: DateTime.parse(json['fecha_solicitud']),
      fechaInicio: json['fecha_inicio'] != null ? DateTime.parse(json['fecha_inicio']) : null,
      fechaFin: json['fecha_fin'] != null ? DateTime.parse(json['fecha_fin']) : null,
      conductorNombre: json['conductor_nombre']?.toString(),
      conductorApellido: json['conductor_apellido']?.toString(),
      conductorTelefono: json['conductor_telefono']?.toString(),
      conductorCalificacion: json['conductor_calificacion'] != null
          ? (json['conductor_calificacion'] as num).toDouble()
          : null,
    );
  }
}
