import '../entities/pago.dart';

abstract class PagoRepository {
  Future<List<Pago>> getMisPagos();
  Future<Pago> getPagoByViaje(String viajeId);
}
