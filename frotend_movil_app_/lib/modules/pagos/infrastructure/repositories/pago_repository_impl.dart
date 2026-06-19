import '../../domain/entities/pago.dart';
import '../../domain/repositories/pago_repository.dart';
import '../datasources/pago_api_datasource.dart';
import '../models/pago_model.dart';

class PagoRepositoryImpl implements PagoRepository {
  final PagoApiDatasource _ds;
  PagoRepositoryImpl(this._ds);

  @override
  Future<List<Pago>> getMisPagos() async {
    final list = await _ds.getMisPagos();
    return list.map((e) => PagoModel.fromJson(e)).toList();
  }

  @override
  Future<Pago> getPagoByViaje(String viajeId) async =>
      PagoModel.fromJson(await _ds.getPagoByViaje(viajeId));
}
