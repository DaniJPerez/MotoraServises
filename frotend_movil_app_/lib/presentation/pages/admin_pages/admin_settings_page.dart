import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_bloc.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_event.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_state.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<AdminBloc>().add(const AdminLoadSettings());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Configuración del Sistema', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),

          const Text('Configuración General', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          BlocBuilder<AdminBloc, AdminState>(
            builder: (context, state) {
              if (state is AdminLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.amber),
                );
              }

              if (state is AdminSettingsLoaded) {
                final settings = state.settings;
                return Column(
                  children: [
                    _SettingTile(
                      title: 'Horario de Operación',
                      value: '${settings['horario_inicio'] ?? '06:00'} - ${settings['horario_fin'] ?? '22:00'}',
                      onTap: () => _showEditDialog(
                        context,
                        'Horario de Operación',
                        settings['horario_inicio'] ?? '06:00',
                        'horario_inicio',
                      ),
                    ),
                    _SettingTile(
                      title: 'Distancia Máxima para Viaje',
                      value: '${settings['distancia_maxima_km'] ?? 50} km',
                      onTap: () => _showEditDialog(
                        context,
                        'Distancia Máxima',
                        settings['distancia_maxima_km'].toString(),
                        'distancia_maxima_km',
                      ),
                    ),
                    _SettingTile(
                      title: 'Tiempo de Espera Máximo',
                      value: '${settings['tiempo_espera_maximo_minutos'] ?? 10} minutos',
                      onTap: () => _showEditDialog(
                        context,
                        'Tiempo de Espera',
                        settings['tiempo_espera_maximo_minutos'].toString(),
                        'tiempo_espera_maximo_minutos',
                      ),
                    ),
                  ],
                );
              }

              if (state is AdminError) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Error: ${state.message}',
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),

          const SizedBox(height: 24),
          const Text('Estado del Sistema', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16213E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aplicación', style: TextStyle(color: Colors.white)),
                    Text('v1.0.0', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Activo', style: TextStyle(color: Colors.green, fontSize: 12)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text('Zona de Peligro', style: TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Mantenimiento del Sistema'),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, String title, String currentValue, String key) {
    final ctrlr = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrlr,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white10,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AdminBloc>().add(
                AdminUpdateSettings({key: ctrlr.text}),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('Guardar', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;

  const _SettingTile({required this.title, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(value, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      trailing: const Icon(Icons.edit, color: Colors.amber, size: 18),
      onTap: onTap,
    );
  }
}
