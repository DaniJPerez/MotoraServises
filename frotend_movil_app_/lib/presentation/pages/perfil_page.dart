import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/application/bloc/auth_bloc.dart';
import '../../modules/usuarios/application/bloc/usuario_bloc.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});
  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidoCtrl;
  late final TextEditingController _telefonoCtrl;
  bool _editando = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthBloc>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;
    _nombreCtrl   = TextEditingController(text: user?.nombre ?? '');
    _apellidoCtrl = TextEditingController(text: user?.apellido ?? '');
    _telefonoCtrl = TextEditingController(text: user?.telefono ?? '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _telefonoCtrl.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    final datos = <String, dynamic>{};
    final auth = context.read<AuthBloc>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;

    if (_nombreCtrl.text.trim() != (user?.nombre ?? '')) {
      datos['nombre'] = _nombreCtrl.text.trim();
    }
    if (_apellidoCtrl.text.trim() != (user?.apellido ?? '')) {
      datos['apellido'] = _apellidoCtrl.text.trim();
    }
    if (_telefonoCtrl.text.trim() != (user?.telefono ?? '')) {
      datos['telefono'] = _telefonoCtrl.text.trim();
    }

    if (datos.isEmpty) {
      setState(() => _editando = false);
      return;
    }
    context.read<UsuarioBloc>().add(UsuarioActualizar(datos));
  }

  @override
  Widget build(BuildContext context) {
    final auth  = context.watch<AuthBloc>().state;
    final user  = auth is AuthAuthenticated ? auth.user : null;

    return BlocListener<UsuarioBloc, UsuarioState>(
      listener: (context, state) {
        if (state is UsuarioActualizado) {
          setState(() => _editando = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Perfil actualizado correctamente'),
            backgroundColor: Colors.green,
          ));
        }
        if (state is UsuarioError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.red,
          ));
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 44,
              backgroundColor: Colors.amber,
              child: Text(
                user != null ? user.nombre.isNotEmpty ? user.nombre[0].toUpperCase() : '?' : '?',
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user?.nombreCompleto ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              user?.correo ?? '',
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 6),
            _CalificacionChip(calificacion: user?.calificacionPromedio ?? 0),
            const SizedBox(height: 28),

            // Formulario
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF16213E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Información personal',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                        if (!_editando)
                          TextButton.icon(
                            onPressed: () => setState(() => _editando = true),
                            icon: const Icon(Icons.edit, color: Colors.amber, size: 16),
                            label: const Text('Editar', style: TextStyle(color: Colors.amber)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _campo('Nombre',   _nombreCtrl,   Icons.person,  _editando,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 12),
                    _campo('Apellido', _apellidoCtrl, Icons.person_outline, _editando,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null),
                    const SizedBox(height: 12),
                    _campo('Teléfono', _telefonoCtrl, Icons.phone, _editando,
                        tipo: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Requerido';
                          if (v.trim().length < 7) return 'Número muy corto';
                          return null;
                        }),
                    const SizedBox(height: 12),
                    // Correo: solo lectura siempre
                    _campoReadOnly('Correo', user?.correo ?? '', Icons.email),
                    if (_editando) ...[
                      const SizedBox(height: 20),
                      BlocBuilder<UsuarioBloc, UsuarioState>(
                        builder: (context, state) {
                          final cargando = state is UsuarioActualizando;
                          return Row(children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: cargando ? null : () {
                                  // Restaurar valores originales
                                  final u = (context.read<AuthBloc>().state as AuthAuthenticated?)?.user;
                                  _nombreCtrl.text   = u?.nombre   ?? '';
                                  _apellidoCtrl.text = u?.apellido ?? '';
                                  _telefonoCtrl.text = u?.telefono ?? '';
                                  setState(() => _editando = false);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white54,
                                  side: const BorderSide(color: Colors.white24),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: cargando ? null : _guardar,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.amber,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: cargando
                                    ? const SizedBox(width: 18, height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                    : const Text('Guardar', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ]);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            // Cerrar sesión
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(String label, TextEditingController ctrl, IconData icon, bool enabled, {
    TextInputType tipo = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      enabled: enabled,
      keyboardType: tipo,
      validator: validator,
      style: TextStyle(color: enabled ? Colors.white : Colors.white70),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        filled: true,
        fillColor: enabled ? Colors.white10 : Colors.white.withValues(alpha: 0.04),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.amber, width: 1),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _campoReadOnly(String label, String value, IconData icon) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
      child: Text(value, style: const TextStyle(color: Colors.white54)),
    );
  }
}

class _CalificacionChip extends StatelessWidget {
  final double calificacion;
  const _CalificacionChip({required this.calificacion});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.star, color: Colors.amber, size: 16),
        const SizedBox(width: 4),
        Text(calificacion.toStringAsFixed(1),
            style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}
