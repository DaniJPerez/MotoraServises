abstract class AppFailure {
  final String message;
  const AppFailure(this.message);
}

class ServerFailure extends AppFailure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

class NetworkFailure extends AppFailure {
  const NetworkFailure() : super('Sin conexión a internet.');
}

class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure() : super('Sesión expirada. Por favor inicia sesión nuevamente.');
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends AppFailure {
  final Map<String, dynamic>? errors;
  const ValidationFailure(super.message, {this.errors});
}

class UnknownFailure extends AppFailure {
  const UnknownFailure() : super('Ocurrió un error inesperado.');
}
