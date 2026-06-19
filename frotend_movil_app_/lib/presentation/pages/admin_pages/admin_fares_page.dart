import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_bloc.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_event.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_state.dart';

class AdminFaresPage extends StatefulWidget {
  const AdminFaresPage({super.key});

  @override
  State<AdminFaresPage> createState() => _AdminFaresPageState();
}

class _AdminFaresPageState extends State<AdminFaresPage> {
  @override
  void initState() {
    super.initState();
    context.read<AdminBloc>().add(const AdminLoadFares());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Gestión de Tarifas', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                icon: const Icon(Icons.add, color: Colors.black),
                label: const Text('Nueva Tarifa', style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          BlocBuilder<AdminBloc, AdminState>(
            builder: (context, state) {
              if (state is AdminLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.amber),
                );
              }

              if (state is AdminFaresLoaded) {
                final fare = state.fare;
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tarifa Actual', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _FareField(label: 'Tarifa Base', value: '\$${fare['tarifa_base'] ?? 0}'),
                      _FareField(label: 'Costo por km', value: '\$${fare['costo_por_km'] ?? 0}'),
                      _FareField(label: 'Costo por minuto', value: '\$${fare['costo_por_minuto'] ?? 0}'),
                      _FareField(label: 'Recargo nocturno', value: '\$${fare['recargo_nocturno'] ?? 0}'),
                      _FareField(label: 'Recargo por tráfico', value: '\$${fare['recargo_trafico'] ?? 0}'),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showEditDialog(context, fare),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                          child: const Text('Editar Tarifas', style: TextStyle(color: Colors.black)),
                        ),
                      ),
                    ],
                  ),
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
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Map<String, dynamic> fare) {
    final baseCtrl = TextEditingController(text: fare['tarifa_base'].toString());
    final kmCtrl = TextEditingController(text: fare['costo_por_km'].toString());
    final minCtrl = TextEditingController(text: fare['costo_por_minuto'].toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('Editar Tarifas', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _EditFareField(label: 'Tarifa Base (\$)', controller: baseCtrl),
              _EditFareField(label: 'Costo por km (\$)', controller: kmCtrl),
              _EditFareField(label: 'Costo por minuto (\$)', controller: minCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final fareData = {
                'tarifa_base': double.tryParse(baseCtrl.text) ?? 0,
                'costo_por_km': double.tryParse(kmCtrl.text) ?? 0,
                'costo_por_minuto': double.tryParse(minCtrl.text) ?? 0,
              };
              context.read<AdminBloc>().add(
                AdminUpdateFare(fare['id'] ?? '', fareData),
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

class _FareField extends StatelessWidget {
  final String label;
  final String value;

  const _FareField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _EditFareField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _EditFareField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white10,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
