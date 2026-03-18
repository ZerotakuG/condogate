import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/residente.dart';
import '../models/sancion.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class SancionesScreen extends StatefulWidget {
  final VoidCallback? onRefresh;
  final bool soloLectura;
  const SancionesScreen({super.key, this.onRefresh, this.soloLectura = false});

  @override
  State<SancionesScreen> createState() => _SancionesScreenState();
}

class _SancionesScreenState extends State<SancionesScreen> {
  final _storage = StorageService();
  List<Sancion> _sanciones = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final s = await _storage.getSanciones();
    if (mounted) setState(() { _sanciones = s; _loading = false; });
  }

  Future<void> _crearSancion() async {
    final residentes = await _storage.getResidentes();
    if (!mounted) return;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SancionForm(residentes: residentes),
    );
    if (result == true) {
      await _cargar();
      widget.onRefresh?.call();
    }
  }

  Future<void> _cambiarEstado(Sancion s) async {
    final estados = EstadoSancion.values;
    final seleccionado = await showDialog<EstadoSancion>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Cambiar estado'),
        children: estados.map((e) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, e),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                _EstadoBadge(estado: e),
                const SizedBox(width: 10),
                Text(e.label),
              ],
            ),
          ),
        )).toList(),
      ),
    );
    if (seleccionado != null) {
      await _storage.actualizarEstadoSancion(s.id, seleccionado);
      await _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Sanciones y llamados')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _sanciones.isEmpty
              ? EmptyState(
                  icon: Icons.gavel_outlined,
                  titulo: 'Sin sanciones',
                  subtitulo: 'Registra multas o llamados de atención a los residentes',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: _sanciones.length,
                  itemBuilder: (ctx, i) {
                    final s = _sanciones[_sanciones.length - 1 - i];
                    return _SancionCard(
                      sancion: s,
                      onCambiarEstado: () => _cambiarEstado(s),
                    );
                  },
                ),
      floatingActionButton: widget.soloLectura ? null : FloatingActionButton(
        onPressed: _crearSancion,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SancionCard extends StatelessWidget {
  final Sancion sancion;
  final VoidCallback onCambiarEstado;

  const _SancionCard({required this.sancion, required this.onCambiarEstado});

  Color get _tipoColor {
    switch (sancion.tipo) {
      case TipoSancion.multa: return AppTheme.coral;
      case TipoSancion.llamadoAtencion: return AppTheme.amber;
      case TipoSancion.aviso: return AppTheme.primary;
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _tipoColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    sancion.tipo.label.toUpperCase(),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _tipoColor),
                  ),
                ),
                const SizedBox(width: 8),
                _EstadoBadge(estado: sancion.estado),
                const Spacer(),
                Text(
                  DateFormat('dd/MM/yyyy').format(sancion.fecha),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                AvatarCircle(
                  iniciales: sancion.residenteNombre.isNotEmpty
                      ? sancion.residenteNombre.substring(0, 2).toUpperCase()
                      : '??',
                  size: 36,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sancion.residenteNombre,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      Text(
                        'Apartamento ${sancion.apartamento}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (sancion.monto != null)
                  Text(
                    '\$${NumberFormat('#,###', 'es_CO').format(sancion.monto)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.coral,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              sancion.descripcion,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 10),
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
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  final EstadoSancion estado;
  const _EstadoBadge({required this.estado});

  Color get color {
    switch (estado) {
      case EstadoSancion.pendiente: return AppTheme.amber;
      case EstadoSancion.pagada: return AppTheme.green;
      case EstadoSancion.apelada: return AppTheme.primary;
      case EstadoSancion.anulada: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        estado.label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

// ─── Formulario para crear sanción ─────────────────────────────────────────

class _SancionForm extends StatefulWidget {
  final List<Residente> residentes;
  const _SancionForm({required this.residentes});

  @override
  State<_SancionForm> createState() => _SancionFormState();
}

class _SancionFormState extends State<_SancionForm> {
  final _formKey = GlobalKey<FormState>();
  final _storage = StorageService();
  final _descCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();

  Residente? _residenteSeleccionado;
  TipoSancion _tipo = TipoSancion.llamadoAtencion;
  bool _guardando = false;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_residenteSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un residente')),
      );
      return;
    }
    setState(() => _guardando = true);
    final sancion = Sancion(
      id: const Uuid().v4(),
      residenteId: _residenteSeleccionado!.id,
      residenteNombre: _residenteSeleccionado!.nombreCompleto,
      apartamento: _residenteSeleccionado!.apartamento,
      tipo: _tipo,
      descripcion: _descCtrl.text.trim(),
      monto: _montoCtrl.text.isNotEmpty ? double.tryParse(_montoCtrl.text) : null,
      fecha: DateTime.now(),
      creadoPor: 'Celador',
    );
    await _storage.agregarSancion(sancion);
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
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Nueva sanción', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Tipo
            const Text('Tipo', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            Row(
              children: TipoSancion.values.map((t) {
                final sel = t == _tipo;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tipo = t),
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? AppTheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: sel ? AppTheme.primary : AppTheme.border,
                          width: sel ? 1.5 : 0.5,
                        ),
                      ),
                      child: Text(
                        t.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: sel ? Colors.white : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            // Residente
            const Text('Residente', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            DropdownButtonFormField<Residente>(
              value: _residenteSeleccionado,
              hint: const Text('Seleccionar residente'),
              decoration: const InputDecoration(),
              items: widget.residentes.map((r) => DropdownMenuItem(
                value: r,
                child: Text('${r.nombreCompleto} — Apto ${r.apartamento}'),
              )).toList(),
              onChanged: (r) => setState(() => _residenteSeleccionado = r),
            ),
            const SizedBox(height: 14),
            // Descripción
            const Text('Descripción', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Describe el motivo de la sanción...'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 14),
            // Monto (solo multas)
            if (_tipo == TipoSancion.multa) ...[
              const Text('Monto (COP)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _montoCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Ej: 50000', prefixText: '\$ '),
              ),
              const SizedBox(height: 14),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                child: _guardando
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Registrar sanción'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
