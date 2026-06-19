import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_bloc.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_event.dart';
import 'package:frotend_movil_app_/modules/admin/application/bloc/admin_state.dart';

class AdminReportedAccountsPage extends StatefulWidget {
  const AdminReportedAccountsPage({super.key});

  @override
  State<AdminReportedAccountsPage> createState() => _AdminReportedAccountsPageState();
}

class _AdminReportedAccountsPageState extends State<AdminReportedAccountsPage> {
  @override
  void initState() {
    super.initState();
    context.read<AdminBloc>().add(const AdminLoadReportedAccounts());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cuentas Reportadas', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Gestiona usuarios y conductores reportados', style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<AdminBloc>().add(const AdminLoadReportedAccounts());
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Reportados', style: TextStyle(color: Colors.white)),
                ),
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

              if (state is AdminReportedAccountsLoaded) {
                final accounts = state.accounts;
                if (accounts.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16213E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'No hay cuentas reportadas',
                      style: TextStyle(color: Colors.white54),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: accounts.length,
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    return _ReportedAccountCard(
                      name: account['usuario_id'] ?? account['driver_id'] ?? 'Desconocido',
                      reportCount: account['cantidad_reportes'] ?? 0,
                      reasons: (account['motivos'] as List?)?.cast<String>() ?? [],
                      lastReportDate: account['fecha_primer_reporte'] != null
                          ? DateTime.parse(account['fecha_primer_reporte'])
                          : DateTime.now(),
                      onSuspend: () {
                        _showSuspensionDialog(
                          context,
                          account['usuario_id'] ?? account['driver_id'] ?? '',
                        );
                      },
                    );
                  },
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

  void _showSuspensionDialog(BuildContext context, String accountId) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('Suspender Cuenta', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('¿Deseas suspender esta cuenta?', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            const Text('Motivo de suspensión:', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 8),
            TextField(
              controller: reasonCtrl,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Ingresa el motivo...',
                hintStyle: const TextStyle(color: Colors.white38),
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AdminBloc>().add(
                AdminSuspendReportedAccount(
                  accountId,
                  reasonCtrl.text.isEmpty ? 'Reportes múltiples' : reasonCtrl.text,
                ),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Suspender'),
          ),
        ],
      ),
    );
  }
}

class _ReportedAccountCard extends StatelessWidget {
  final String name;
  final int reportCount;
  final List<String> reasons;
  final DateTime lastReportDate;
  final VoidCallback onSuspend;

  const _ReportedAccountCard({
    required this.name,
    required this.reportCount,
    required this.reasons,
    required this.lastReportDate,
    required this.onSuspend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      '$reportCount reportes',
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Crítico',
                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Motivos de reporte:', style: TextStyle(color: Colors.white54, fontSize: 11)),
          const SizedBox(height: 6),
          ...reasons.map(
            (reason) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.circle, color: Colors.red, size: 6),
                  const SizedBox(width: 8),
                  Text(reason, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Último reporte: ${lastReportDate.day}/${lastReportDate.month}/${lastReportDate.year}',
            style: const TextStyle(color: Colors.white38, fontSize: 10),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSuspend,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Suspender Cuenta'),
            ),
          ),
        ],
      ),
    );
  }
}
