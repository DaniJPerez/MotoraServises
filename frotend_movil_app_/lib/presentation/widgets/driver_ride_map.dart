import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../auth/application/bloc/auth_bloc.dart';
import '../../core/services/route_service.dart';
import '../../modules/viajes/application/bloc/viaje_bloc.dart';
import '../../modules/viajes/domain/entities/viaje.dart';

/// Panel de recorrido del conductor.
///
/// - Estado `aceptado`: traza la ruta desde la posición del conductor hasta el
///   punto de encuentro con el pasajero. Al entrar en la geocerca de 10 m se
///   notifica la llegada al punto de encuentro.
/// - Estado `en_curso`: traza la ruta hasta el destino y acumula la distancia
///   real recorrida. Al entrar en la geocerca de 10 m del destino el servicio
///   se finaliza automáticamente con la distancia y duración reales.
class DriverRideMap extends StatefulWidget {
  final Viaje viaje;
  const DriverRideMap({required this.viaje, super.key});

  @override
  State<DriverRideMap> createState() => _DriverRideMapState();
}

class _DriverRideMapState extends State<DriverRideMap> {
  static const double _geocercaMetros = 10.0;
  static const double _umbralRecalculoRuta = 30.0; // metros

  final MapController _mapController = MapController();
  final RouteService _routeService = RouteService();
  final Distance _distance = const Distance();

  StreamSubscription<Position>? _posSub;
  LatLng? _posConductor;
  LatLng? _posAnterior;
  RouteInfo? _ruta;
  LatLng? _rutaCalculadaDesde;
  bool _calculandoRuta = false;

  double _distanciaRecorridaKm = 0;
  DateTime? _inicioRecorrido;
  bool _enPuntoEncuentro = false;
  bool _finalizando = false;

  bool get _esRecogida => widget.viaje.isAceptado;

  LatLng get _objetivo => _esRecogida
      ? LatLng(widget.viaje.origenLat, widget.viaje.origenLng)
      : LatLng(widget.viaje.destinoLat, widget.viaje.destinoLng);

  @override
  void initState() {
    super.initState();
    if (widget.viaje.isEnCurso) {
      _inicioRecorrido = widget.viaje.fechaInicio ?? DateTime.now();
    }
    _iniciarTracking();
  }

  @override
  void didUpdateWidget(DriverRideMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // El pasajero fue recogido: cambia el objetivo de la ruta al destino.
    if (oldWidget.viaje.estado != widget.viaje.estado) {
      _ruta = null;
      _rutaCalculadaDesde = null;
      _enPuntoEncuentro = false;
      if (widget.viaje.isEnCurso) {
        _inicioRecorrido = widget.viaje.fechaInicio ?? DateTime.now();
        _distanciaRecorridaKm = 0;
        _posAnterior = _posConductor;
      }
      if (_posConductor != null) _actualizarRuta(_posConductor!);
    }
  }

  Future<void> _iniciarTracking() async {
    final permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }

    try {
      final inicial = await Geolocator.getCurrentPosition();
      _onPosicion(inicial);
    } catch (_) {}

    _posSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen(_onPosicion, onError: (_) {});
  }

  void _onPosicion(Position p) {
    if (!mounted) return;
    final pos = LatLng(p.latitude, p.longitude);

    // Acumular distancia real recorrida durante el servicio.
    if (widget.viaje.isEnCurso && _posAnterior != null) {
      _distanciaRecorridaKm +=
          _distance.as(LengthUnit.Kilometer, _posAnterior!, pos);
    }
    _posAnterior = pos;

    setState(() => _posConductor = pos);
    _mapController.move(pos, _mapController.camera.zoom);

    _actualizarRuta(pos);
    _evaluarGeocerca(pos);
  }

  Future<void> _actualizarRuta(LatLng pos) async {
    if (_calculandoRuta) return;
    final desde = _rutaCalculadaDesde;
    final necesitaRuta = _ruta == null ||
        desde == null ||
        _distance.as(LengthUnit.Meter, desde, pos) > _umbralRecalculoRuta;
    if (!necesitaRuta) return;

    _calculandoRuta = true;
    final ruta = await _routeService.obtenerRuta(pos, _objetivo);
    _calculandoRuta = false;
    if (!mounted) return;
    setState(() {
      _ruta = ruta;
      _rutaCalculadaDesde = pos;
    });
  }

  void _evaluarGeocerca(LatLng pos) {
    final metrosAlObjetivo = _distance.as(LengthUnit.Meter, pos, _objetivo);
    if (metrosAlObjetivo > _geocercaMetros) return;

    if (_esRecogida && !_enPuntoEncuentro) {
      // Geocerca del punto de encuentro: el conductor llegó al pasajero.
      setState(() => _enPuntoEncuentro = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Llegaste al punto de encuentro. El pasajero fue notificado.'),
        backgroundColor: Colors.green,
      ));
    } else if (widget.viaje.isEnCurso && !_finalizando) {
      // Geocerca del destino: el servicio se finaliza automáticamente.
      _finalizarServicio();
    }
  }

  void _finalizarServicio() {
    _finalizando = true;
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;

    final duracionMin = _inicioRecorrido == null
        ? widget.viaje.duracionMinutos
        : DateTime.now().difference(_inicioRecorrido!).inSeconds / 60.0;
    // Si el GPS no acumuló recorrido (p. ej. señal débil), usar la ruta estimada.
    final distanciaKm = _distanciaRecorridaKm > 0.05
        ? _distanciaRecorridaKm
        : (_ruta?.distanceKm ?? widget.viaje.distanciaKm);

    context.read<ViajeBloc>().add(ViajeCompletar(
          widget.viaje.id,
          auth.user.driverProfile?.id ?? '',
          double.parse(distanciaKm.toStringAsFixed(2)),
          double.parse(duracionMin.toStringAsFixed(1)),
        ));
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viaje = widget.viaje;
    final origen = LatLng(viaje.origenLat, viaje.origenLng);
    final destino = LatLng(viaje.destinoLat, viaje.destinoLng);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _posConductor ?? origen,
            initialZoom: 15.5,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.app',
            ),
            if (_ruta != null)
              PolylineLayer(polylines: [
                Polyline(
                  points: _ruta!.points,
                  strokeWidth: 5,
                  color: _esRecogida ? Colors.blueAccent : Colors.amber,
                ),
              ]),
            MarkerLayer(markers: [
              Marker(
                point: origen,
                width: 36,
                height: 36,
                child: const Icon(Icons.person_pin_circle,
                    color: Colors.green, size: 36),
              ),
              Marker(
                point: destino,
                width: 36,
                height: 36,
                child:
                    const Icon(Icons.location_on, color: Colors.red, size: 36),
              ),
              if (_posConductor != null)
                Marker(
                  point: _posConductor!,
                  width: 40,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF16213E),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.amber, width: 2),
                    ),
                    child: const Icon(Icons.two_wheeler,
                        color: Colors.amber, size: 24),
                  ),
                ),
            ]),
          ],
        ),
        Positioned(top: 12, left: 12, right: 12, child: _panelRecorrido()),
        Positioned(bottom: 12, left: 12, right: 12, child: _panelAcciones()),
      ],
    );
  }

  /// Panel superior: fase del recorrido, distancia restante y ETA.
  Widget _panelRecorrido() {
    final fase = _esRecogida ? 'Recogiendo pasajero' : 'Hacia el destino';
    final color = _esRecogida ? Colors.blueAccent : Colors.amber;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(_esRecogida ? Icons.hail : Icons.flag, color: color, size: 18),
            const SizedBox(width: 8),
            Text(fase,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 15)),
          ]),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _dato(Icons.straighten,
                  _ruta == null ? '—' : '${_ruta!.distanceKm.toStringAsFixed(1)} km'),
              _dato(Icons.timer,
                  _ruta == null ? '—' : '${_ruta!.durationMin.ceil()} min'),
              if (widget.viaje.isEnCurso)
                _dato(Icons.route,
                    '${_distanciaRecorridaKm.toStringAsFixed(1)} km recorridos'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dato(IconData icon, String texto) => Row(children: [
        Icon(icon, color: Colors.white54, size: 15),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ]);

  /// Panel inferior: dirección objetivo y acción según la fase.
  Widget _panelAcciones() {
    final viaje = widget.viaje;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Icon(_esRecogida ? Icons.person_pin_circle : Icons.location_on,
                color: _esRecogida ? Colors.green : Colors.red, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _esRecogida
                    ? (viaje.direccionOrigen.isEmpty
                        ? 'Punto de encuentro'
                        : viaje.direccionOrigen)
                    : (viaje.direccionDestino.isEmpty
                        ? 'Destino'
                        : viaje.direccionDestino),
                style: const TextStyle(color: Colors.white70),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),
          const SizedBox(height: 12),
          if (_esRecogida) ...[
            if (_enPuntoEncuentro)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Estás en el punto de encuentro',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
            ElevatedButton.icon(
              onPressed: () {
                final auth = context.read<AuthBloc>().state;
                if (auth is AuthAuthenticated) {
                  context.read<ViajeBloc>().add(ViajeIniciar(
                      viaje.id, auth.user.driverProfile?.id ?? ''));
                }
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Iniciar Viaje',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _enPuntoEncuentro ? Colors.green : Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ] else ...[
            const Row(children: [
              Icon(Icons.info_outline, color: Colors.amber, size: 16),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'El servicio finaliza automáticamente al llegar a 10 m del destino',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ]),
            // Respaldo por si el GPS pierde precisión cerca del destino.
            TextButton(
              onPressed: _finalizando ? null : _finalizarServicio,
              child: const Text('Finalizar manualmente',
                  style: TextStyle(color: Colors.white38, fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }
}
