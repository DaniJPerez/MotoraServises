import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';

abstract class CalificacionApiDatasource {
  Future<Map<String, dynamic>> calificar(Map<String, dynamic> data);
  Future<List<dynamic>> getCalificacionesConductor(String conductorId);
}

class CalificacionApiDatasourceImpl implements CalificacionApiDatasource {
  final ApiClient _client;
  CalificacionApiDatasourceImpl(this._client);

  @override
  Future<Map<String, dynamic>> calificar(Map<String, dynamic> data) async {
    final r = await _client.dio.post(ApiConstants.calificarConductor, data: data);
    return r.data['data'];
  }

  @override
  Future<List<dynamic>> getCalificacionesConductor(String conductorId) async {
    final r = await _client.dio.get(
      ApiConstants.calificaciones,
      queryParameters: {'conductor': conductorId},
    );
    return r.data['results'] ?? r.data;
  }
}
