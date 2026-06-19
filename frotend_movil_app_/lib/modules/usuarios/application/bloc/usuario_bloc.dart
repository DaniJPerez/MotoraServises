import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/usuario_repository.dart';

abstract class UsuarioEvent extends Equatable {
  @override List<Object?> get props => [];
}

class UsuarioCargarLista extends UsuarioEvent {}

class UsuarioCargarById extends UsuarioEvent {
  final String id;
  UsuarioCargarById(this.id);
  @override List<Object?> get props => [id];
}

class UsuarioActualizar extends UsuarioEvent {
  final Map<String, dynamic> datos;
  UsuarioActualizar(this.datos);
  @override List<Object?> get props => [datos];
}

class UsuarioEnviarQueja extends UsuarioEvent {
  final String asunto;
  final String descripcion;
  UsuarioEnviarQueja({required this.asunto, required this.descripcion});
  @override List<Object?> get props => [asunto];
}

class UsuarioCargarMisTickets extends UsuarioEvent {}

// ─── States ──────────────────────────────────────────────────────────────────

abstract class UsuarioState extends Equatable {
  @override List<Object?> get props => [];
}

class UsuarioInitial      extends UsuarioState {}
class UsuarioLoading      extends UsuarioState {}
class UsuarioActualizando extends UsuarioState {}
class UsuarioEnviandoQueja extends UsuarioState {}

class UsuarioListLoaded extends UsuarioState {
  final List<Usuario> usuarios;
  UsuarioListLoaded(this.usuarios);
  @override List<Object?> get props => [usuarios];
}

class UsuarioDetalleLoaded extends UsuarioState {
  final Usuario usuario;
  UsuarioDetalleLoaded(this.usuario);
  @override List<Object?> get props => [usuario];
}

class UsuarioActualizado extends UsuarioState {
  final Usuario usuario;
  UsuarioActualizado(this.usuario);
  @override List<Object?> get props => [usuario];
}

class QuejaEnviada extends UsuarioState {
  final String mensaje;
  QuejaEnviada(this.mensaje);
  @override List<Object?> get props => [mensaje];
}

class MisTicketsCargados extends UsuarioState {
  final List<Map<String, dynamic>> tickets;
  MisTicketsCargados(this.tickets);
  @override List<Object?> get props => [tickets];
}

class UsuarioError extends UsuarioState {
  final String message;
  UsuarioError(this.message);
  @override List<Object?> get props => [message];
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────

class UsuarioBloc extends Bloc<UsuarioEvent, UsuarioState> {
  final UsuarioRepository _repo;

  UsuarioBloc(this._repo) : super(UsuarioInitial()) {
    on<UsuarioCargarLista>(_onCargarLista);
    on<UsuarioCargarById>(_onCargarById);
    on<UsuarioActualizar>(_onActualizar);
    on<UsuarioEnviarQueja>(_onEnviarQueja);
    on<UsuarioCargarMisTickets>(_onCargarMisTickets);
  }

  Future<void> _onCargarLista(UsuarioCargarLista e, Emitter<UsuarioState> emit) async {
    emit(UsuarioLoading());
    try { emit(UsuarioListLoaded(await _repo.getUsuarios())); }
    catch (ex) { emit(UsuarioError(ex.toString())); }
  }

  Future<void> _onCargarById(UsuarioCargarById e, Emitter<UsuarioState> emit) async {
    emit(UsuarioLoading());
    try { emit(UsuarioDetalleLoaded(await _repo.getUsuarioById(e.id))); }
    catch (ex) { emit(UsuarioError(ex.toString())); }
  }

  Future<void> _onActualizar(UsuarioActualizar e, Emitter<UsuarioState> emit) async {
    emit(UsuarioActualizando());
    try {
      final updated = await _repo.updatePerfil(e.datos);
      emit(UsuarioActualizado(updated));
    } catch (ex) {
      emit(UsuarioError(ex.toString()));
    }
  }

  Future<void> _onEnviarQueja(UsuarioEnviarQueja e, Emitter<UsuarioState> emit) async {
    emit(UsuarioEnviandoQueja());
    try {
      await _repo.enviarQueja(asunto: e.asunto, descripcion: e.descripcion);
      emit(QuejaEnviada('Tu queja fue recibida. El equipo de soporte la revisará pronto.'));
    } catch (ex) {
      emit(UsuarioError(ex.toString()));
    }
  }

  Future<void> _onCargarMisTickets(UsuarioCargarMisTickets e, Emitter<UsuarioState> emit) async {
    emit(UsuarioLoading());
    try {
      emit(MisTicketsCargados(await _repo.getMisTickets()));
    } catch (ex) {
      emit(UsuarioError(ex.toString()));
    }
  }
}
