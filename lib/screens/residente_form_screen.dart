import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/residente.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';

class ResidenteFormScreen extends StatefulWidget {
  final Residente? residente;
  const ResidenteFormScreen({super.key, this.residente});

  @override
  State<ResidenteFormScreen> createState() => _ResidenteFormScreenState();
}

class _ResidenteFormScreenState extends State<ResidenteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storage = StorageService();
  bool _guardando = false;

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidoCtrl;
  late final TextEditingController _aptoCtrl;
  late final TextEditingController _telCtrl;
  late final TextEditingController _telAltCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _notasCtrl;

  List<String> _personas = [];
  List<String> _vehiculos = [];

  bool get _esEdicion => widget.residente != null;

  @override
  void initState() {
    super.initState();
    final r = widget.residente;
    _nombreCtrl = TextEditingController(text: r?.nombre ?? '');
    _apellidoCtrl = TextEditingController(text: r?.apellido ?? '');
    _aptoCtrl = TextEditingController(text: r?.apartamento ?? '');
    _telCtrl = TextEditingController(text: r?.telefono ?? '');
    _telAltCtrl = TextEditingController(text: r?.telefonoAlt ?? '');
    _emailCtrl = TextEditingController(text: r?.email ?? '');
    _notasCtrl = TextEditingController(text: r?.notas ?? '');
    _personas = List.from(r?.personas ?? []);
    _vehiculos = List.from(r?.vehiculos ?? []);
  }

  @override
  void dispose() {
    for (final c in [_nombreCtrl, _apellidoCtrl, _aptoCtrl, _telCtrl, _telAltCtrl, _emailCtrl, _notasCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    final r = widget.residente;
    final residente = Residente(
      id: r?.id ?? const Uuid().v4(),
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      apartamento: _aptoCtrl.text.trim(),
      telefono: _telCtrl.text.trim(),
      telefonoAlt: _telAltCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      personas: _personas,
      vehiculos: _vehiculos,
      notas: _notasCtrl.text.trim(),
      fechaIngreso: r?.fechaIngreso ?? DateTime.now(),
    );
    if (_esEdicion) {
      await _storage.editarResidente(residente);
    } else {
      await _storage.agregarResidente(residente);
    }
    if (mounted) Navigator.pop(context, true);
  }

  void _agregarItem(List<String> lista, String titulo) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Agregar $titulo'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: titulo),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() => lista.add(ctrl.text.trim()));
              }
              Navigator.pop(ctx);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar residente' : 'Nuevo residente'),
        actions: [
          if (_guardando)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            TextButton(
              onPressed: _guardar,
              child: Text(
                'Guardar',
                style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Card(
              title: 'Información personal',
              children: [
                _Campo(label: 'Nombre', ctrl: _nombreCtrl, required: true),
                const SizedBox(height: 12),
                _Campo(label: 'Apellido', ctrl: _apellidoCtrl, required: true),
                const SizedBox(height: 12),
                _Campo(
                  label: 'Apartamento',
                  ctrl: _aptoCtrl,
                  required: true,
                  hint: 'Ej: 101, 202-A',
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              title: 'Contacto',
              children: [
                _Campo(
                  label: 'Teléfono principal',
                  ctrl: _telCtrl,
                  required: true,
                  keyboardType: TextInputType.phone,
                  hint: 'Ej: 3001234567',
                ),
                const SizedBox(height: 12),
                _Campo(
                  label: 'Teléfono alternativo',
                  ctrl: _telAltCtrl,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _Campo(
                  label: 'Correo electrónico',
                  ctrl: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              title: 'Personas en el apartamento',
              trailing: IconButton(
                icon: const Icon(Icons.add, color: AppTheme.primary, size: 20),
                onPressed: () => _agregarItem(_personas, 'nombre de persona'),
              ),
              children: [
                if (_personas.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Sin personas registradas', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  ),
                ..._personas.map((p) => _ChipItem(
                  label: p,
                  onDelete: () => setState(() => _personas.remove(p)),
                )),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              title: 'Vehículos',
              trailing: IconButton(
                icon: const Icon(Icons.add, color: AppTheme.primary, size: 20),
                onPressed: () => _agregarItem(_vehiculos, 'vehículo (placa y descripción)'),
              ),
              children: [
                if (_vehiculos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Sin vehículos registrados', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  ),
                ..._vehiculos.map((v) => _ChipItem(
                  label: v,
                  onDelete: () => setState(() => _vehiculos.remove(v)),
                )),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              title: 'Notas adicionales',
              children: [
                TextFormField(
                  controller: _notasCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Mascotas, observaciones especiales...',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _guardando ? null : _guardar,
              child: Text(_esEdicion ? 'Guardar cambios' : 'Agregar residente'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? trailing;

  const _Card({required this.title, required this.children, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
              ),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final bool required;
  final TextInputType? keyboardType;
  final String? hint;

  const _Campo({
    required this.label,
    required this.ctrl,
    this.required = false,
    this.keyboardType,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
          : null,
    );
  }
}

class _ChipItem extends StatelessWidget {
  final String label;
  final VoidCallback onDelete;

  const _ChipItem({required this.label, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 6, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close, size: 16, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
