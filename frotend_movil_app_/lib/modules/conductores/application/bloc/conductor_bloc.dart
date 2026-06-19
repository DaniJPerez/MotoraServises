import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/conductor.dart';
import '../../domain/repositories/conductor_repository.dart';

// ─── EVENTS ───────────────────────────────────────────────────────────────────
abstract class ConductorEvent extends Equatable {
  @override List<Object?> get props => [];
}
class ConductorCargarPerfil       extends ConductorEvent {}
class ConductorCargarLista        extends ConductorEvent {}
class ConductorToggleDisponible   extends ConductorEvent {
  final bool disponible;
  ConductorToggleDisponible(this.disponible);
}
class ConductorActualizarUbicacion extends ConductorEvent {
  final double lat, lng;
  ConductorActualizarUbicacion(this.lat, this.lng);
}
class ConductorAprobar extends ConductorEvent {
  final String id;
  ConductorAprobar(this.id);
}
class ConductorCargarGanancias extends ConductorEvent {}

// ─── STATES ───────────────────────────────────────────────────────────────────
abstract class ConductorState extends Equatable {
  @override List<Object?> get props => [];
}
class ConductorInitial  extends ConductorState {}
class ConductorLoading  extends ConductorState {}

class ConductorPerfilLoaded extends ConductorState {
  final Conductor conductor;
  ConductorPerfilLoaded(this.conductor);
  @override List<Object?> get props => [conductor];
}

class ConductorListaLoaded extends ConductorState {
  final List<Conductor> conductores;
  ConductorListaLoaded(this.conductores);
  @override List<Object?> get props => [conductores];
}

class ConductorGananciasLoaded extends ConductorState {
  final double totalGanancias;
  final int totalViajes;
  ConductorGananciasLoaded(this.totalGanancias, this.totalViajes);
}

class ConductorError extends ConductorState {
  final String message;
  ConductorError(this.message);
  @override List<Object?> get props => [message];
}

// ─── BLOC ─────────────────────────────────────────────────────────────────────
class ConductorBloc extends Bloc<ConductorEvent, ConductorState> {
  final ConductorRepository _repo;

  ConductorBloc(this._repo) : super(ConductorInitial()) {
    on<ConductorCargarPerfil>(_onCargarPerfil);
    on<ConductorCargarLista>(_onCargarLista);
    on<ConductorToggleDisponible>(_onToggleDisponible);
    on<ConductorActualizarUbicacion>(_onActualizarUbicacion);
    on<ConductorAprobar>(_onAprobar);
    on<ConductorCargarGanancias>(_onCargarGanancias);
  }

  Future<void> _onCargarPerfil(ConductorCargarPerfil e, Emitter<ConductorState> emit) async {
    emit(ConductorLoading());
    try {
      emit(ConductorPerfilLoaded(await _repo.getMiPerfil()));
    } catch (ex) { emit(ConductorError(ex.toString())); }
  }

  Future<void> _onCargarLista(ConductorCargarLista e, Emitter<ConductorState> emit) async {
    emit(ConductorLoading());
    try {
      emit(ConductorListaLoaded(await _repo.getConductores()));
    } catch (ex) { emit(ConductorError(ex.toString())); }
  }

  Future<void> _onToggleDisponible(ConductorToggleDisponible e, Emitter<ConductorState> emit) async {
    try {
      final c = await _repo.toggleDisponibilidad(e.disponible);
      emit(ConductorPerfilLoaded(c));
    } catch (ex) { emit(ConductorError(ex.toString())); }
  }

  Future<void> _onActualizarUbicacion(ConductorActualizarUbicacion e, Emitter<ConductorState> emit) async {
    try {
      await _repo.actualizarUbicacion(e.lat, e.lng);
    } catch (_) {}
  }

  Future<void> _onAprobar(ConductorAprobar e, Emitter<ConductorState> emit) async {
    emit(ConductorLoading());
    try {
      final c = await _repo.aprobarConductor(e.id);
      emit(ConductorPerfilLoaded(c));
    } catch (ex) { emit(ConductorError(ex.toString())); }
  }

  Future<void> _onCargarGanancias(ConductorCargarGanancias e, Emitter<ConductorState> emit) async {
    emit(ConductorLoading());
    try {
      final data = await _repo.getGanancias();
      emit(ConductorGananciasLoaded(
        (data['total_ganancias'] ?? 0).toDouble(),
        data['total_viajes'] ?? 0,
      ));
    } catch (ex) { emit(ConductorError(ex.toString())); }
  }
}
