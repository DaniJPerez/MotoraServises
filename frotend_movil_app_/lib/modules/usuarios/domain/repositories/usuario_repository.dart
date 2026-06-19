import '../entities/usuario.dart';

abstract class UsuarioRepository {
  Future<List<Usuario>> getUsuarios();
  Future<Usuario> getUsuarioById(String id);
  Future<Usuario> updatePerfil(Map<String, dynamic> data);
  Future<void> enviarQueja({required String asunto, required String descripcion});
  Future<List<Map<String, dynamic>>> getMisTickets();
}
