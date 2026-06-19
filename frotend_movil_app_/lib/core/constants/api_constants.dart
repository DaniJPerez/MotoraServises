class ApiConstants {
  //static const String baseUrl = 'http://192.168.0.106:80'; // IP real de Windows
  //static const String baseUrl = 'http://10.0.2.2:80'; // Android emulator → localhost
  static const String baseUrl = 'http://localhost:80'; // Nginx (Docker)

  // Auth
  static const String login        = '/api/v1/auth/login/';
  static const String register     = '/api/v1/auth/register/passenger/';
  static const String registerDriver = '/api/v1/auth/register/driver/';
  static const String logout       = '/api/v1/auth/logout/';
  static const String tokenRefresh = '/api/v1/auth/token/refresh/';
  static const String tokenVerify  = '/api/v1/auth/token/verify/';
  static const String me           = '/api/v1/auth/me/';
  static const String updateMe     = '/api/v1/auth/me/update/';
  static const String changePassword = '/api/v1/auth/change-password/';

  // Soporte al cliente
  static const String soporte      = '/api/v1/support/ticket/';
  static const String misTickets   = '/api/v1/support/my-tickets/';

  // Usuarios
  static const String usuarios     = '/api/v1/users/';

  // Conductores
  static const String conductores  = '/api/v1/drivers/';
  static const String miPerfil     = '/api/v1/drivers/me/';
  static const String disponibilidad = '/api/v1/drivers/availability/';
  static const String ubicacion    = '/api/v1/drivers/location/';
  static const String aprobarConductor = '/api/v1/drivers/{id}/approve/';
  static const String ganancias    = '/api/v1/drivers/earnings/';

  // Viajes
  static const String viajes       = '/api/v1/rides/';
  static const String misViajes    = '/api/v1/rides/my-rides/';
  static const String viajesDisponibles = '/api/v1/rides/available/';
  static const String aceptarViaje = '/api/v1/rides/{id}/accept/';
  static const String iniciarViaje = '/api/v1/rides/{id}/start/';
  static const String completarViaje = '/api/v1/rides/{id}/complete/';
  static const String cancelarViaje = '/api/v1/rides/{id}/cancel/';

  // Pagos
  static const String pagos        = '/api/v1/payments/';

  // Calificaciones
  static const String calificaciones = '/api/v1/ratings/';
  static const String calificarConductor = '/api/v1/ratings/rate/';
}

class StorageKeys {
  static const String accessToken  = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userRole     = 'user_role';
  static const String userId       = 'user_id';
}

class AppRoutes {
  static const String splash       = '/';
  static const String login        = '/login';
  static const String register     = '/register';
  static const String registerDriver = '/register-driver';
  static const String home         = '/home';
  static const String driverHome   = '/driver-home';
  static const String adminHome    = '/admin-home';
  static const String rideRequest  = '/ride-request';
  static const String rideActive   = '/ride-active';
  static const String rideHistory  = '/ride-history';
  static const String profile      = '/profile';
  static const String earnings     = '/earnings';
}
