import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/api_client.dart';

// Auth
import '../../auth/infrastructure/datasources/auth_api_datasource.dart';
import '../../auth/infrastructure/repositories/auth_repository_impl.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../../auth/domain/usecases/login_usecase.dart';
import '../../auth/domain/usecases/logout_usecase.dart';
import '../../auth/domain/usecases/get_me_usecase.dart';
import '../../auth/application/bloc/auth_bloc.dart';

// Usuarios
import '../../modules/usuarios/infrastructure/datasources/usuario_api_datasource.dart';
import '../../modules/usuarios/infrastructure/repositories/usuario_repository_impl.dart';
import '../../modules/usuarios/domain/repositories/usuario_repository.dart';
import '../../modules/usuarios/application/bloc/usuario_bloc.dart';

// Conductores
import '../../modules/conductores/infrastructure/datasources/conductor_api_datasource.dart';
import '../../modules/conductores/infrastructure/repositories/conductor_repository_impl.dart';
import '../../modules/conductores/domain/repositories/conductor_repository.dart';
import '../../modules/conductores/application/bloc/conductor_bloc.dart';

// Viajes
import '../../modules/viajes/infrastructure/datasources/viaje_api_datasource.dart';
import '../../modules/viajes/infrastructure/repositories/viaje_repository_impl.dart';
import '../../modules/viajes/domain/repositories/viaje_repository.dart';
import '../../modules/viajes/application/bloc/viaje_bloc.dart';

// Pagos
import '../../modules/pagos/infrastructure/datasources/pago_api_datasource.dart';
import '../../modules/pagos/infrastructure/repositories/pago_repository_impl.dart';
import '../../modules/pagos/domain/repositories/pago_repository.dart';
import '../../modules/pagos/application/bloc/pago_bloc.dart';

// Calificaciones
import '../../modules/calificaciones/infrastructure/datasources/calificacion_api_datasource.dart';
import '../../modules/calificaciones/infrastructure/repositories/calificacion_repository_impl.dart';
import '../../modules/calificaciones/domain/repositories/calificacion_repository.dart';
import '../../modules/calificaciones/application/bloc/calificacion_bloc.dart';

// Admin
import '../../modules/admin/infrastructure/datasources/admin_api_datasource.dart';
import '../../modules/admin/infrastructure/repositories/admin_repository_impl.dart';
import '../../modules/admin/domain/repositories/admin_repository.dart';
import '../../modules/admin/application/bloc/admin_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl.registerLazySingleton(() => const FlutterSecureStorage());
  sl.registerLazySingleton(() => ApiClient());

  // ── AUTH ──────────────────────────────────────────────
  sl.registerLazySingleton<AuthApiDatasource>(
    () => AuthApiDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetMeUseCase(sl()));
  sl.registerFactory(() => AuthBloc(sl(), sl(), sl()));

  // ── USUARIOS ──────────────────────────────────────────
  sl.registerLazySingleton<UsuarioApiDatasource>(
    () => UsuarioApiDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<UsuarioRepository>(
    () => UsuarioRepositoryImpl(sl()),
  );
  sl.registerFactory(() => UsuarioBloc(sl()));

  // ── CONDUCTORES ───────────────────────────────────────
  sl.registerLazySingleton<ConductorApiDatasource>(
    () => ConductorApiDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<ConductorRepository>(
    () => ConductorRepositoryImpl(sl()),
  );
  sl.registerFactory(() => ConductorBloc(sl()));

  // ── VIAJES ────────────────────────────────────────────
  sl.registerLazySingleton<ViajeApiDatasource>(
    () => ViajeApiDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<ViajeRepository>(
    () => ViajeRepositoryImpl(sl()),
  );
  sl.registerFactory(() => ViajeBloc(sl()));

  // ── PAGOS ─────────────────────────────────────────────
  sl.registerLazySingleton<PagoApiDatasource>(
    () => PagoApiDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<PagoRepository>(
    () => PagoRepositoryImpl(sl()),
  );
  sl.registerFactory(() => PagoBloc(sl()));

  // ── CALIFICACIONES ────────────────────────────────────
  sl.registerLazySingleton<CalificacionApiDatasource>(
    () => CalificacionApiDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<CalificacionRepository>(
    () => CalificacionRepositoryImpl(sl()),
  );
  sl.registerFactory(() => CalificacionBloc(sl()));

  // ── ADMIN ──────────────────────────────────────────────
  sl.registerLazySingleton<AdminApiDatasource>(
    () => AdminApiDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(sl()),
  );
  sl.registerFactory(() => AdminBloc(sl()));
}
