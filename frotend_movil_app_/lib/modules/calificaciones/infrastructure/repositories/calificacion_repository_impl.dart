import '../../domain/entities/calificacion.dart';
import '../../domain/repositories/calificacion_repository.dart';
import '../datasources/calificacion_api_datasource.dart';
import '../models/calificacion_model.dart';

class CalificacionRepositoryImpl implements CalificacionRepository {
  final CalificacionApiDatasource _ds;
  CalificacionRepositoryImpl(this._ds);

  @override
  Future<Calificacion> calificarConductor({
    required String viajeId, required String usuarioId,
    required double puntuacion, String comentario = '',
  }) async {
    final data = await _ds.calificar({
      'viaje_id': viajeId,
      'usuario_id': usuarioId,
      'puntuacion': puntuacion,
      'comentario': comentario,
    });
    return CalificacionModel.fromJson(data);
  }

  @override
  Future<List<Calificacion>> getCalificacionesConductor(String conductorId) async {
    final list = await _ds.getCalificacionesConductor(conductorId);
    return list.map((e) => CalificacionModel.fromJson(e)).toList();
  }
}
