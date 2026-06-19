import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/viaje_model.dart';

abstract class ViajeApiDatasource {
  Future<Map<String, dynamic>> solicitarViaje(Map<String, dynamic> data);
  Future<Map<String, dynamic>> aceptarViaje(String id);
  Future<Map<String, dynamic>> iniciarViaje(String id);
  Future<Map<String, dynamic>> completarViaje(String id, Map<String, dynamic> data);
  Future<Map<String, dynamic>> cancelarViaje(String id);
  Future<List<dynamic>> getMisViajes({String? estado});
  Future<List<dynamic>> getViajesDisponibles();
  Future<Map<String, dynamic>> getViajeById(String id);
}

class ViajeApiDatasourceImpl implements ViajeApiDatasource {
  final ApiClient _client;
  ViajeApiDatasourceImpl(this._client);

  @override
  Future<Map<String, dynamic>> solicitarViaje(Map<String, dynamic> data) async {
    final r = await _client.dio.post(ApiConstants.viajes, data: data);
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> aceptarViaje(String id) async {
    final url = ApiConstants.aceptarViaje.replaceAll('{id}', id);
    final r = await _client.dio.post(url);
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> iniciarViaje(String id) async {
    final url = ApiConstants.iniciarViaje.replaceAll('{id}', id);
    final r = await _client.dio.post(url);
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> completarViaje(String id, Map<String, dynamic> data) async {
    final url = ApiConstants.completarViaje.replaceAll('{id}', id);
    final r = await _client.dio.post(url, data: data);
    return r.data['data'];
  }

  @override
  Future<Map<String, dynamic>> cancelarViaje(String id) async {
    final url = ApiConstants.cancelarViaje.replaceAll('{id}', id);
    final r = await _client.dio.post(url);
    return r.data['data'];
  }

  @override
  Future<List<dynamic>> getMisViajes({String? estado}) async {
    final r = await _client.dio.get(
      ApiConstants.misViajes,
      queryParameters: estado != null ? {'estado': estado} : null,
    );
    return r.data['results'] ?? r.data;
  }

  @override
  Future<List<dynamic>> getViajesDisponibles() async {
    final r = await _client.dio.get(ApiConstants.viajesDisponibles);
    return r.data['results'] ?? r.data;
  }

  @override
  Future<Map<String, dynamic>> getViajeById(String id) async {
    final r = await _client.dio.get('${ApiConstants.viajes}$id/');
    return r.data['data'];
  }
}
