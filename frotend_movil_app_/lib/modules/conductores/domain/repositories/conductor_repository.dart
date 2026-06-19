import '../entities/conductor.dart';

abstract class ConductorRepository {
  Future<List<Conductor>> getConductores({String? estado, bool? disponible});
  Future<Conductor> getMiPerfil();
  Future<Conductor> getConductorById(String id);
  Future<Conductor> toggleDisponibilidad(bool disponible);
  Future<Conductor> actualizarUbicacion(double lat, double lng);
  Future<Conductor> aprobarConductor(String id);
  Future<Map<String, dynamic>> getGanancias();
}
