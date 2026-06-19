import '../entities/calificacion.dart';

abstract class CalificacionRepository {
  Future<Calificacion> calificarConductor({
    required String viajeId,
    required String usuarioId,
    required double puntuacion,
    String comentario,
  });
  Future<List<Calificacion>> getCalificacionesConductor(String conductorId);
}
