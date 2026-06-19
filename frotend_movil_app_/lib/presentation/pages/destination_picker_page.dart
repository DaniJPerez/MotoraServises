import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/services/gps_service.dart';

class DestinationPickerPage extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;
  const DestinationPickerPage({this.initialLat, this.initialLng, super.key});

  @override
  State<DestinationPickerPage> createState() => _DestinationPickerPageState();
}

class _DestinationPickerPageState extends State<DestinationPickerPage> {
  final MapController _mapController = MapController();
  final TextEditingController _descriptionCtrl = TextEditingController();
  final GpsService _gpsService = GpsService();

  LatLng? selectedLocation;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    // Si hay ubicación inicial, usarla; si no, obtener ubicación actual
    if (widget.initialLat != null && widget.initialLng != null) {
      setState(() {
        selectedLocation = LatLng(widget.initialLat!, widget.initialLng!);
        _isLoading = false;
      });
    } else {
      final position = await _gpsService.obtenerUbicacion();
      if (position != null && mounted) {
        setState(() {
          selectedLocation = LatLng(position.latitude, position.longitude);
          _isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo obtener ubicación, usando Bogotá por defecto')),
          );
          setState(() {
            selectedLocation = const LatLng(4.7110, -74.0721);
            _isLoading = false;
          });
        }
      }
    }
  }

  void _onMapTap(LatLng location) {
    setState(() => selectedLocation = location);
  }

  void _confirmSelection() {
    if (selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una ubicación')),
      );
      return;
    }

    Navigator.pop(context, {
      'lat': selectedLocation!.latitude,
      'lng': selectedLocation!.longitude,
      'description': _descriptionCtrl.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('Seleccionar destino', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            )
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: selectedLocation ?? const LatLng(4.7110, -74.0721),
                    initialZoom: 15,
                    onTap: (tapPosition, point) => _onMapTap(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.app',
                    ),
                    if (selectedLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: selectedLocation!,
                            width: 40,
                            height: 40,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16213E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber, width: 1.5),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (selectedLocation != null) ...[
                          Text(
                            'Lat: ${selectedLocation!.latitude.toStringAsFixed(4)}, Lng: ${selectedLocation!.longitude.toStringAsFixed(4)}',
                            style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: _descriptionCtrl,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Descripción de dirección (opcional)',
                            hintStyle: const TextStyle(color: Colors.white38),
                            filled: true,
                            fillColor: Colors.white10,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _confirmSelection,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Confirmar ubicación'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }
}
