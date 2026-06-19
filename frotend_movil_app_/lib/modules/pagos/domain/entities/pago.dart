import 'package:equatable/equatable.dart';

class Pago extends Equatable {
  final String id;
  final String idViaje;
  final double monto;
  final String metodoPago;
  final String estado;
  final String? referencia;
  final DateTime? fechaPago;

  const Pago({
    required this.id,
    required this.idViaje,
    required this.monto,
    required this.metodoPago,
    required this.estado,
    this.referencia,
    this.fechaPago,
  });

  bool get isPendiente  => estado == 'pendiente';
  bool get isCompletado => estado == 'completado';
  bool get isFallido    => estado == 'fallido';

  @override
  List<Object?> get props => [id, estado];
}
