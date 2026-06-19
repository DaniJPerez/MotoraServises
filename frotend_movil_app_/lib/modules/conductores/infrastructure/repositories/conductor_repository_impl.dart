import '../../domain/entities/conductor.dart';
import '../../domain/repositories/conductor_repository.dart';
import '../datasources/conductor_api_datasource.dart';
import '../models/conductor_model.dart';

class ConductorRepositoryImpl implements ConductorRepository {
  final ConductorApiDatasource _ds;
  ConductorRepositoryImpl(this._ds);

  @override
  Future<List<Conductor>> getConductores({String? estado, bool? disponible}) async {
    final list = await _ds.getConductores(estado: estado, disponible: disponible);
    return list.map((e) => ConductorModel.fromJson(e)).toList();
  }

  @override
  Future<Conductor> getMiPerfil() async =>
      ConductorModel.fromJson(await _ds.getMiPerfil());

  @override
  Future<Conductor> getConductorById(String id) async =>
      ConductorModel.fromJson(await _ds.getConductorById(id));

  @override
  Future<Conductor> toggleDisponibilidad(bool disponible) async =>
      ConductorModel.fromJson(await _ds.toggleDisponibilidad(disponible));

  @override
  Future<Conductor> actualizarUbicacion(double lat, double lng) async =>
      ConductorModel.fromJson(await _ds.actualizarUbicacion(lat, lng));

  @override
  Future<Conductor> aprobarConductor(String id) async =>
      ConductorModel.fromJson(await _ds.aprobarConductor(id));

  @override
  Future<Map<String, dynamic>> getGanancias() => _ds.getGanancias();
}
