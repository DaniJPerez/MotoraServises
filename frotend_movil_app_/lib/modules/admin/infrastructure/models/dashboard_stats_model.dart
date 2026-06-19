import '../../domain/entities/dashboard_stats.dart';

class DashboardStatsModel extends DashboardStats {
  const DashboardStatsModel({
    required int usuariosActivos,
    required int conductoresActivos,
    required int viajesDia,
    required double ingresosDia,
    required int conductoresPendientes,
    required int reportesActivos,
  }) : super(
    usuariosActivos: usuariosActivos,
    conductoresActivos: conductoresActivos,
    viajesDia: viajesDia,
    ingresosDia: ingresosDia,
    conductoresPendientes: conductoresPendientes,
    reportesActivos: reportesActivos,
  );

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      usuariosActivos: (json['usuarios_activos'] ?? 0) as int,
      conductoresActivos: (json['conductores_activos'] ?? 0) as int,
      viajesDia: (json['viajes_dia'] ?? 0) as int,
      ingresosDia: ((json['ingresos_dia'] ?? 0.0) as num).toDouble(),
      conductoresPendientes: (json['conductores_pendientes'] ?? 0) as int,
      reportesActivos: (json['reportes_activos'] ?? 0) as int,
    );
  }
}
