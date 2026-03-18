import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/zona_comun.dart';
import '../models/residente.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class ZonasScreen extends StatefulWidget {
  final String? residenteId;
  const ZonasScreen({super.key, this.residenteId});

  @override
  State<ZonasScreen> createState() => _ZonasScreenState();
}

class _ZonasScreenState extends State<ZonasScreen>
    with SingleTickerProviderStateMixin {
  final _storage = StorageService();
  List<ZonaComun> _zonas = [];
  List<Reserva> _reservas = [];
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _cargar();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final z = await _storage.getZonas();
    final r = await _storage.getReservas();
    if (mounted) setState(() { _zonas = z; _reservas = r; });
  }

  Future<void> _reservar(ZonaComun zona) async {
    final residentes = await _storage.getResidentes();
    if (!mounted) return;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReservaForm(
        zona: zona,
        residentes: residentes,
        residenteIdFijo: widget.residenteId,
      ),
    );
    if (result == true) await _cargar();
  }

  Future<void> _cambiarEstadoReserva(Reserva r) async {
    final seleccionado = await showDialog<EstadoReserva>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Cambiar estado'),
        children: EstadoReserva.values.map((e) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, e),
          child: Text(e.label),
        )).toList(),
      ),
    );
    if (seleccionado != null) {
      await _storage.actualizarEstadoReserva(r.id, seleccionado);
      await _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Zonas comunes'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primary,
          tabs: const [
            Tab(text: 'Disponibles'),
            Tab(text: 'Reservas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          // Tab 1: zonas disponibles
          _zonas.isEmpty
              ? const EmptyState(icon: Icons.meeting_room_outlined,
                  titulo: 'Sin zonas', subtitulo: 'No hay zonas registradas')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _zonas.length,
                  itemBuilder: (ctx, i) => _ZonaCard(
                    zona: _zonas[i],
                    onReservar: () => _reservar(_zonas[i]),
                  ),
                ),
          // Tab 2: reservas
          _reservas.isEmpty
              ? const EmptyState(icon: Icons.calendar_today_outlined,
                  titulo: 'Sin reservas', subtitulo: 'Aún no hay reservas registradas')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reservas.length,
                  itemBuilder: (ctx, i) {
                    final r = _reservas[_reservas.length - 1 - i];
                    return _ReservaCard(
                      reserva: r,
                      onCambiarEstado: widget.residenteId == null
                          ? () => _cambiarEstadoReserva(r)
                          : null,
                    );
                  },
                ),
        ],
      ),
    );
  }
}

class _ZonaCard extends StatelessWidget {
  final ZonaComun zona;
  final VoidCallback onReservar;
  const _ZonaCard({required this.zona, required this.onReservar});

  IconData get _icon {
    if (zona.nombre.toLowerCase().contains('piscina')) return Icons.pool;
    if (zona.nombre.toLowerCase().contains('sal')) return Icons.event;
    if (zona.nombre.toLowerCase().contains('cancha')) return Icons.sports_tennis;
    return Icons.meeting_room;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.tealLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_icon, color: AppTheme.teal, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(zona.nombre,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(zona.descripcion,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.people_outline, size: 15, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text('Capacidad: ${zona.capacidad} personas',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6, runSpacing: 4,
              children: zona.horarios.map((h) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.tealLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(h, style: const TextStyle(fontSize: 11, color: AppTheme.teal, fontWeight: FontWeight.w600)),
              )).toList(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onReservar,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.teal),
                child: const Text('Reservar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservaCard extends StatelessWidget {
  final Reserva reserva;
  final VoidCallback? onCambiarEstado;
  const _ReservaCard({required this.reserva, this.onCambiarEstado});

  Color get _color {
    switch (reserva.estado) {
      case EstadoReserva.aprobada: return AppTheme.green;
      case EstadoReserva.rechazada: return AppTheme.coral;
      case EstadoReserva.cancelada: return Colors.grey;
      case EstadoReserva.pendiente: return AppTheme.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(reserva.zonaNombre,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(reserva.estado.label,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _color)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text('${reserva.residenteNombre} · Apto ${reserva.apartamento}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '${DateFormat('dd/MM/yyyy').format(reserva.fecha)} · ${reserva.horario}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ],
            ),
            if (onCambiarEstado != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onCambiarEstado,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Cambiar estado'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Formulario de reserva ─────────────────────────────────────────────────

class _ReservaForm extends StatefulWidget {
  final ZonaComun zona;
  final List<Residente> residentes;
  final String? residenteIdFijo;

  const _ReservaForm({
    required this.zona,
    required this.residentes,
    this.residenteIdFijo,
  });

  @override
  State<_ReservaForm> createState() => _ReservaFormState();
}

class _ReservaFormState extends State<_ReservaForm> {
  final _storage = StorageService();
  Residente? _residente;
  String? _horario;
  DateTime _fecha = DateTime.now().add(const Duration(days: 1));
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.residenteIdFijo != null) {
      try {
        _residente = widget.residentes
            .firstWhere((r) => r.id == widget.residenteIdFijo);
      } catch (_) {}
    }
  }

  Future<void> _guardar() async {
    if (_residente == null || _horario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona residente y horario')),
      );
      return;
    }
    setState(() => _guardando = true);
    await _storage.agregarReserva(Reserva(
      id: const Uuid().v4(),
      zonaId: widget.zona.id,
      zonaNombre: widget.zona.nombre,
      residenteId: _residente!.id,
      residenteNombre: _residente!.nombreCompleto,
      apartamento: _residente!.apartamento,
      fecha: _fecha,
      horario: _horario!,
    ));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Reservar ${widget.zona.nombre}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 16),
          // Residente
          if (widget.residenteIdFijo == null) ...[
            const Text('Residente', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            DropdownButtonFormField<Residente>(
              value: _residente,
              hint: const Text('Seleccionar residente'),
              decoration: const InputDecoration(),
              items: widget.residentes.map((r) => DropdownMenuItem(
                value: r,
                child: Text('${r.nombreCompleto} — Apto ${r.apartamento}'),
              )).toList(),
              onChanged: (r) => setState(() => _residente = r),
            ),
            const SizedBox(height: 14),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person, color: AppTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(_residente?.nombreCompleto ?? '',
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          // Fecha
          const Text('Fecha', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _fecha,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 60)),
              );
              if (picked != null) setState(() => _fecha = picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppTheme.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 18, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Text(DateFormat('EEEE d \'de\' MMMM, yyyy', 'es').format(_fecha),
                    style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Horario
          const Text('Horario', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: widget.zona.horarios.map((h) {
              final sel = h == _horario;
              return GestureDetector(
                onTap: () => setState(() => _horario = h),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: sel ? AppTheme.teal : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? AppTheme.teal : AppTheme.border),
                  ),
                  child: Text(h,
                    style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600,
                      color: sel ? Colors.white : AppTheme.textPrimary,
                    )),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _guardando ? null : _guardar,
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.teal),
              child: _guardando
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Confirmar reserva'),
            ),
          ),
        ],
      ),
    );
  }
}
