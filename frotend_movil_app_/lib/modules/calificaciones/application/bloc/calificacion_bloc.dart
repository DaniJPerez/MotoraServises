import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/calificacion.dart';
import '../../domain/repositories/calificacion_repository.dart';

abstract class CalificacionEvent extends Equatable {
  @override List<Object?> get props => [];
}
class CalificacionEnviar extends CalificacionEvent {
  final String viajeId, usuarioId;
  final double puntuacion;
  final String comentario;
  CalificacionEnviar({
    required this.viajeId, required this.usuarioId,
    required this.puntuacion, this.comentario = '',
  });
}
class CalificacionCargarConductor extends CalificacionEvent {
  final String conductorId;
  CalificacionCargarConductor(this.conductorId);
}

abstract class CalificacionState extends Equatable {
  @override List<Object?> get props => [];
}
class CalificacionInitial   extends CalificacionState {}
class CalificacionLoading   extends CalificacionState {}
class CalificacionEnviada   extends CalificacionState {
  final Calificacion calificacion;
  CalificacionEnviada(this.calificacion);
}
class CalificacionListLoaded extends CalificacionState {
  final List<Calificacion> calificaciones;
  CalificacionListLoaded(this.calificaciones);
}
class CalificacionError extends CalificacionState {
  final String message;
  CalificacionError(this.message);
}

class CalificacionBloc extends Bloc<CalificacionEvent, CalificacionState> {
  final CalificacionRepository _repo;
  CalificacionBloc(this._repo) : super(CalificacionInitial()) {
    on<CalificacionEnviar>((e, emit) async {
      emit(CalificacionLoading());
      try {
        final c = await _repo.calificarConductor(
          viajeId: e.viajeId, usuarioId: e.usuarioId,
          puntuacion: e.puntuacion, comentario: e.comentario,
        );
        emit(CalificacionEnviada(c));
      } catch (ex) { emit(CalificacionError(ex.toString())); }
    });
    on<CalificacionCargarConductor>((e, emit) async {
      emit(CalificacionLoading());
      try {
        final list = await _repo.getCalificacionesConductor(e.conductorId);
        emit(CalificacionListLoaded(list));
      } catch (ex) { emit(CalificacionError(ex.toString())); }
    });
  }
}
