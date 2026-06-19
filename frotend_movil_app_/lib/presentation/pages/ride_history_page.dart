import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../modules/viajes/application/bloc/viaje_bloc.dart';
import '../../modules/viajes/domain/entities/viaje.dart';
import '../../modules/calificaciones/application/bloc/calificacion_bloc.dart';
import '../../auth/application/bloc/auth_bloc.dart';

class RideHistoryPage extends StatefulWidget {
  const RideHistoryPage({super.key});
  @override
  State<RideHistoryPage> createState() => _RideHistoryPageState();
}

class _RideHistoryPageState extends State<RideHistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<ViajeBloc>().add(ViajeCargarMisViajes());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ViajeBloc, ViajeState>(
      builder: (context, state) {
        if (state is ViajeLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.amber));
        }
        if (state is ViajeListLoaded && state.viajes.isNotEmpty) {
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: state.viajes.length,
            itemBuilder: (context, i) => _ViajeHistorialCard(viaje: state.viajes[i]),
          );
        }
        return const Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.history, color: Colors.white24, size: 60),
            SizedBox(height: 12),
            Text('No tienes viajes aún', style: TextStyle(color: Colors.white54)),
          ]),
        );
      },
    );
  }
}

class _ViajeHistorialCard extends StatelessWidget {
  final Viaje viaje;
  const _ViajeHistorialCard({required this.viaje});

  Color get _statusColor {
    if (viaje.isFinalizado) return Colors.green;
    if (viaje.isCancelado)  return Colors.red;
    if (viaje.isEnCurso)    return Colors.blue;
    if (viaje.isAceptado)   return Colors.orange;
    return Colors.grey;
  }

  String get _statusLabel {
    if (viaje.isFinalizado) return 'Finalizado';
    if (viaje.isCancelado)  return 'Cancelado';
    if (viaje.isEnCurso)    return 'En curso';
    if (viaje.isAceptado)   return 'Aceptado';
    return 'Solicitado';
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      color: const Color(0xFF16213E),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header: fecha + estado
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(fmt.format(viaje.fechaSolicitud),
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _statusColor),
              ),
              child: Text(_statusLabel, style: TextStyle(color: _statusColor, fontSize: 12)),
            ),
          ]),
          const SizedBox(height: 10),

          // Ruta
          _row(Icons.my_location,
              viaje.direccionOrigen.isEmpty ? 'Origen' : viaje.direccionOrigen,
              Colors.green),
          const SizedBox(height: 6),
          _row(Icons.location_on,
              viaje.direccionDestino.isEmpty ? 'Destino' : viaje.direccionDestino,
              Colors.red),

          // Info de viaje finalizado
          if (viaje.isFinalizado) ...[
            const Divider(color: Colors.white12, height: 20),

            // Métricas
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _chip('${viaje.distanciaKm.toStringAsFixed(1)} km', Icons.straighten),
              _chip('${viaje.duracionMinutos.toStringAsFixed(0)} min', Icons.timer),
              _chip('\$${viaje.tarifaTotal.toStringAsFixed(2)}', Icons.attach_money),
            ]),

            // Info del conductor (si está disponible)
            if ((viaje.conductorNombreCompleto ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Conductor',
                        style: TextStyle(color: Colors.white38, fontSize: 11,
                            fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                    const SizedBox(height: 8),
                    Row(children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFF0F3460),
                        child: Icon(Icons.person, color: Colors.white70, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              viaje.conductorNombreCompleto!,
                              style: const TextStyle(color: Colors.white,
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            if (viaje.conductorTelefono != null)
                              Text(
                                viaje.conductorTelefono!,
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      if (viaje.conductorCalificacion != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.star, color: Colors.amber, size: 13),
                            const SizedBox(width: 3),
                            Text(
                              viaje.conductorCalificacion!.toStringAsFixed(1),
                              style: const TextStyle(color: Colors.amber,
                                  fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ]),
                        ),
                    ]),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),
            // Botón calificar
            BlocBuilder<CalificacionBloc, CalificacionState>(
              builder: (context, calState) {
                if (calState is CalificacionEnviada) return const SizedBox.shrink();
                return OutlinedButton.icon(
                  onPressed: () => _mostrarDialogoCalificar(context),
                  icon: const Icon(Icons.star_outline, color: Colors.amber),
                  label: const Text('Calificar conductor',
                      style: TextStyle(color: Colors.amber)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.amber),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
            ),
          ],
        ]),
      ),
    );
  }

  void _mostrarDialogoCalificar(BuildContext context) {
    int puntuacion = 5;
    final comentarioCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF16213E),
          title: const Text('Calificar conductor',
              style: TextStyle(color: Colors.white)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) => IconButton(
                icon: Icon(
                  i < puntuacion ? Icons.star : Icons.star_border,
                  color: Colors.amber, size: 32,
                ),
                onPressed: () => setS(() => puntuacion = i + 1),
              )),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: comentarioCtrl,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Comentario (opcional)',
                hintStyle: TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () {
                final authState = context.read<AuthBloc>().state;
                if (authState is AuthAuthenticated) {
                  context.read<CalificacionBloc>().add(CalificacionEnviar(
                    viajeId: viaje.id,
                    usuarioId: authState.user.id,
                    puntuacion: puntuacion.toDouble(),
                    comentario: comentarioCtrl.text,
                  ));
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber, foregroundColor: Colors.black),
              child: const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text, Color color) => Row(children: [
    Icon(icon, color: color, size: 15),
    const SizedBox(width: 6),
    Expanded(
        child: Text(text,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
            overflow: TextOverflow.ellipsis)),
  ]);

  Widget _chip(String text, IconData icon) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.white54, size: 14),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ]);
}
