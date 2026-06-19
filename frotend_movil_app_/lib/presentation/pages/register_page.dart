import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../auth/application/bloc/auth_bloc.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../../core/utils/injection_container.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey   = GlobalKey<FormState>();
  final _nombre    = TextEditingController();
  final _apellido  = TextEditingController();
  final _correo    = TextEditingController();
  final _telefono  = TextEditingController();
  final _password  = TextEditingController();
  final _confirm   = TextEditingController();
  bool _loading    = false;
  bool _obscure    = true;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_password.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden'), backgroundColor: Colors.red),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await sl<AuthRepository>().registerPassenger(
        correo: _correo.text.trim(),
        nombre: _nombre.text.trim(),
        apellido: _apellido.text.trim(),
        telefono: _telefono.text.trim(),
        password: _password.text,
        passwordConfirm: _confirm.text,
      );
      if (mounted) {
        context.read<AuthBloc>().add(AuthLoginRequested(
          correo: _correo.text.trim(),
          password: _password.text,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Crear cuenta', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(_nombre, 'Nombre', Icons.person_outline),
                const SizedBox(height: 12),
                _field(_apellido, 'Apellido', Icons.person_outline),
                const SizedBox(height: 12),
                _field(_correo, 'Correo', Icons.email_outlined, type: TextInputType.emailAddress),
                const SizedBox(height: 12),
                _field(_telefono, 'Teléfono', Icons.phone_outlined, type: TextInputType.phone),
                const SizedBox(height: 12),
                _field(_password, 'Contraseña', Icons.lock_outline, obscure: _obscure),
                const SizedBox(height: 12),
                _field(_confirm, 'Confirmar contraseña', Icons.lock_outline, obscure: _obscure),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber, foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : const Text('Registrarse', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('¿Ya tienes cuenta? Inicia sesión', style: TextStyle(color: Colors.amber)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon, {
    TextInputType type = TextInputType.text, bool obscure = false,
  }) {
    return TextFormField(
      controller: c,
      keyboardType: type,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label, labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white54),
        filled: true, fillColor: Colors.white12,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.amber),
        ),
      ),
      validator: (v) => v!.trim().isEmpty ? 'Campo requerido' : null,
    );
  }
}
