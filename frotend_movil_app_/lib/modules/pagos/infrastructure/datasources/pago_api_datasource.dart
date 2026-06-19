import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';

abstract class PagoApiDatasource {
  Future<List<dynamic>> getMisPagos();
  Future<Map<String, dynamic>> getPagoByViaje(String viajeId);
}

class PagoApiDatasourceImpl implements PagoApiDatasource {
  final ApiClient _client;
  PagoApiDatasourceImpl(this._client);

  @override
  Future<List<dynamic>> getMisPagos() async {
    final r = await _client.dio.get(ApiConstants.pagos);
    return r.data['results'] ?? r.data;
  }

  @override
  Future<Map<String, dynamic>> getPagoByViaje(String viajeId) async {
    final r = await _client.dio.get(ApiConstants.pagos, queryParameters: {'viaje': viajeId});
    final list = r.data['results'] ?? r.data;
    return list[0];
  }
}
