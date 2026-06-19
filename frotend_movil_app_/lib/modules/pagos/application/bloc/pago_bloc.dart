import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/pago.dart';
import '../../domain/repositories/pago_repository.dart';

abstract class PagoEvent extends Equatable {
  @override List<Object?> get props => [];
}
class PagoCargarMisPagos extends PagoEvent {}
class PagoCargarPorViaje extends PagoEvent {
  final String viajeId;
  PagoCargarPorViaje(this.viajeId);
}

abstract class PagoState extends Equatable {
  @override List<Object?> get props => [];
}
class PagoInitial extends PagoState {}
class PagoLoading extends PagoState {}
class PagoListLoaded extends PagoState {
  final List<Pago> pagos;
  PagoListLoaded(this.pagos);
  @override List<Object?> get props => [pagos];
}
class PagoDetalleLoaded extends PagoState {
  final Pago pago;
  PagoDetalleLoaded(this.pago);
  @override List<Object?> get props => [pago];
}
class PagoError extends PagoState {
  final String message;
  PagoError(this.message);
  @override List<Object?> get props => [message];
}

class PagoBloc extends Bloc<PagoEvent, PagoState> {
  final PagoRepository _repo;
  PagoBloc(this._repo) : super(PagoInitial()) {
    on<PagoCargarMisPagos>((e, emit) async {
      emit(PagoLoading());
      try { emit(PagoListLoaded(await _repo.getMisPagos())); }
      catch (ex) { emit(PagoError(ex.toString())); }
    });
    on<PagoCargarPorViaje>((e, emit) async {
      emit(PagoLoading());
      try { emit(PagoDetalleLoaded(await _repo.getPagoByViaje(e.viajeId))); }
      catch (ex) { emit(PagoError(ex.toString())); }
    });
  }
}
