import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/conductor_model.dart';

abstract class ConductorApiDatasource {
  Future<List<dynamic>> getConductores({String? estado, bool? disponible});
  Future<Map<String, dynamic>> getMiPerfil();
  Future<Map<String, dynamic>> getConductorById(String id);
  Future<Map<String, dynamic>> toggleDisponibilidad(bool disponible);
  Future<Map<String, dynamic>> actualizarUbicacion(double lat, double lng);
  Future<Map<String, dynamic>> aprobarConductor(String id);
  Future<Map<String, dynamic>> getGanancias();
}

class ConductorApiDatasourceImpl implements ConductorApiDatasource {
  final ApiClient _client;
  ConductorApiDatasourceImpl(this._client);

  @override
  Future<List<dynamic>> getConductores({String? estado, bool? disponible}) async {
    final r = await _client.dio.get(ApiConstants.conductores, queryParameters: {
      if (estado != null) 'estado': estado,
      if (disponible != null) 'disponible': disponible,
    });
    return r.data['results'] ?? r.data;
  }

  @override
  Future<Map<String, dynamic>> getMiPerfil() async {
    final r = await _client.dio.get(ApiConstants.miPerfil);
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> getConductorById(String id) async {
    final r = await _client.dio.get('${ApiConstants.conductores}$id/');
    return r.data['data'] ?? r.data;
  }

  @override
  Future<Map<String, dynamic>> toggleDisponibilidad(bool disponible) async {
    final r = await _client.dio.post(
      ApiConstants.disponibilidad,
      data: {'disponible': disponible},
    );
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> actualizarUbicacion(double lat, double lng) async {
    final r = await _client.dio.post(
      ApiConstants.ubicacion,
      data: {'lat': lat, 'lng': lng},
    );
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> aprobarConductor(String id) async {
    final url = ApiConstants.aprobarConductor.replaceAll('{id}', id);
    final r = await _client.dio.post(url, data: {'action': 'approve'});
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> getGanancias() async {
    final r = await _client.dio.get(ApiConstants.ganancias);
    return r.data['data'];
  }
}
