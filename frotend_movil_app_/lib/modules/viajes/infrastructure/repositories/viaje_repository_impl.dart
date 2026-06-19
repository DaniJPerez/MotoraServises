import '../../domain/entities/viaje.dart';
import '../../domain/repositories/viaje_repository.dart';
import '../datasources/viaje_api_datasource.dart';
import '../models/viaje_model.dart';

class ViajeRepositoryImpl implements ViajeRepository {
  final ViajeApiDatasource _datasource;
  ViajeRepositoryImpl(this._datasource);

  @override
  Future<Viaje> solicitarViaje(SolicitarViajeParams p, String usuarioId) async {
    final data = await _datasource.solicitarViaje({
      'origen_lat': p.origenLat,
      'origen_lng': p.origenLng,
      'destino_lat': p.destinoLat,
      'destino_lng': p.destinoLng,
      'direccion_origen': p.direccionOrigen,
      'direccion_destino': p.direccionDestino,
      'metodo_pago': p.metodoPago,
    });
    return ViajeModel.fromJson(data);
  }

  @override
  Future<Viaje> aceptarViaje(String viajeId, String conductorId) async {
    final data = await _datasource.aceptarViaje(viajeId);
    return ViajeModel.fromJson(data);
  }

  @override
  Future<Viaje> iniciarViaje(String viajeId, String conductorId) async {
    final data = await _datasource.iniciarViaje(viajeId);
    return ViajeModel.fromJson(data);
  }

  @override
  Future<Viaje> completarViaje(String viajeId, String conductorId, double distanciaKm, double duracionMinutos) async {
    final data = await _datasource.completarViaje(viajeId, {
      'distancia_km': distanciaKm,
      'duracion_minutos': duracionMinutos,
    });
    return ViajeModel.fromJson(data);
  }

  @override
  Future<Viaje> cancelarViaje(String viajeId, String userId) async {
    final data = await _datasource.cancelarViaje(viajeId);
    return ViajeModel.fromJson(data);
  }

  @override
  Future<List<Viaje>> getMisViajes({String? estado}) async {
    final list = await _datasource.getMisViajes(estado: estado);
    return list.map((e) => ViajeModel.fromJson(e)).toList();
  }

  @override
  Future<List<Viaje>> getViajesDisponibles() async {
    final list = await _datasource.getViajesDisponibles();
    return list.map((e) => ViajeModel.fromJson(e)).toList();
  }

  @override
  Future<Viaje> getViajeById(String id) async {
    final data = await _datasource.getViajeById(id);
    return ViajeModel.fromJson(data);
  }
}
