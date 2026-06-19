import '../../domain/entities/calificacion.dart';

class CalificacionModel extends Calificacion {
  const CalificacionModel({
    required super.id, required super.idViaje, required super.idUsuario,
    required super.idConductor, required super.puntuacion,
    super.comentario, super.fecha,
  });

  factory CalificacionModel.fromJson(Map<String, dynamic> j) => CalificacionModel(
    id: j['id'].toString(),
    idViaje: (j['viaje_id'] ?? j['viaje'] ?? '').toString(),
    idUsuario: (j['usuario_id'] ?? j['usuario'] ?? '').toString(),
    idConductor: (j['conductor_id'] ?? j['conductor'] ?? '').toString(),
    puntuacion: (j['puntuacion'] ?? 5).toDouble(),
    comentario: j['comentario'] ?? '',
    fecha: j['fecha'] != null ? DateTime.parse(j['fecha']) : null,
  );
}
