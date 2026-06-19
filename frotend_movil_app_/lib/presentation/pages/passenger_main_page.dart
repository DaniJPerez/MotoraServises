import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/application/bloc/auth_bloc.dart';
import 'passenger_home_page.dart';
import 'ride_history_page.dart';
import 'perfil_page.dart';
import 'servicio_cliente_page.dart';

class PassengerMainPage extends StatefulWidget {
  const PassengerMainPage({super.key});
  @override
  State<PassengerMainPage> createState() => _PassengerMainPageState();
}

class _PassengerMainPageState extends State<PassengerMainPage> {
  int _tabIndex = 0;

  static const _appBarTitles = ['Inicio', 'Mis Viajes', 'Mi Perfil', 'Soporte al Cliente'];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        elevation: 0,
        title: _tabIndex == 0
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola, ${user?.nombre ?? ''}',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const Text(
                    '¿A dónde vas?',
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              )
            : Text(
                _appBarTitles[_tabIndex],
                style: const TextStyle(color: Colors.white),
              ),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: const [
          PassengerHomePage(),
          RideHistoryPage(),
          PerfilPage(),
          ServicioClientePage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        backgroundColor: const Color(0xFF16213E),
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent_outlined),
            activeIcon: Icon(Icons.support_agent),
            label: 'Soporte',
          ),
        ],
      ),
    );
  }
}
