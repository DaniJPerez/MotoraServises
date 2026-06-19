import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../modules/usuarios/application/bloc/usuario_bloc.dart';

class ServicioClientePage extends StatefulWidget {
  const ServicioClientePage({super.key});
  @override
  State<ServicioClientePage> createState() => _ServicioClientePageState();
}

class _ServicioClientePageState extends State<ServicioClientePage> {
  final _formKey    = GlobalKey<FormState>();
  final _asuntoCtrl = TextEditingController();
  final _descCtrl   = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<UsuarioBloc>().add(UsuarioCargarMisTickets());
  }

  @override
  void dispose() {
    _asuntoCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;
    context.read<UsuarioBloc>().add(UsuarioEnviarQueja(
      asunto: _asuntoCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsuarioBloc, UsuarioState>(
      listener: (context, state) {
        if (state is QuejaEnviada) {
          _asuntoCtrl.clear();
          _descCtrl.clear();
          // Recarga el historial después de enviar
          context.read<UsuarioBloc>().add(UsuarioCargarMisTickets());
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFF16213E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Queja enviada', style: TextStyle(color: Colors.white)),
              ]),
              content: const Text(
                'Tu solicitud fue recibida. Nuestro equipo la revisará a la brevedad.',
                style: TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Entendido', style: TextStyle(color: Colors.amber)),
                ),
              ],
            ),
          );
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // ── Header ─────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16213E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent, color: Colors.amber, size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Soporte técnico',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      SizedBox(height: 2),
                      Text('Describe tu problema y te contactaremos pronto.',
                          style: TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 24),
            const Text('Nueva solicitud',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),

            // ── Formulario ─────────────────────────────────────────────────────
            Form(
              key: _formKey,
              child: Column(children: [
                _buildField(
                  ctrl: _asuntoCtrl,
                  label: 'Asunto',
                  hint: 'Ej: Conductor no llegó, cobro incorrecto…',
                  icon: Icons.subject,
                  maxLength: 200,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'El asunto es requerido';
                    if (v.trim().length < 5) return 'Mínimo 5 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildField(
                  ctrl: _descCtrl,
                  label: 'Descripción',
                  hint: 'Describe con detalle lo ocurrido…',
                  icon: Icons.description,
                  maxLength: 2000,
                  maxLines: 6,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'La descripción es requerida';
                    if (v.trim().length < 10) return 'Mínimo 10 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                BlocBuilder<UsuarioBloc, UsuarioState>(
                  builder: (context, state) {
                    final enviando = state is UsuarioEnviandoQueja;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: enviando ? null : _enviar,
                        icon: enviando
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.black))
                            : const Icon(Icons.send_rounded),
                        label: Text(enviando ? 'Enviando…' : 'Enviar solicitud',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                          disabledBackgroundColor: Colors.amber.withValues(alpha: 0.4),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    );
                  },
                ),
              ]),
            ),

            const SizedBox(height: 32),

            // ── Historial de tickets ───────────────────────────────────────────
            const Text('Mis solicitudes',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),

            BlocBuilder<UsuarioBloc, UsuarioState>(
              builder: (context, state) {
                if (state is UsuarioLoading) {
                  return const Center(
                      child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: Colors.amber),
                  ));
                }
                if (state is MisTicketsCargados) {
                  if (state.tickets.isEmpty) {
                    return _emptyTickets();
                  }
                  return Column(
                    children: state.tickets
                        .map((t) => _TicketCard(ticket: t))
                        .toList(),
                  );
                }
                // Estado inicial o después de enviar (antes del reload)
                return _emptyTickets();
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _emptyTickets() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.inbox_outlined, color: Colors.white24, size: 32),
          SizedBox(width: 12),
          Text('No tienes solicitudes enviadas.',
              style: TextStyle(color: Colors.white38)),
        ]),
      );

  Widget _buildField({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    required IconData icon,
    required int maxLength,
    int maxLines = 1,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLength: maxLength,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
        alignLabelWithHint: maxLines > 1,
        prefixIcon: maxLines > 1
            ? Padding(
                padding: EdgeInsets.only(bottom: (maxLines - 1) * 20.0),
                child: Icon(icon, color: Colors.white38, size: 20))
            : Icon(icon, color: Colors.white38, size: 20),
        filled: true,
        fillColor: Colors.white10,
        counterStyle: const TextStyle(color: Colors.white38),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white12)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.amber)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red)),
      ),
      validator: validator,
    );
  }
}

// ── Tarjeta de ticket ─────────────────────────────────────────────────────────

class _TicketCard extends StatelessWidget {
  final Map<String, dynamic> ticket;
  const _TicketCard({required this.ticket});

  static const _statusColors = {
    'abierto':     Colors.orange,
    'en_revision': Colors.blue,
    'resuelto':    Colors.green,
    'cerrado':     Colors.grey,
  };

  static const _statusLabels = {
    'abierto':     'Abierto',
    'en_revision': 'En revisión',
    'resuelto':    'Resuelto',
    'cerrado':     'Cerrado',
  };

  static const _statusIcons = {
    'abierto':     Icons.pending_outlined,
    'en_revision': Icons.manage_search,
    'resuelto':    Icons.check_circle_outline,
    'cerrado':     Icons.lock_outline,
  };

  @override
  Widget build(BuildContext context) {
    final estado = ticket['estado'] as String? ?? 'abierto';
    final color  = _statusColors[estado] ?? Colors.grey;
    final label  = _statusLabels[estado] ?? estado;
    final icon   = _statusIcons[estado]  ?? Icons.help_outline;

    String fechaStr = '';
    try {
      final raw = ticket['fecha'] as String?;
      if (raw != null) {
        fechaStr = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(raw));
      }
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Text(
              ticket['asunto'] as String? ?? '',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.6)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: color, size: 12),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(color: color, fontSize: 11,
                  fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Text(
          ticket['descripcion'] as String? ?? '',
          style: const TextStyle(color: Colors.white60, fontSize: 13),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (fechaStr.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(fechaStr, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ]),
    );
  }
}
