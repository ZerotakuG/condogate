import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/usuario.dart';
import '../models/residente.dart';
import '../models/sancion.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'residentes_screen.dart';
import 'sanciones_screen.dart';
import 'zonas_screen.dart';
import 'usuarios_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final Usuario usuario;
  const HomeScreen({super.key, required this.usuario});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  List<Residente> _residentes = [];
  List<Sancion> _sanciones = [];
  int _currentIndex = 0;

  bool get _esAdmin => widget.usuario.rol == Rol.administrador;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final r = await _storage.getResidentes();
    final s = await _storage.getSanciones();
    if (mounted) setState(() { _residentes = r; _sanciones = s; });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _DashboardTab(
        usuario: widget.usuario,
        residentes: _residentes,
        sanciones: _sanciones,
        onNavigate: (i) => setState(() => _currentIndex = i),
        onRefresh: _cargarDatos,
      ),
      ResidentesScreen(onRefresh: _cargarDatos, soloLectura: !_esAdmin),
      SancionesScreen(onRefresh: _cargarDatos, soloLectura: !_esAdmin),
      const ZonasScreen(),
      if (_esAdmin) const UsuariosScreen(),
    ];

    final navItems = [
      const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Inicio'),
      const BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'Residentes'),
      const BottomNavigationBarItem(icon: Icon(Icons.gavel_outlined), activeIcon: Icon(Icons.gavel), label: 'Sanciones'),
      const BottomNavigationBarItem(icon: Icon(Icons.meeting_room_outlined), activeIcon: Icon(Icons.meeting_room), label: 'Zonas'),
      if (_esAdmin) const BottomNavigationBarItem(icon: Icon(Icons.manage_accounts_outlined), activeIcon: Icon(Icons.manage_accounts), label: 'Usuarios'),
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
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: navItems,
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final Usuario usuario;
  final List<Residente> residentes;
  final List<Sancion> sanciones;
  final Function(int) onNavigate;
  final VoidCallback onRefresh;

  const _DashboardTab({
    required this.usuario,
    required this.residentes,
    required this.sanciones,
    required this.onNavigate,
    required this.onRefresh,
  });

  Future<void> _abrirWhatsApp(String telefono, String nombre) async {
    final numero = telefono.replaceAll(RegExp(r'\D'), '');
    final numeroCol = numero.startsWith('57') ? numero : '57$numero';
    final mensaje = Uri.encodeComponent(
      'Hola $nombre, le saluda la administración del condominio. ¿En qué le podemos ayudar?',
    );
    final uri = Uri.parse('https://wa.me/$numeroCol?text=$mensaje');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _llamar(String telefono) async {
    final uri = Uri.parse('tel:$telefono');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final pendientes = sanciones.where((s) => s.estado == EstadoSancion.pendiente).length;
    final activos = residentes.where((r) => r.activo).length;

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
                          decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(20)),
                          child: Text('${usuario.rol.emoji} ${usuario.rol.label}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600)),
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
                    const SizedBox(height: 4),
                    Text('Hola, ${usuario.nombre}',
                      style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(child: StatCard(label: 'Residentes', value: '$activos',
                          color: AppTheme.primary, icon: Icons.people)),
                        const SizedBox(width: 12),
                        Expanded(child: StatCard(label: 'Sanciones pendientes', value: '$pendientes',
                          color: pendientes > 0 ? AppTheme.coral : AppTheme.green, icon: Icons.gavel)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Acciones rápidas', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _ActionBtn(icon: Icons.people, label: 'Residentes',
                          color: AppTheme.primary, onTap: () => onNavigate(1))),
                        const SizedBox(width: 10),
                        Expanded(child: _ActionBtn(icon: Icons.gavel, label: 'Sanciones',
                          color: AppTheme.coral, onTap: () => onNavigate(2))),
                        const SizedBox(width: 10),
                        Expanded(child: _ActionBtn(icon: Icons.meeting_room, label: 'Zonas',
                          color: AppTheme.teal, onTap: () => onNavigate(3))),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Contacto rápido', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    const Text('Llama o escribe por WhatsApp directamente',
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  if (i >= residentes.length) return null;
                  final r = residentes[i];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            AvatarCircle(iniciales: r.iniciales),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.nombreCompleto,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                  Text('Apto ${r.apartamento} · ${r.telefono}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ),
                            // WhatsApp
                            GestureDetector(
                              onTap: () => _abrirWhatsApp(r.telefono, r.nombre),
                              child: Container(
                                width: 38, height: 38,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF25D366),
                                  borderRadius: BorderRadius.circular(19),
                                ),
                                child: const Icon(Icons.chat, color: Colors.white, size: 20),
                              ),
                            ),
                            // Llamar
                            GestureDetector(
                              onTap: () => _llamar(r.telefono),
                              child: Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(
                                  color: AppTheme.teal,
                                  borderRadius: BorderRadius.circular(19),
                                ),
                                child: const Icon(Icons.phone, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: residentes.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2), width: 0.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
