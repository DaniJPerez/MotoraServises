import '../entities/viaje.dart';

abstract class ViajeRepository {
  Future<Viaje> solicitarViaje(SolicitarViajeParams params, String usuarioId);
  Future<Viaje> aceptarViaje(String viajeId, String conductorId);
  Future<Viaje> iniciarViaje(String viajeId, String conductorId);
  Future<Viaje> completarViaje(String viajeId, String conductorId, double distanciaKm, double duracionMinutos);
  Future<Viaje> cancelarViaje(String viajeId, String userId);
  Future<List<Viaje>> getMisViajes({String? estado});
  Future<List<Viaje>> getViajesDisponibles();
  Future<Viaje> getViajeById(String id);
}
