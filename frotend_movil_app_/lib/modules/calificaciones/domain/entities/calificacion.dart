import 'package:equatable/equatable.dart';

class Calificacion extends Equatable {
  final String id;
  final String idViaje;
  final String idUsuario;
  final String idConductor;
  final double puntuacion;
  final String comentario;
  final DateTime? fecha;

  const Calificacion({
    required this.id, required this.idViaje, required this.idUsuario,
    required this.idConductor, required this.puntuacion,
    this.comentario = '', this.fecha,
  });

  @override
  List<Object?> get props => [id, puntuacion];
}
