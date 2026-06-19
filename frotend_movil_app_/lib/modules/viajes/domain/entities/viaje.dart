import 'package:equatable/equatable.dart';

class Viaje extends Equatable {
  final String id;
  final String idUsuario;
  final String? idConductor;
  final String estado;
  final double origenLat;
  final double origenLng;
  final double destinoLat;
  final double destinoLng;
  final String direccionOrigen;
  final String direccionDestino;
  final double distanciaKm;
  final double duracionMinutos;
  final double tarifaBase;
  final double tarifaTotal;
  final String metodoPago;
  final DateTime fechaSolicitud;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  // Datos del conductor (presentes en el historial una vez finalizado el viaje)
  final String? conductorNombre;
  final String? conductorApellido;
  final String? conductorTelefono;
  final double? conductorCalificacion;

  const Viaje({
    required this.id,
    required this.idUsuario,
    this.idConductor,
    required this.estado,
    required this.origenLat,
    required this.origenLng,
    required this.destinoLat,
    required this.destinoLng,
    this.direccionOrigen = '',
    this.direccionDestino = '',
    this.distanciaKm = 0,
    this.duracionMinutos = 0,
    this.tarifaBase = 0,
    this.tarifaTotal = 0,
    this.metodoPago = 'efectivo',
    required this.fechaSolicitud,
    this.fechaInicio,
    this.fechaFin,
    this.conductorNombre,
    this.conductorApellido,
    this.conductorTelefono,
    this.conductorCalificacion,
  });

  bool get isSolicitado  => estado == 'solicitado';
  bool get isAceptado    => estado == 'aceptado';
  bool get isEnCurso     => estado == 'en_curso';
  bool get isFinalizado  => estado == 'finalizado';
  bool get isCancelado   => estado == 'cancelado';
  bool get isActive      => isSolicitado || isAceptado || isEnCurso;

  String? get conductorNombreCompleto {
    if (conductorNombre == null && conductorApellido == null) return null;
    return '${conductorNombre ?? ''} ${conductorApellido ?? ''}'.trim();
  }

  @override
  List<Object?> get props => [id, estado];
}

class SolicitarViajeParams {
  final double origenLat;
  final double origenLng;
  final double destinoLat;
  final double destinoLng;
  final String direccionOrigen;
  final String direccionDestino;
  final String metodoPago;

  SolicitarViajeParams({
    required this.origenLat,
    required this.origenLng,
    required this.destinoLat,
    required this.destinoLng,
    this.direccionOrigen = '',
    this.direccionDestino = '',
    this.metodoPago = 'efectivo',
  });
}
