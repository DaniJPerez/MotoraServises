import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// Ruta calculada entre dos puntos: trazado, distancia y duración estimada.
class RouteInfo {
  final List<LatLng> points;
  final double distanceKm;
  final double durationMin;

  const RouteInfo({
    required this.points,
    required this.distanceKm,
    required this.durationMin,
  });
}

/// Calcula rutas sobre la red vial usando el servidor público de OSRM
/// (mismo ecosistema OpenStreetMap que los tiles del mapa).
class RouteService {
  static const String _osrmBase = 'https://router.project-osrm.org';

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
  ));

  /// Obtiene la ruta en moto/carro entre [origen] y [destino].
  /// Si OSRM no responde, devuelve una línea recta como respaldo
  /// con distancia haversine y ETA a 30 km/h promedio urbano.
  Future<RouteInfo> obtenerRuta(LatLng origen, LatLng destino) async {
    try {
      final url = '$_osrmBase/route/v1/driving/'
          '${origen.longitude},${origen.latitude};'
          '${destino.longitude},${destino.latitude}';
      final r = await _dio.get(url, queryParameters: {
        'overview': 'full',
        'geometries': 'geojson',
      });

      final route = r.data['routes'][0];
      final coords = route['geometry']['coordinates'] as List;
      final points = coords
          .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
          .toList();

      return RouteInfo(
        points: points,
        distanceKm: (route['distance'] as num).toDouble() / 1000,
        durationMin: (route['duration'] as num).toDouble() / 60,
      );
    } catch (_) {
      final distanciaKm =
          const Distance().as(LengthUnit.Kilometer, origen, destino);
      return RouteInfo(
        points: [origen, destino],
        distanceKm: distanciaKm,
        durationMin: distanciaKm / 30 * 60,
      );
    }
  }
}
