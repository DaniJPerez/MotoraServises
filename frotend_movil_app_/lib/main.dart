import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/utils/injection_container.dart';
import 'auth/application/bloc/auth_bloc.dart';
import 'modules/viajes/application/bloc/viaje_bloc.dart';
import 'modules/conductores/application/bloc/conductor_bloc.dart';
import 'modules/calificaciones/application/bloc/calificacion_bloc.dart';
import 'modules/admin/application/bloc/admin_bloc.dart';
import 'modules/usuarios/application/bloc/usuario_bloc.dart';
import 'presentation/router/app_router.dart';
import 'presentation/widgets/location_permission_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const TaxiApp());
}

class TaxiApp extends StatelessWidget {
  const TaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()),
        BlocProvider(create: (_) => sl<ViajeBloc>()),
        BlocProvider(create: (_) => sl<ConductorBloc>()),
        BlocProvider(create: (_) => sl<CalificacionBloc>()),
        BlocProvider(create: (_) => sl<AdminBloc>()),
        BlocProvider(create: (_) => sl<UsuarioBloc>()),
      ],
      child: LocationPermissionWrapper(
        child: Builder(
          builder: (context) {
            final router = createRouter(context.read<AuthBloc>());
            return MaterialApp.router(
              title: 'TaxiApp',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.amber,
                  brightness: Brightness.dark,
                ),
                scaffoldBackgroundColor: const Color(0xFF1A1A2E),
              ),
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
