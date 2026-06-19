import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';

abstract class UsuarioApiDatasource {
  Future<List<dynamic>> getUsuarios();
  Future<Map<String, dynamic>> getUsuarioById(String id);
  Future<Map<String, dynamic>> updatePerfil(Map<String, dynamic> data);
  Future<void> enviarQueja({required String asunto, required String descripcion});
  Future<List<Map<String, dynamic>>> getMisTickets();
}

class UsuarioApiDatasourceImpl implements UsuarioApiDatasource {
  final ApiClient _client;
  UsuarioApiDatasourceImpl(this._client);

  @override
  Future<List<dynamic>> getUsuarios() async {
    final r = await _client.dio.get(ApiConstants.usuarios);
    return r.data['results'] ?? r.data;
  }

  @override
  Future<Map<String, dynamic>> getUsuarioById(String id) async {
    final r = await _client.dio.get('${ApiConstants.usuarios}$id/');
    return r.data['data'] ?? r.data;
  }

  @override
  Future<Map<String, dynamic>> updatePerfil(Map<String, dynamic> data) async {
    final r = await _client.dio.patch(ApiConstants.updateMe, data: data);
    return r.data['data'] ?? r.data;
  }

  @override
  Future<void> enviarQueja({required String asunto, required String descripcion}) async {
    await _client.dio.post(ApiConstants.soporte, data: {
      'asunto': asunto,
      'descripcion': descripcion,
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getMisTickets() async {
    final r = await _client.dio.get(ApiConstants.misTickets);
    final list = r.data['results'] ?? r.data as List;
    return List<Map<String, dynamic>>.from(list);
  }
}
