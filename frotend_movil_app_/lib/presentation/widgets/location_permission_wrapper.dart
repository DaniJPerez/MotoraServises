import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/services/gps_service.dart';

class LocationPermissionWrapper extends StatefulWidget {
  final Widget child;
  const LocationPermissionWrapper({required this.child, super.key});

  @override
  State<LocationPermissionWrapper> createState() => _LocationPermissionWrapperState();
}

class _LocationPermissionWrapperState extends State<LocationPermissionWrapper> with WidgetsBindingObserver {
  final _gpsService = GpsService();
  bool? _permissionGranted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _solicitarPermisos();
  }

  Future<void> _solicitarPermisos() async {
    try {
      final serviceEnabled = await _gpsService.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _mostrarDialogoGpsApagado();
        return;
      }

      final granted = await _gpsService.solicitarPermisos();
      setState(() => _permissionGranted = granted);

      if (!granted) {
        _mostrarDialogoPermisoRequerido();
      }
    } catch (e) {
      debugPrint('Error solicitando permisos: $e');
    }
  }

  void _mostrarDialogoGpsApagado() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('GPS Desactivado', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Para usar esta app necesitas activar la ubicación en los ajustes de tu dispositivo.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Geolocator.openLocationSettings();
            },
            child: const Text('Activar GPS', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoPermisoRequerido() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('Permiso de Ubicación', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Se requiere permiso de ubicación para poder solicitar viajes.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Geolocator.openAppSettings();
            },
            child: const Text('Abrir Ajustes', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _permissionGranted != true) {
      _solicitarPermisos();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
