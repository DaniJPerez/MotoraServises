import '../../domain/entities/pago.dart';

class PagoModel extends Pago {
  const PagoModel({
    required super.id, required super.idViaje, required super.monto,
    required super.metodoPago, required super.estado,
    super.referencia, super.fechaPago,
  });

  factory PagoModel.fromJson(Map<String, dynamic> j) => PagoModel(
    id: j['id'].toString(),
    idViaje: (j['viaje_id'] ?? j['viaje'] ?? '').toString(),
    monto: (j['monto'] ?? 0).toDouble(),
    metodoPago: j['metodo_pago'] ?? 'efectivo',
    estado: j['estado'] ?? 'pendiente',
    referencia: j['referencia_transaccion'],
    fechaPago: j['fecha_pago'] != null ? DateTime.parse(j['fecha_pago']) : null,
  );
}
