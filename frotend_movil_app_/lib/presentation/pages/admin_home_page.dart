import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/application/bloc/auth_bloc.dart';
import '../pages/admin_pages/admin_dashboard_page.dart';
import '../pages/admin_pages/admin_drivers_page.dart';
import '../pages/admin_pages/admin_users_page.dart';
import '../pages/admin_pages/admin_reported_accounts_page.dart';
import '../pages/admin_pages/admin_fares_page.dart';
import '../pages/admin_pages/admin_rides_page.dart';
import '../pages/admin_pages/admin_settings_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});
  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Panel Administrador', style: const TextStyle(color: Colors.white, fontSize: 18)),
            Text('${user?.nombreCompleto ?? ''}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.amber,
          labelColor: Colors.amber,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            Tab(icon: Icon(Icons.person_outline), text: 'Conductores'),
            Tab(icon: Icon(Icons.people_outline), text: 'Usuarios'),
            Tab(icon: Icon(Icons.warning_outlined), text: 'Reportes'),
            Tab(icon: Icon(Icons.local_taxi), text: 'Viajes'),
            Tab(icon: Icon(Icons.attach_money), text: 'Tarifas'),
            Tab(icon: Icon(Icons.settings), text: 'Configuración'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          AdminDashboardPage(),
          AdminDriversPage(),
          AdminUsersPage(),
          AdminReportedAccountsPage(),
          AdminRidesPage(),
          AdminFaresPage(),
          AdminSettingsPage(),
        ],
      ),
    );
  }
}
