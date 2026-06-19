import '../../domain/entities/usuario.dart';
import '../../domain/repositories/usuario_repository.dart';
import '../datasources/usuario_api_datasource.dart';
import '../models/usuario_model.dart';

class UsuarioRepositoryImpl implements UsuarioRepository {
  final UsuarioApiDatasource _ds;
  UsuarioRepositoryImpl(this._ds);

  @override
  Future<List<Usuario>> getUsuarios() async {
    final list = await _ds.getUsuarios();
    return list.map((e) => UsuarioModel.fromJson(e)).toList();
  }

  @override
  Future<Usuario> getUsuarioById(String id) async =>
      UsuarioModel.fromJson(await _ds.getUsuarioById(id));

  @override
  Future<Usuario> updatePerfil(Map<String, dynamic> data) async =>
      UsuarioModel.fromJson(await _ds.updatePerfil(data));

  @override
  Future<void> enviarQueja({required String asunto, required String descripcion}) =>
      _ds.enviarQueja(asunto: asunto, descripcion: descripcion);

  @override
  Future<List<Map<String, dynamic>>> getMisTickets() => _ds.getMisTickets();
}
