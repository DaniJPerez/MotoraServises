import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/application/bloc/auth_bloc.dart';
import '../../modules/viajes/application/bloc/viaje_bloc.dart';
import '../../modules/viajes/domain/entities/viaje.dart';
import '../../modules/conductores/application/bloc/conductor_bloc.dart';
import '../widgets/driver_ride_map.dart';

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});
  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    context.read<ConductorBloc>().add(ConductorCargarPerfil());
    context.read<ViajeBloc>().add(ViajeCargarDisponibles());
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final user = state is AuthAuthenticated ? state.user : null;
            return Text('Hola, ${user?.nombre ?? 'Conductor'}',
              style: const TextStyle(color: Colors.white));
          },
        ),
        actions: [
          // Toggle disponibilidad
          BlocBuilder<ConductorBloc, ConductorState>(
            builder: (context, state) {
              final disponible = state is ConductorPerfilLoaded && state.conductor.disponible;
              return Switch(
                value: disponible,
                activeColor: Colors.green,
                onChanged: (v) => context.read<ConductorBloc>().add(ConductorToggleDisponible(v)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.amber,
          labelColor: Colors.amber,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.local_taxi), text: 'Disponibles'),
            Tab(icon: Icon(Icons.directions_car), text: 'Mi Viaje'),
            Tab(icon: Icon(Icons.attach_money), text: 'Ganancias'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _ViajesDisponiblesTab(),
          _MiViajeTab(),
          _GananciasTab(),
        ],
      ),
    );
  }
}

// ─── TAB: Viajes disponibles ──────────────────────────────────────────────────
class _ViajesDisponiblesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ViajeBloc, ViajeState>(
      builder: (context, state) {
        if (state is ViajeLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.amber));
        }
        if (state is ViajeListLoaded && state.viajes.isNotEmpty) {
          return RefreshIndicator(
            onRefresh: () async => context.read<ViajeBloc>().add(ViajeCargarDisponibles()),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.viajes.length,
              itemBuilder: (context, i) => _ViajeDisponibleCard(viaje: state.viajes[i]),
            ),
          );
        }
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_taxi, color: Colors.white24, size: 60),
              const SizedBox(height: 12),
              const Text('No hay viajes disponibles', style: TextStyle(color: Colors.white54)),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.read<ViajeBloc>().add(ViajeCargarDisponibles()),
                child: const Text('Actualizar', style: TextStyle(color: Colors.amber)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ViajeDisponibleCard extends StatelessWidget {
  final Viaje viaje;
  const _ViajeDisponibleCard({required this.viaje});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF16213E),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.my_location, color: Colors.green, size: 16),
              const SizedBox(width: 6),
              Expanded(child: Text(
                viaje.direccionOrigen.isEmpty ? 'Origen del viaje' : viaje.direccionOrigen,
                style: const TextStyle(color: Colors.white70),
                overflow: TextOverflow.ellipsis,
              )),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.location_on, color: Colors.red, size: 16),
              const SizedBox(width: 6),
              Expanded(child: Text(
                viaje.direccionDestino.isEmpty ? 'Destino del viaje' : viaje.direccionDestino,
                style: const TextStyle(color: Colors.white70),
                overflow: TextOverflow.ellipsis,
              )),
            ]),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(viaje.metodoPago, style: const TextStyle(color: Colors.black, fontSize: 12)),
                  backgroundColor: Colors.amber,
                  padding: EdgeInsets.zero,
                ),
                ElevatedButton(
                  onPressed: () {
                    final authState = context.read<AuthBloc>().state;
                    if (authState is AuthAuthenticated) {
                      final driverId = authState.user.driverProfile?.id ?? '';
                      context.read<ViajeBloc>().add(ViajeAceptar(viaje.id, driverId));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  ),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── TAB: Mi viaje activo ─────────────────────────────────────────────────────
class _MiViajeTab extends StatefulWidget {
  @override
  State<_MiViajeTab> createState() => _MiViajeTabState();
}

class _MiViajeTabState extends State<_MiViajeTab> {
  @override
  void initState() {
    super.initState();
    // Sin filtro de estado para recuperar también viajes 'aceptado'
    // si el conductor reabre la app con un servicio pendiente de recogida.
    context.read<ViajeBloc>().add(ViajeCargarMisViajes());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ViajeBloc, ViajeState>(
      listener: (context, state) {
        if (state is ViajeError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
        if (state is ViajeActivo && state.viaje.isFinalizado) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
              'Servicio finalizado — \$${state.viaje.tarifaTotal.toStringAsFixed(2)} '
              '(${state.viaje.distanciaKm.toStringAsFixed(1)} km)',
            ),
            backgroundColor: Colors.green,
          ));
        }
      },
      builder: (context, state) {
        Viaje? viaje;
        if (state is ViajeActivo && state.viaje.isActive) viaje = state.viaje;
        if (state is ViajeListLoaded) {
          final activos = state.viajes.where((v) => v.isAceptado || v.isEnCurso).toList();
          if (activos.isNotEmpty) viaje = activos.first;
        }

        if (viaje == null || viaje.isSolicitado) {
          return const Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.no_transfer, color: Colors.white24, size: 60),
              SizedBox(height: 12),
              Text('No tienes un viaje activo', style: TextStyle(color: Colors.white54)),
            ]),
          );
        }

        // Panel de recorrido: ruta al punto de encuentro o al destino,
        // con GPS en vivo y finalización automática por geocerca de 10 m.
        return DriverRideMap(viaje: viaje);
      },
    );
  }
}

// ─── TAB: Ganancias ───────────────────────────────────────────────────────────
class _GananciasTab extends StatefulWidget {
  @override
  State<_GananciasTab> createState() => _GananciasTabState();
}

class _GananciasTabState extends State<_GananciasTab> {
  @override
  void initState() {
    super.initState();
    context.read<ConductorBloc>().add(ConductorCargarGanancias());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConductorBloc, ConductorState>(
      builder: (context, state) {
        if (state is ConductorLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.amber));
        }
        if (state is ConductorGananciasLoaded) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 80),
                const SizedBox(height: 24),
                Text('\$${state.totalGanancias.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
                const Text('Ganancias totales', style: TextStyle(color: Colors.white54, fontSize: 16)),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16213E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.local_taxi, color: Colors.amber),
                    const SizedBox(width: 12),
                    Text('${state.totalViajes} viajes completados',
                      style: const TextStyle(color: Colors.white, fontSize: 18)),
                  ]),
                ),
              ],
            ),
          );
        }
        return const Center(child: Text('Sin datos', style: TextStyle(color: Colors.white54)));
      },
    );
  }
}
