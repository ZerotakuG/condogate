import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../models/residente.dart';
import '../models/sancion.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'zonas_screen.dart';
import 'login_screen.dart';
import 'package:intl/intl.dart';

class ResidenteHomeScreen extends StatefulWidget {
  final Usuario usuario;
  const ResidenteHomeScreen({super.key, required this.usuario});

  @override
  State<ResidenteHomeScreen> createState() => _ResidenteHomeScreenState();
}

class _ResidenteHomeScreenState extends State<ResidenteHomeScreen> {
  final _storage = StorageService();
  final _auth = AuthService();
  Residente? _residente;
  List<Sancion> _misSanciones = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    if (widget.usuario.residenteId == null) return;
    final residentes = await _storage.getResidentes();
    final sanciones = await _storage.getSanciones();
    if (mounted) {
      setState(() {
        try {
          _residente = residentes.firstWhere((r) => r.id == widget.usuario.residenteId);
        } catch (_) {}
        _misSanciones = sanciones
            .where((s) => s.residenteId == widget.usuario.residenteId)
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _MiPanelTab(
        usuario: widget.usuario,
        residente: _residente,
        sanciones: _misSanciones,
      ),
      ZonasScreen(residenteId: widget.usuario.residenteId),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textSecondary,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Mi panel'),
            BottomNavigationBarItem(
              icon: Icon(Icons.meeting_room_outlined), activeIcon: Icon(Icons.meeting_room), label: 'Zonas'),
          ],
        ),
      ),
    );
  }
}

class _MiPanelTab extends StatelessWidget {
  final Usuario usuario;
  final Residente? residente;
  final List<Sancion> sanciones;

  const _MiPanelTab({required this.usuario, required this.residente, required this.sanciones});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final pendientes = sanciones.where((s) => s.estado == EstadoSancion.pendiente).toList();
    final pagadas = sanciones.where((s) => s.estado == EstadoSancion.pagada).toList();

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.apartment, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text('CondoGate', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppTheme.tealLight, borderRadius: BorderRadius.circular(20)),
                          child: const Text('🏠 Residente',
                            style: TextStyle(fontSize: 11, color: AppTheme.teal, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () async {
                            await auth.cerrarSesion();
                            if (context.mounted) {
                              Navigator.pushReplacement(context,
                                MaterialPageRoute(builder: (_) => const LoginScreen()));
                            }
                          },
                          child: const Icon(Icons.logout, size: 20, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Perfil card
                    if (residente != null) Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          AvatarCircle(iniciales: residente!.iniciales, size: 52),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(residente!.nombreCompleto,
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text('Apartamento ${residente!.apartamento}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Stats
                    Row(
                      children: [
                        Expanded(child: StatCard(
                          label: 'Sanciones pendientes', value: '${pendientes.length}',
                          color: pendientes.isNotEmpty ? AppTheme.coral : AppTheme.green,
                          icon: Icons.gavel,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: StatCard(
                          label: 'Sanciones pagadas', value: '${pagadas.length}',
                          color: AppTheme.green, icon: Icons.check_circle_outline,
                        )),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Mis sanciones',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            sanciones.isEmpty
                ? SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.check_circle_outline,
                      titulo: '¡Sin sanciones!',
                      subtitulo: 'No tienes multas ni llamados de atención pendientes.',
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final s = sanciones[sanciones.length - 1 - i];
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: _MiSancionCard(sancion: s),
                        );
                      },
                      childCount: sanciones.length,
                    ),
                  ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _MiSancionCard extends StatelessWidget {
  final Sancion sancion;
  const _MiSancionCard({required this.sancion});

  Color get _color {
    switch (sancion.estado) {
      case EstadoSancion.pendiente: return AppTheme.coral;
      case EstadoSancion.pagada: return AppTheme.green;
      case EstadoSancion.apelada: return AppTheme.primary;
      case EstadoSancion.anulada: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(sancion.tipo.label,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _color)),
                ),
                const Spacer(),
                Text(DateFormat('dd/MM/yyyy').format(sancion.fecha),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            Text(sancion.descripcion, style: const TextStyle(fontSize: 14)),
            if (sancion.monto != null) ...[
              const SizedBox(height: 6),
              Text(
                'Monto: \$${NumberFormat('#,###', 'es_CO').format(sancion.monto)}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.coral),
              ),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('Estado: ${sancion.estado.label}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _color)),
            ),
          ],
        ),
      ),
    );
  }
}
