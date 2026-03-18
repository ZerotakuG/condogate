import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/residente.dart';
import '../services/storage_service.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'residente_form_screen.dart';
import 'residente_detalle_screen.dart';

class ResidentesScreen extends StatefulWidget {
  final VoidCallback? onRefresh;
  final bool soloLectura;
  const ResidentesScreen({super.key, this.onRefresh, this.soloLectura = false});

  @override
  State<ResidentesScreen> createState() => _ResidentesScreenState();
}

class _ResidentesScreenState extends State<ResidentesScreen> {
  final _storage = StorageService();
  final _searchCtrl = TextEditingController();
  List<Residente> _todos = [];
  List<Residente> _filtrados = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
    _searchCtrl.addListener(_filtrar);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final lista = await _storage.getResidentes();
    if (mounted) {
      setState(() {
        _todos = lista;
        _filtrar();
        _loading = false;
      });
    }
  }

  void _filtrar() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtrados = _todos.where((r) {
        return r.nombreCompleto.toLowerCase().contains(q) ||
            r.apartamento.toLowerCase().contains(q) ||
            r.telefono.contains(q);
      }).toList();
    });
  }

  Future<void> _llamar(String telefono) async {
    final uri = Uri.parse('tel:$telefono');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _irAFormulario([Residente? residente]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResidenteFormScreen(residente: residente),
      ),
    );
    if (result == true) {
      await _cargar();
      widget.onRefresh?.call();
    }
  }

  Future<void> _eliminar(Residente r) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar residente'),
        content: Text('¿Eliminar a ${r.nombreCompleto} del sistema?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _storage.eliminarResidente(r.id);
      await _cargar();
      widget.onRefresh?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Residentes'),
        actions: [
          if (!widget.soloLectura)
            IconButton(
              icon: const Icon(Icons.person_add_outlined),
              onPressed: () => _irAFormulario(),
              tooltip: 'Agregar residente',
            ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre, apto o teléfono...',
                prefixIcon: Icon(Icons.search, size: 20),
                hintStyle: TextStyle(fontSize: 14),
              ),
            ),
          ),
          // Counter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${_filtrados.length} residente${_filtrados.length != 1 ? 's' : ''}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          // List
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtrados.isEmpty
                    ? EmptyState(
                        icon: Icons.people_outline,
                        titulo: 'Sin residentes',
                        subtitulo: _searchCtrl.text.isEmpty
                            ? 'Agrega el primer residente tocando el botón +'
                            : 'No se encontraron resultados',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: _filtrados.length,
                        itemBuilder: (ctx, i) =>
                            _ResidenteCard(
                              residente: _filtrados[i],
                              onLlamar: () => _llamar(_filtrados[i].telefono),
                              onEditar: () => _irAFormulario(_filtrados[i]),
                              onEliminar: () => _eliminar(_filtrados[i]),
                              onDetalle: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ResidenteDetalleScreen(residente: _filtrados[i]),
                                  ),
                                );
                                _cargar();
                              },
                            ),
                      ),
          ),
        ],
      ),
      floatingActionButton: widget.soloLectura ? null : FloatingActionButton(
        onPressed: () => _irAFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ResidenteCard extends StatelessWidget {
  final Residente residente;
  final VoidCallback onLlamar;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;
  final VoidCallback onDetalle;

  const _ResidenteCard({
    required this.residente,
    required this.onLlamar,
    required this.onEditar,
    required this.onEliminar,
    required this.onDetalle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onDetalle,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AvatarCircle(iniciales: residente.iniciales),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      residente.nombreCompleto,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Apto ${residente.apartamento}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          residente.telefono,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    if (residente.personas.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${residente.personas.length} persona${residente.personas.length != 1 ? 's' : ''} en el apto',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ]
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Botones de acción
              Column(
                children: [
                  // Llamar - botón principal
                  GestureDetector(
                    onTap: onLlamar,
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.teal,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.phone, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: onEditar,
                        child: Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            color: AppTheme.amberLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.edit_outlined, color: AppTheme.amber, size: 16),
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onEliminar,
                        child: Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            color: AppTheme.coralLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.delete_outline, color: AppTheme.coral, size: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
