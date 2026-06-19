import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../auth/application/bloc/auth_bloc.dart';
import '../../core/constants/api_constants.dart';
import '../pages/splash_page.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/passenger_main_page.dart';
import '../pages/driver_home_page.dart';
import '../pages/admin_home_page.dart';

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final authState = authBloc.state;
      final isLoggingIn = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.registerDriver;

      if (authState is AuthLoading || authState is AuthInitial) {
        return AppRoutes.splash;
      }
      if (authState is AuthUnauthenticated && !isLoggingIn) {
        return AppRoutes.login;
      }
      if (authState is AuthAuthenticated && isLoggingIn) {
        if (authState.user.isAdmin) return AppRoutes.adminHome;
        return authState.user.isDriver ? AppRoutes.driverHome : AppRoutes.home;
      }
      return null;
    },
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashPage()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginPage()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterPage()),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const PassengerMainPage()),
      GoRoute(path: AppRoutes.driverHome, builder: (_, __) => const DriverHomePage()),
      GoRoute(path: AppRoutes.adminHome, builder: (_, __) => const AdminHomePage()),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream stream) {
    stream.listen((_) => notifyListeners());
  }
}
