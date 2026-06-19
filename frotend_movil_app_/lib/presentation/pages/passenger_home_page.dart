import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/application/bloc/auth_bloc.dart';
import '../../modules/viajes/application/bloc/viaje_bloc.dart';
import '../../modules/viajes/domain/entities/viaje.dart';
import '../../core/services/gps_service.dart';
import 'destination_picker_page.dart';

class PassengerHomePage extends StatefulWidget {
  const PassengerHomePage({super.key});
  @override
  State<PassengerHomePage> createState() => _PassengerHomePageState();
}

class _PassengerHomePageState extends State<PassengerHomePage> {
  final _origenDescCtrl = TextEditingController();
  final _destinoDescCtrl = TextEditingController();
  final _destinoLatCtrl = TextEditingController();
  final _destinoLngCtrl = TextEditingController();
  String _metodoPago = 'efectivo';
  final _gpsService = GpsService();

  // Coordenadas
  double? _origenLat, _origenLng;
  double? _destinoLat, _destinoLng;
  bool _cargandoOrigen = true;

  @override
  void initState() {
    super.initState();
    context.read<ViajeBloc>().add(ViajeCargarMisViajes());
    _obtenerMiUbicacion();
  }

  Future<void> _obtenerMiUbicacion() async {
    final posicion = await _gpsService.obtenerUbicacion();
    if (posicion != null) {
      setState(() {
        _origenLat = posicion.latitude;
        _origenLng = posicion.longitude;
        _cargandoOrigen = false;
      });
    } else {
      if (mounted) {
        setState(() => _cargandoOrigen = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo obtener tu ubicación'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _abrirSelectorDestino() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationPickerPage(
          initialLat: _origenLat,
          initialLng: _origenLng,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _destinoLatCtrl.text = (result['lat'] as double).toStringAsFixed(4);
        _destinoLngCtrl.text = (result['lng'] as double).toStringAsFixed(4);
        _destinoDescCtrl.text = result['description'] as String;
        _destinoLat = result['lat'] as double;
        _destinoLng = result['lng'] as double;
      });
    }
  }

  /// Devuelve el viaje activo del estado actual del bloc, o null si no hay.
  Viaje? _viajeActivo() {
    final state = context.read<ViajeBloc>().state;
    if (state is ViajeActivo && state.viaje.isActive) return state.viaje;
    if (state is ViajeListLoaded) {
      return state.viajes.where((v) => v.isActive).cast<Viaje?>().firstOrNull;
    }
    return null;
  }

  void _solicitarViaje() {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    // Bloquear si ya hay un viaje activo (evita el 409 del backend).
    final activo = _viajeActivo();
    if (activo != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ya tienes un viaje activo. Cancélalo antes de pedir uno nuevo.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }

    if (_destinoLatCtrl.text.isEmpty || _destinoLngCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un destino en el mapa'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      _destinoLat = double.parse(_destinoLatCtrl.text);
      _destinoLng = double.parse(_destinoLngCtrl.text);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coordenadas de destino inválidas'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_origenLat == null || _origenLng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo obtener tu ubicación'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<ViajeBloc>().add(
      ViajeSolicitar(
        SolicitarViajeParams(
          origenLat: _origenLat!,
          origenLng: _origenLng!,
          destinoLat: _destinoLat!,
          destinoLng: _destinoLng!,
          direccionOrigen: _origenDescCtrl.text.trim(),
          direccionDestino: _destinoDescCtrl.text.trim(),
          metodoPago: _metodoPago,
        ),
        authState.user.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _cargandoOrigen
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.amber),
                SizedBox(height: 16),
                Text('Obteniendo tu ubicación...', style: TextStyle(color: Colors.white54)),
              ],
            ),
          )
        : SingleChildScrollView(
            child: Column(
              children: [
                // Panel de solicitud
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      // Origen (automático)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.green, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.my_location, color: Colors.green, size: 16),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Mi ubicación (Origen)',
                                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_origenLat != null && _origenLng != null)
                              Text(
                                'Lat: ${_origenLat!.toStringAsFixed(4)}, Lng: ${_origenLng!.toStringAsFixed(4)}',
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _origenDescCtrl,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              maxLines: 2,
                              decoration: InputDecoration(
                                hintText: 'Descripción de origen (opcional)',
                                hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                                filled: true,
                                fillColor: Colors.white10,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.all(8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Destino (con mapa)
                      GestureDetector(
                        onTap: _abrirSelectorDestino,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.red, width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.location_on, color: Colors.red, size: 16),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Destino (tap para abrir mapa)',
                                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                  const Icon(Icons.map, color: Colors.red, size: 16),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (_destinoLatCtrl.text.isNotEmpty && _destinoLngCtrl.text.isNotEmpty) ...[
                                Text(
                                  'Lat: ${_destinoLatCtrl.text}, Lng: ${_destinoLngCtrl.text}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                                ),
                                const SizedBox(height: 8),
                              ],
                              TextField(
                                controller: _destinoDescCtrl,
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                                maxLines: 2,
                                decoration: InputDecoration(
                                  hintText: 'Descripción de destino (opcional)',
                                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                                  filled: true,
                                  fillColor: Colors.white10,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.all(8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Método de pago
                      DropdownButtonFormField<String>(
                        initialValue: _metodoPago,
                        dropdownColor: const Color(0xFF16213E),
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDec('Método de pago', Icons.payment, Colors.amber),
                        items: const [
                          DropdownMenuItem(value: 'efectivo', child: Text('Efectivo')),
                          DropdownMenuItem(value: 'tarjeta', child: Text('Tarjeta')),
                          DropdownMenuItem(value: 'billetera_digital', child: Text('Billetera Digital')),
                        ],
                        onChanged: (v) => setState(() => _metodoPago = v!),
                      ),
                      const SizedBox(height: 16),
                      // Botón solicitar
                      BlocConsumer<ViajeBloc, ViajeState>(
                        listener: (context, state) {
                          if (state is ViajeActivo && state.viaje.isSolicitado) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('¡Viaje solicitado! Buscando conductor...'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                          if (state is ViajeError) {
                            // Mensaje amigable cuando el backend rechaza por viaje duplicado.
                            final msg = state.message.contains('409') || state.message.contains('activo')
                                ? 'Ya tienes un viaje activo. Cancélalo antes de pedir uno nuevo.'
                                : state.message;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(msg), backgroundColor: Colors.red),
                            );
                          }
                        },
                        builder: (context, state) {
                          final hayViajeActivo = (state is ViajeActivo && state.viaje.isActive) ||
                              (state is ViajeListLoaded &&
                                  state.viajes.any((v) => v.isActive));
                          final bloqueado = state is ViajeLoading || hayViajeActivo;

                          return SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: bloqueado ? null : _solicitarViaje,
                              icon: Icon(hayViajeActivo ? Icons.lock : Icons.local_taxi),
                              label: state is ViajeLoading
                                  ? const Text('Buscando...')
                                  : hayViajeActivo
                                      ? const Text('Viaje en curso — cancela el actual')
                                      : const Text('Solicitar Viaje'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hayViajeActivo ? Colors.grey : Colors.amber,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Viaje activo
                BlocBuilder<ViajeBloc, ViajeState>(
                  builder: (context, state) {
                    if (state is ViajeActivo && state.viaje.isActive) {
                      return _ViajeActivoCard(viaje: state.viaje);
                    }
                    if (state is ViajeListLoaded && state.viajes.isNotEmpty) {
                      final activo = state.viajes.where((v) => v.isActive).toList();
                      if (activo.isNotEmpty) return _ViajeActivoCard(viaje: activo.first);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
    );
  }

  InputDecoration _inputDec(String label, IconData icon, Color iconColor) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      prefixIcon: Icon(icon, color: iconColor),
      filled: true,
      fillColor: Colors.white10,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    );
  }

  @override
  void dispose() {
    _origenDescCtrl.dispose();
    _destinoDescCtrl.dispose();
    _destinoLatCtrl.dispose();
    _destinoLngCtrl.dispose();
    super.dispose();
  }
}

class _ViajeActivoCard extends StatelessWidget {
  final Viaje viaje;
  const _ViajeActivoCard({required this.viaje});

  Color get _statusColor {
    if (viaje.isSolicitado) return Colors.orange;
    if (viaje.isAceptado) return Colors.blue;
    if (viaje.isEnCurso) return Colors.green;
    return Colors.grey;
  }

  String get _statusText {
    if (viaje.isSolicitado) return 'Buscando conductor...';
    if (viaje.isAceptado) return 'Conductor en camino';
    if (viaje.isEnCurso) return 'En viaje';
    return viaje.estado;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _statusColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.circle, color: _statusColor, size: 12),
            const SizedBox(width: 8),
            Text(_statusText, style: TextStyle(color: _statusColor, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          _infoRow(Icons.my_location, viaje.direccionOrigen.isEmpty ? 'Origen' : viaje.direccionOrigen, Colors.green),
          const SizedBox(height: 6),
          _infoRow(Icons.location_on, viaje.direccionDestino.isEmpty ? 'Destino' : viaje.direccionDestino, Colors.red),
          if (viaje.tarifaTotal > 0) ...[
            const SizedBox(height: 10),
            Text('Total: \$${viaje.tarifaTotal.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
          if (viaje.isSolicitado || viaje.isAceptado) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    context.read<ViajeBloc>().add(ViajeCancelar(viaje.id, authState.user.id));
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Cancelar viaje'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, Color color) => Row(
    children: [
      Icon(icon, color: color, size: 16),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(color: Colors.white70), overflow: TextOverflow.ellipsis)),
    ],
  );
}
