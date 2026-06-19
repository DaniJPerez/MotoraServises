import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/viaje.dart';
import '../../domain/repositories/viaje_repository.dart';

// ─── EVENTS ───────────────────────────────────────────────────────────────────
abstract class ViajeEvent extends Equatable {
  @override List<Object?> get props => [];
}

class ViajeCargarMisViajes extends ViajeEvent {
  final String? estado;
  ViajeCargarMisViajes({this.estado});
}

class ViajeCargarDisponibles extends ViajeEvent {}

class ViajeSolicitar extends ViajeEvent {
  final SolicitarViajeParams params;
  final String usuarioId;
  ViajeSolicitar(this.params, this.usuarioId);
  @override List<Object?> get props => [usuarioId];
}

class ViajeAceptar extends ViajeEvent {
  final String viajeId;
  final String conductorId;
  ViajeAceptar(this.viajeId, this.conductorId);
  @override List<Object?> get props => [viajeId];
}

class ViajeIniciar extends ViajeEvent {
  final String viajeId;
  final String conductorId;
  ViajeIniciar(this.viajeId, this.conductorId);
}

class ViajeCompletar extends ViajeEvent {
  final String viajeId;
  final String conductorId;
  final double distanciaKm;
  final double duracionMinutos;
  ViajeCompletar(this.viajeId, this.conductorId, this.distanciaKm, this.duracionMinutos);
}

class ViajeCancelar extends ViajeEvent {
  final String viajeId;
  final String userId;
  ViajeCancelar(this.viajeId, this.userId);
}

// ─── STATES ───────────────────────────────────────────────────────────────────
abstract class ViajeState extends Equatable {
  @override List<Object?> get props => [];
}

class ViajeInitial extends ViajeState {}
class ViajeLoading extends ViajeState {}

class ViajeListLoaded extends ViajeState {
  final List<Viaje> viajes;
  ViajeListLoaded(this.viajes);
  @override List<Object?> get props => [viajes];
}

class ViajeActivo extends ViajeState {
  final Viaje viaje;
  ViajeActivo(this.viaje);
  @override List<Object?> get props => [viaje];
}

class ViajeError extends ViajeState {
  final String message;
  ViajeError(this.message);
  @override List<Object?> get props => [message];
}

// ─── BLOC ─────────────────────────────────────────────────────────────────────
class ViajeBloc extends Bloc<ViajeEvent, ViajeState> {
  final ViajeRepository _repository;

  ViajeBloc(this._repository) : super(ViajeInitial()) {
    on<ViajeCargarMisViajes>(_onCargarMisViajes);
    on<ViajeCargarDisponibles>(_onCargarDisponibles);
    on<ViajeSolicitar>(_onSolicitar);
    on<ViajeAceptar>(_onAceptar);
    on<ViajeIniciar>(_onIniciar);
    on<ViajeCompletar>(_onCompletar);
    on<ViajeCancelar>(_onCancelar);
  }

  Future<void> _onCargarMisViajes(ViajeCargarMisViajes e, Emitter<ViajeState> emit) async {
    emit(ViajeLoading());
    try {
      final viajes = await _repository.getMisViajes(estado: e.estado);
      emit(ViajeListLoaded(viajes));
    } catch (ex) {
      emit(ViajeError(ex.toString()));
    }
  }

  Future<void> _onCargarDisponibles(ViajeCargarDisponibles e, Emitter<ViajeState> emit) async {
    emit(ViajeLoading());
    try {
      final viajes = await _repository.getViajesDisponibles();
      emit(ViajeListLoaded(viajes));
    } catch (ex) {
      emit(ViajeError(ex.toString()));
    }
  }

  Future<void> _onSolicitar(ViajeSolicitar e, Emitter<ViajeState> emit) async {
    emit(ViajeLoading());
    try {
      final viaje = await _repository.solicitarViaje(e.params, e.usuarioId);
      emit(ViajeActivo(viaje));
    } catch (ex) {
      emit(ViajeError(ex.toString()));
    }
  }

  Future<void> _onAceptar(ViajeAceptar e, Emitter<ViajeState> emit) async {
    emit(ViajeLoading());
    try {
      final viaje = await _repository.aceptarViaje(e.viajeId, e.conductorId);
      emit(ViajeActivo(viaje));
    } catch (ex) {
      emit(ViajeError(ex.toString()));
    }
  }

  Future<void> _onIniciar(ViajeIniciar e, Emitter<ViajeState> emit) async {
    emit(ViajeLoading());
    try {
      final viaje = await _repository.iniciarViaje(e.viajeId, e.conductorId);
      emit(ViajeActivo(viaje));
    } catch (ex) {
      emit(ViajeError(ex.toString()));
    }
  }

  Future<void> _onCompletar(ViajeCompletar e, Emitter<ViajeState> emit) async {
    emit(ViajeLoading());
    try {
      final viaje = await _repository.completarViaje(e.viajeId, e.conductorId, e.distanciaKm, e.duracionMinutos);
      emit(ViajeActivo(viaje));
    } catch (ex) {
      emit(ViajeError(ex.toString()));
    }
  }

  Future<void> _onCancelar(ViajeCancelar e, Emitter<ViajeState> emit) async {
    emit(ViajeLoading());
    try {
      final viaje = await _repository.cancelarViaje(e.viajeId, e.userId);
      emit(ViajeActivo(viaje));
    } catch (ex) {
      emit(ViajeError(ex.toString()));
    }
  }
}
